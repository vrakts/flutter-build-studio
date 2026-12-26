import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:build_studio/src/logic/error_summary.dart';
import 'package:build_studio/src/logic/presets.dart';
import 'package:build_studio/src/logic/project_info.dart';
import 'package:build_studio/src/logic/signing.dart';
import 'package:build_studio/src/logic/validator.dart';
import 'package:build_studio/src/logic/version_bump.dart';
import 'package:build_studio/src/models/build_target.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/android_device.dart';
import 'package:build_studio/src/services/flutter_releases.dart';
import 'package:build_studio/src/services/notifier.dart';
import 'package:build_studio/src/services/toolchain.dart';
import 'package:build_studio/src/ui/install_flow.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';
import 'logic_test.dart' show en;

/// A small zip, optionally with an APK signing block that holds [owner].
Uint8List apkBytes({String? owner, Map<String, String> files = const {'a': 'b'}}) {
  final archive = Archive();
  files.forEach((name, text) => archive.addFile(ArchiveFile.string(name, text)));
  final zip = Uint8List.fromList(ZipEncoder().encode(archive));
  if (owner == null) return zip;
  final end = zip.length - 22;
  final directory = ByteData.sublistView(zip).getUint32(end + 16, Endian.little);
  final pairs = utf8.encode('xx $owner xx');
  final size = ByteData(8)..setUint64(0, pairs.length + 24, Endian.little);
  final block = [
    ...size.buffer.asUint8List(),
    ...pairs,
    ...size.buffer.asUint8List(),
    ...ascii.encode('APK Sig Block 42'),
  ];
  final out = Uint8List.fromList([...zip.take(directory), ...block, ...zip.skip(directory)]);
  ByteData.sublistView(out).setUint32(end + block.length + 16, directory + block.length, Endian.little);
  return out;
}

