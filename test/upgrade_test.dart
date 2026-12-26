@Timeout(Duration(minutes: 3))
library;

import 'dart:io';

import 'package:build_studio/src/logic/upgrade_error.dart';
import 'package:build_studio/src/models/project_profile.dart';
import 'package:build_studio/src/services/sdk_repo.dart';
import 'package:build_studio/src/state/flutter_upgrade.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers.dart';

void main() {
  group('why the upgrade stopped', () {
    // Copied from real runs of flutter 3.50 and git 2.56.
    const cases = {
      'Your flutter checkout has local changes that would be erased by upgrading. If you want to keep these changes,':
          UpgradeProblem.localChanges,
      'Unknown flutter tag. Abandoning upgrade to avoid destroying local changes.':
          UpgradeProblem.unknownVersion,
      "fatal: unable to access 'https://github.com/flutter/flutter.git/': Could not resolve host: github.com":
          UpgradeProblem.network,
      'Unable to upgrade Flutter: Your Flutter checkout is currently not on a release branch.':
          UpgradeProblem.noChannel,
      "fatal: Unable to create 'C:/src/flutter/.git/index.lock': File exists.": UpgradeProblem.locked,
      "error: unable to create file packages/x/y.dart: Filename too long": UpgradeProblem.longPaths,
      "fatal: detected dubious ownership in repository at 'C:/src/flutter'": UpgradeProblem.notTrusted,
      'Error: Unable to find git in your PATH.': UpgradeProblem.noGit,
      'Unable to upgrade Flutter: The current Flutter branch/channel is not tracking any remote repository.':
          UpgradeProblem.notOfficial,
      "error: unable to unlink old 'bin/internal/x': Permission denied": UpgradeProblem.inUse,
      'fatal: write error: No space left on device': UpgradeProblem.diskFull,
      'something else': UpgradeProblem.unknown,
    };
    cases.forEach((text, problem) {
      test(problem.name, () => expect(findUpgradeProblem(['Checking...', text]), problem));
    });

    test('a git problem is found inside the general message', () {
      expect(
        findUpgradeProblem([
          'The tool could not verify the status of the current flutter checkout. If it is okay to ignore',
          'potential local changes, then re-run this command with "--force".',
          "Error: fatal: detected dubious ownership in repository at 'C:/src/flutter'",
        ]),
        UpgradeProblem.notTrusted,
      );
    });

    test('force is offered only where it helps', () {
      expect(UpgradeProblem.values.where((x) => x.canForce), {
        UpgradeProblem.localChanges,
        UpgradeProblem.unknownVersion,
        UpgradeProblem.statusFailed,
      });
    });
  });

  test('reads git status', () {
    final files = parseStatus(
      ' M pubspec.lock\x00?? my file.txt\x00R  new.dart\x00old.dart\x00 D gone\x00UU both\x00',
    );
    expect(
      [for (final f in files) '${f.change.name} ${f.path}'],
      ['modified pubspec.lock', 'untracked my file.txt', 'renamed new.dart', 'deleted gone', 'conflict both'],
    );
    expect(RepoState(files: files).lost.length, 4);
    expect(RepoState(files: parseStatus(' M pubspec.lock\x00?? x\x00')).onlyGenerated, isTrue);
    expect(RepoState(files: files).onlyGenerated, isFalse);
    expect(RepoState(files: parseStatus('?? x\x00')).losesNothing, isTrue);
  });

  group('with a real git', () {
    late Directory root;
    late String sdk;
    late String backups;
    late List<List<String>> ran;
    var version = '1';

    String git(List<String> args) {
      final r = Process.runSync('git', [
        '-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'core.autocrlf=false', //
        ...args,
      ], workingDirectory: sdk);
      expect(r.exitCode, 0, reason: '$args ${r.stderr}');
      return '${r.stdout}'.trim();
    }

    void write(String name, String text) => File(p.join(sdk, name)).writeAsStringSync(text);
    String read(String name) => File(p.join(sdk, name)).readAsStringSync();

    /// Behaves like flutter upgrade: refuses local changes, or resets.
    Future<int> flutter(List<String> args, void Function(String) out) async {
      ran.add(args);
      if (!args.contains('--force') && git(['status', '-s', '-uno']).isNotEmpty) {
        out('Your flutter checkout has local changes that would be erased by upgrading.');
        return 1;
      }
      git(['reset', '--hard', 'origin/stable']);
      version = '2';
      return 0;
    }

    FlutterUpgrade upgrade({RunFlutter? run}) {
      final u = FlutterUpgrade(
        repo: SdkRepo(sdk),
        run: run ?? flutter,
        version: () => version,
        backupFolder: () async => backups,
      );
      addTearDown(u.dispose);
      return u;
    }

    setUp(() {
      root = tempDir();
      ran = [];
      version = '1';
      backups = p.join(root.path, 'backups');
      final remote = p.join(root.path, 'remote');
      sdk = remote;
      Directory(remote).createSync();
      git(['init', '-q', '-b', 'stable']);
      write('a.txt', 'one\n');
      write('pubspec.lock', 'lock\n');
      git(['add', '.']);
      git(['commit', '-qm', 'v1']);
      sdk = p.join(root.path, 'sdk');
      Process.runSync('git', ['-c', 'core.autocrlf=false', 'clone', '-q', remote, sdk]);
      sdk = remote;
      write('a.txt', 'two\n');
      git(['commit', '-qam', 'v2']);
      sdk = p.join(root.path, 'sdk');
      git(['fetch', '-q']);
    });

    test('nothing changed: updates at once', () async {
      final u = upgrade();
      await u.start();
      expect(u.stage, UpgradeStage.done);
      expect((u.from, u.to), ('1', '2'));
      expect(ran, [
        ['upgrade'],
      ]);
    });

    test('local changes: says so, shows them, and force keeps a usable copy', () async {
      write('a.txt', 'mine\n');
      write('notes.txt', 'new');
      git(['commit', '-qam', 'my commit']);
      write('pubspec.lock', 'changed\n');
      final mine = git(['rev-parse', 'HEAD']);

      final u = upgrade();
      await u.start();
      expect((u.stage, u.problem), (UpgradeStage.failed, UpgradeProblem.localChanges));
      expect(read('pubspec.lock'), 'changed\n');

      await u.review();
      expect([for (final f in u.state!.files) f.path], ['pubspec.lock', 'notes.txt']);
      expect(u.state!.commits.single, contains('my commit'));
      expect(await u.repo.diff(u.state!.files.first), contains('+changed'));

      await u.start(force: true);
      expect(u.stage, UpgradeStage.done);
      expect(ran.last, ['upgrade', '--force']);
      expect(read('a.txt'), 'two\n');
      expect(read('pubspec.lock'), 'lock\n');
      expect(read('notes.txt'), 'new');

      git(['apply', u.backupFile!]);
      expect(read('pubspec.lock'), 'changed\n');
      final branch = git(['branch', '--list', 'build-studio-backup-*', '--format=%(refname:short)']);
      expect(git(['rev-parse', branch]), mine);
    });

    test('no copy, no force', () async {
      write('a.txt', 'mine\n');
      File(backups).writeAsStringSync('a file where the folder should be');
      final u = upgrade();
      await u.start();
      await u.review();
      await u.start(force: true);
      expect(u.stage, UpgradeStage.review);
      expect(u.note, isNotNull);
      expect(ran.length, 1);
      expect(read('a.txt'), 'mine\n');

      u.setKeepBackup(false);
      await u.start(force: true);
      expect(u.stage, UpgradeStage.done);
      expect(u.backupFile, isNull);
    });

    test('a lock left behind is removed and the upgrade goes on', () async {
      final lock = File(p.join(sdk, '.git', 'index.lock'))..createSync();
      final u = upgrade(
        run: (args, out) async {
          if (!lock.existsSync()) return 0;
          out("fatal: Unable to create '${lock.path}': File exists.");
          return 128;
        },
      );
      await u.start();
      expect(u.problem, UpgradeProblem.locked);
      await u.repair(gitIsRunning: 'busy');
      // Another git on this computer makes the lock real.
      if (u.note == null) {
        expect(u.stage, UpgradeStage.done);
      } else {
        expect((u.note, lock.existsSync()), ('busy', true));
      }
    });

    test('long paths are allowed for the SDK only', () async {
      final u = upgrade(
        run: (args, out) async {
          final r = Process.runSync('git', ['config', '--local', 'core.longpaths'], workingDirectory: sdk);
          if ('${r.stdout}'.trim() == 'true') return 0;
          out('error: unable to create file x: Filename too long');
          return 1;
        },
      );
      await u.start();
      await u.repair(gitIsRunning: '');
      expect(u.stage, UpgradeStage.done);
    });

    test('when only the download failed, it continues instead of starting over', () async {
      final u = upgrade(
        run: (args, out) async {
          ran.add(args);
          if (args.contains('--continue')) return 0;
          out('Upgrading engine...');
          out('SocketException: Failed host lookup');
          return 1;
        },
      );
      await u.start();
      expect(u.problem, UpgradeProblem.network);
      await u.start();
      expect(ran.last, ['upgrade', '--continue', '--no-version-check']);
      expect(u.stage, UpgradeStage.done);
    });
  });

  test('runs outside the project, whose packages flutter would upgrade too', () async {
    final root = tempDir();
    final project = makeProject(root, 'alpha', '1.0.0+1');
    final c = await controller(root, [ProjectProfile(path: project)]);
    fakeProgram(
      p.dirname(p.dirname(c.sdk!.executable)),
      bat: ['echo CWD %CD%'],
      sh: [r'echo "CWD $(pwd -P)"'],
    );
    final u = c.flutterUpgrade();
    addTearDown(u.dispose);
    final work = u.start();
    await Future<void>.delayed(Duration.zero);
    expect(c.isLocked, isTrue);
    await work;
    expect(c.isLocked, isFalse);
    final cwd = u.lines.firstWhere((l) => l.startsWith('CWD ')).substring(4);
    final real = Directory(project).resolveSymbolicLinksSync();
    expect(p.equals(cwd, real), isFalse);
    expect(
      p.isWithin(Directory(cwd).resolveSymbolicLinksSync(), real),
      isTrue,
    ); // the temp folder that holds it
  });
}
