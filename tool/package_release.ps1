# Packs build\windows\x64\runner\Release into dist\release\*.zip and takes the
# release notes from CHANGELOG.md. Fails when the tag, the version and the
# changelog do not agree. Used by .github/workflows/release.yml.
param([string]$Tag = '')
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot)

$utf8 = New-Object System.Text.UTF8Encoding $false
$pubspec = [IO.File]::ReadAllText("$PWD\pubspec.yaml", $utf8)
$version = [regex]::Match($pubspec, '(?m)^version:\s*([^\s+]+)').Groups[1].Value
if (-not $version) { throw 'No version in pubspec.yaml' }
if ($Tag -and $Tag -ne "v$version") { throw "The tag is $Tag but pubspec.yaml says $version" }

$changelog = [IO.File]::ReadAllText("$PWD\CHANGELOG.md", $utf8)
$section = [regex]::Match($changelog, "(?ms)^## $([regex]::Escape($version))\b[^\r\n]*\r?\n(.*?)(?=^## |\z)")
$notes = $section.Groups[1].Value.Trim()
if (-not $notes) { throw "CHANGELOG.md has nothing about $version" }

$build = "$PWD\build\windows\x64\runner\Release"
if (-not (Test-Path "$build\FlutterBuildStudio.exe")) { throw "No build in $build" }

$out = "$PWD\dist\release"
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
$name = "FlutterBuildStudio-$version-windows-x64"
New-Item -ItemType Directory "$out\$name" | Out-Null
Copy-Item "$build\*" "$out\$name" -Recurse

Copy-Item LICENSE, THIRD_PARTY_LICENSES.md, docs\PLATFORMS.md "$out\$name"

# The C++ runtime, for computers that do not have it.
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products * -property installationPath
$crt = Get-ChildItem "$vs\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory | Sort-Object FullName | Select-Object -Last 1
if (-not $crt) { throw 'The C++ runtime was not found in Visual Studio' }
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
  Copy-Item (Join-Path $crt.FullName $dll) "$out\$name"
}

Compress-Archive "$out\$name" "$out\$name.zip"
Remove-Item "$out\$name" -Recurse -Force
[IO.File]::WriteAllText("$out\notes.md", $notes + "`n", $utf8)
Write-Host "$out\$name.zip"