void main() {
  group('presets', () {
    const dirs = {'android', 'windows', 'web'};

    test('one click sets up a build and is shown as active', () {
      for (final preset in Preset.values) {
        final prof = ProjectProfile(
          path: '/p',
          targets: {'ipa'},
          prep: {PrepStep.clean},
          options: BuildOptions(mode: BuildMode.debug, flavor: 'dev', splitPerAbi: true),
          zipExport: false,
        );
        expect(preset.isActive(prof, HostOs.windows, dirs), isFalse);
        preset.apply(prof, HostOs.windows, dirs);
        expect(preset.isActive(prof, HostOs.windows, dirs), isTrue, reason: preset.name);
        expect(prof.options.mode, BuildMode.release);
        expect(prof.options.flavor, 'dev');
      }
    });

    test('only what this computer and project can build', () {
      expect(Preset.everything.targetsFor(HostOs.windows, dirs), {'windows', 'apk', 'appbundle', 'web'});
      expect(Preset.everythingNoAab.targetsFor(HostOs.windows, dirs), {'windows', 'apk', 'web'});
      expect(Preset.everythingNoAab.isOffered(HostOs.windows, dirs), isTrue);
      expect(Preset.everythingNoAab.isOffered(HostOs.windows, {'windows', 'web'}), isFalse);
      expect(Preset.windowsZip.targetsFor(HostOs.linux, dirs), isEmpty);
      expect(Preset.quickApk.targetsFor(HostOs.windows, {'web'}), isEmpty);
    });
  });

  group('version', () {
    test('increments', () {
      expect(bumpVersion('1.2.3+4', Bump.build), '1.2.3+5');
      expect(bumpVersion('1.2.3+4', Bump.patch), '1.2.4+5');
      expect(bumpVersion('1.2.3+4', Bump.minor), '1.3.0+5');
      expect(bumpVersion('1.2.3+4', Bump.major), '2.0.0+5');
      expect(bumpVersion('1.2.3', Bump.build), '1.2.3+1');
      expect(bumpVersion('1.2.0-beta.1+4', Bump.build), '1.2.0-beta.1+5');
      expect(bumpVersion('1.2.0-beta.1+4', Bump.patch), '1.2.0+5');
      expect(bumpVersion('', Bump.patch), isNull);
      expect(bumpVersion('1.2', Bump.patch), isNull);
    });

    test('only the version changes in the file', () {
      const text = '# top\r\nname: a\r\nversion: "1.0.0+1" # keep\r\ndeps:\r\n  version: 5\r\n';
      expect(
        setPubspecVersion(text, '1.0.1+2'),
        '# top\r\nname: a\r\nversion: 1.0.1+2 # keep\r\ndeps:\r\n  version: 5\r\n',
      );
      expect(setPubspecVersion('name: a\n', '1.0.0'), isNull);
    });

    test('the controller writes it and drops a fixed version', () async {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0+1');
      final c = await controller(root, [ProjectProfile(path: a)]);
      c.profile!.options.buildName = '0.0.1';
      expect(await c.bump(Bump.minor), isNull);
      expect(c.project!.version, '1.1.0+2');
      expect(c.profile!.options.buildName, isEmpty);
      expect(File(p.join(a, 'pubspec.yaml')).readAsStringSync(), contains('version: 1.1.0+2\n'));
    });
  });

  group('signing', () {
    Future<SigningKey> key(Uint8List bytes) {
      final f = File(p.join(tempDir().path, 'x.apk'))..writeAsBytesSync(bytes);
      return signingKeyOf(f.path);
    }

    test('reads the key of a file', () async {
      expect(await key(apkBytes(owner: 'CN=Android Debug')), SigningKey.debug);
      expect(await key(apkBytes(owner: 'CN=My Company')), SigningKey.release);
      expect(await key(apkBytes()), SigningKey.none);
      expect(
        await key(apkBytes(files: {'META-INF/ANDROIDD.RSA': 'O=Android, CN=Android Debug'})),
        SigningKey.debug,
      );
      expect(await key(apkBytes(files: {'META-INF/UPLOAD.RSA': 'CN=Me'})), SigningKey.release);
    });

    test('reads build.gradle', () {
      const template = '''
android { buildTypes {
  release {
    // Signing with the debug keys for now
    signingConfig = signingConfigs.getByName("debug")
  } } }''';
      expect(releaseUsesDebugKey(template), isTrue);
      expect(releaseUsesDebugKey('buildTypes { release { signingConfig signingConfigs.debug } }'), isTrue);
      expect(
        releaseUsesDebugKey(
          'buildTypes { getByName("release") { signingConfig = signingConfigs.getByName("debug") } }',
        ),
        isTrue,
      );
      expect(releaseUsesDebugKey(template.replaceFirst('"debug"', '"release"')), isFalse);
      expect(
        releaseUsesDebugKey('''
release {
  // signingConfig = signingConfigs.getByName("debug")
  signingConfig = signingConfigs.getByName("release")
}
debug { signingConfig = signingConfigs.getByName("debug") }'''),
        isFalse,
      );
    });

    test('warns before the build', () {
      List<Issue> issues(Set<String> targets, {bool debugKey = true}) => validate(
        l: en,
        project: ProjectInfo(
          path: '/p',
          hasPubspec: true,
          isFlutter: true,
          platformDirs: const {'android'},
          releaseDebugKey: debugKey,
        ),
        profile: ProjectProfile(path: '/p', targets: targets),
        host: HostOs.windows,
        sdkFound: true,
        fileExists: (_) => true,
      );
      expect(issues({'appbundle'}).single.severity, Severity.warning);
      expect(issues({'apk'}).single.severity, Severity.info);
      expect(issues({'apk', 'appbundle'}, debugKey: false), isEmpty);
    });
  });

  group('phone', () {
    test('device list', () {
      final d = parseDevices(
        '* daemon started successfully\nList of devices attached\n'
        'R58M123 device usb:1-1 product:x model:SM_G991B device:o1s transport_id:1\n'
        'emulator-5554          offline transport_id:2\n'
        'ABC unauthorized usb:2\n\n',
      );
      expect(d.map((x) => x.model), ['SM G991B', 'emulator-5554', 'ABC']);
      expect(d.map((x) => x.ready), [true, false, false]);
      expect(d[1].isEmulator, isTrue);
    });

    test('install results', () {
      InstallError? e(String s) => parseInstall(1, 'adb: failed to install a.apk: Failure [$s]').error;
      expect(parseInstall(0, 'Performing Streamed Install\nSuccess').ok, isTrue);
      expect(e('INSTALL_FAILED_UPDATE_INCOMPATIBLE: signatures do not match'), InstallError.otherKey);
      expect(e('INSTALL_FAILED_VERSION_DOWNGRADE'), InstallError.downgrade);
      expect(e('INSTALL_FAILED_NO_MATCHING_ABIS'), InstallError.wrongAbi);
      expect(e('INSTALL_FAILED_USER_RESTRICTED'), InstallError.refused);
      expect(e('SOMETHING'), InstallError.other);
      expect(parseInstall(1, 'x UPDATE_INCOMPATIBLE').needsUninstall, isTrue);
    });

    test('the APK that fits', () {
      const split = [
        '/o/app-armeabi-v7a-release.apk',
        '/o/app-arm64-v8a-release.apk',
        '/o/app-x86_64-release.apk',
      ];
      expect(pickApk(split, ['arm64-v8a', 'armeabi-v7a']), split[1]);
      expect(pickApk(split, ['x86']), isNull);
      expect(pickApk(['/o/app-release.apk'], ['x86']), '/o/app-release.apk');
    });

    test('the .exe of the project, not a helper', () {
      final root = tempDir();
      final a = makeProject(root, 'alpha', '1.0.0');
      File(p.join(a, 'windows', 'CMakeLists.txt')).writeAsStringSync('set(BINARY_NAME "Main App")');
      for (final n in ['helper.exe', 'Main App.exe']) {
        File(p.join(root.path, n)).createSync();
      }
      expect(findExe(root.path, a), p.join(root.path, 'Main App.exe'));
      expect(findExe(a), isNull);
    });
  });

  group('error summary', () {
    test('known problems', () {
      const cases = {
        'LINK : fatal error LNK1168: cannot open app.exe for writing': ErrorKind.fileLocked,
        'Building with plugins requires symlink support.': ErrorKind.developerMode,
        'You have not accepted the license agreements: licences have not been accepted':
            ErrorKind.androidLicenses,
        '[!] No Android SDK found. Try setting ANDROID_HOME': ErrorKind.noAndroidSdk,
        'Error: Unable to find suitable Visual Studio toolchain.': ErrorKind.noVisualStudio,
        'BUG! Unsupported class file major version 69': ErrorKind.javaVersion,
        "Keystore file 'C:\\k.jks' not found for signing config 'release'.": ErrorKind.keystore,
        'uses-sdk:minSdkVersion 21 cannot be smaller than version 24 declared': ErrorKind.minSdk,
        'java.lang.OutOfMemoryError: Java heap space': ErrorKind.outOfMemory,
        'There is not enough space on the disk.': ErrorKind.diskFull,
        'lib/main.dart:10:5: Error: Expected \';\' after this.': ErrorKind.dartCode,
        'Because a depends on b, version solving failed.': ErrorKind.packages,
        "Failed host lookup: 'pub.dev'": ErrorKind.network,
        '00:01 +1 -1: Some tests failed.': ErrorKind.tests,
        '3 issues found. (ran in 1.0s)': ErrorKind.analyzer,
      };
      cases.forEach((line, kind) {
        final s = summarizeError(['Running build…', line, 'exit']);
        expect(s.kind, kind, reason: line);
        expect(s.details, [line.trim()]);
      });
    });

    test('Gradle explains itself; otherwise the errors, or the last lines', () {
      final gradle = summarizeError([
        'FAILURE: Build failed with an exception.',
        '* What went wrong:',
        "Execution failed for task ':app:x'.",
        '> Odd thing',
        '* Try:',
        '> Run with --info',
      ]);
      expect(gradle.kind, ErrorKind.unknown);
      expect(gradle.details, ["Execution failed for task ':app:x'.", '> Odd thing']);
      expect(summarizeError(['a', 'some error here', 'b']).details, ['some error here']);
      expect(summarizeError(['a', 'b', 'c', 'd', '']).details, ['b', 'c', 'd']);
      expect(summarizeError([]).details, isEmpty);
    });
  });

  group('flutter releases', () {
    test('newer version of the same channel', () {
      final list = {
        'current_release': {'stable': 'h2', 'beta': 'h3'},
        'releases': [
          {'hash': 'h3', 'channel': 'beta', 'version': '3.52.0-0.1.pre'},
          {'hash': 'h2', 'channel': 'stable', 'version': '3.50.10'},
          {'hash': 'h1', 'channel': 'stable', 'version': '3.50.3'},
        ],
      };
      expect(newerRelease(list, 'stable', '3.50.3'), '3.50.10');
      expect(newerRelease(list, 'stable', '3.50.10'), isNull);
      expect(newerRelease(list, 'beta', '3.52.0-0.1.pre'), isNull);
      expect(newerRelease(const {}, 'stable', '1.0.0'), isNull);
    });

    test('version order', () {
      expect(compareVersions('3.50.0', '3.50.0-0.2.pre'), greaterThan(0));
      expect(compareVersions('3.50.0-0.10.pre', '3.50.0-0.2.pre'), greaterThan(0));
      expect(compareVersions('android-37.0', 'android-36'), greaterThan(0));
      expect(compareVersions('9.0', '10.0'), lessThan(0));
    });
  });

  group('tools', () {
    test('versions of a project', () {
      final d = tempDir().path;
      void put(String path, String text) => File(p.join(d, path))
        ..createSync(recursive: true)
        ..writeAsStringSync(text);
      put(
        'android/gradle/wrapper/gradle-wrapper.properties',
        r'distributionUrl=https\://services.gradle.org/distributions/gradle-9.1.0-all.zip',
      );
      put(
        'android/settings.gradle.kts',
        'plugins {\n id("com.android.application") version "9.0.1" apply false\n'
            ' id("org.jetbrains.kotlin.android") version "2.3.20" apply false\n}',
      );
      expect(projectTools(d).map((t) => t.version), ['9.1.0', '9.0.1', '2.3.20']);
      put('android/settings.gradle.kts', '');
      put('android/settings.gradle', "plugins { id 'com.android.application' version '8.1.0' apply false }");
      expect(projectTools(d).map((t) => t.version), ['9.1.0', '8.1.0', null]);
    });

    test('direct packages from the lock file', () {
      final t = lockedPackages('''
packages:
  http:
    dependency: "direct main"
    source: hosted
    version: "1.2.0"
  flutter:
    dependency: "direct main"
    source: sdk
    version: "0.0.0"
  meta:
    dependency: transitive
    source: hosted
    version: "1.0.0"
''');
      expect(t.single.name, 'http');
      expect(t.single.version, '1.2.0');
      expect(lockedPackages('nonsense'), isEmpty);
    });
  });

  test('knows when Windows hides notifications', () {
    expect(Notifier.isOff('    ToastEnabled    REG_DWORD    0x0\r\n'), isTrue);
    expect(Notifier.isOff('    ToastEnabled    REG_DWORD    0x1\r\n'), isFalse);
    expect(Notifier.isOff(''), isFalse);
  });
}
