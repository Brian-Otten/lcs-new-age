[CmdletBinding()]
param(
    [string] $Pack = '',
    [ValidateRange(1,65535)] [int] $Port = 18474,
    [switch] $Rebuild,
    [switch] $BuildOnly,
    [switch] $Test,
    [switch] $Editor,
    [switch] $Offline
)

$ErrorActionPreference = 'Stop'
if ($Pack -and $Pack -cnotmatch '^[a-z][a-z0-9_-]{0,47}\z') {
    throw 'Use a lowercase pack ID starting with a letter, up to 48 characters including digits, hyphens and underscores.'
}
if ($Pack -and !$PSBoundParameters.ContainsKey('Port')) { $Port = 18475 }
if ($Editor -and $Pack) { throw 'The standalone editor reads stock maps and imports local files. Choose -Editor or -Pack.' }
if ($Editor -and !$PSBoundParameters.ContainsKey('Port')) { $Port = 18477 }
$buildPath = if ($Editor) { 'build/map-editor' } elseif ($Pack) { "build/web-$Pack" } else { 'build/web' }
$environment = @{}
foreach ($name in 'PATH','APPDATA','FLUTTER_ROOT','PUB_CACHE','FLUTTER_SUPPRESS_ANALYTICS','FLUTTER_WINDOWS') {
    $environment[$name] = [Environment]::GetEnvironmentVariable($name)
}

function Invoke-CheckedBuildStep {
    param([string] $Executable, [string[]] $Arguments)
    & $Executable @Arguments
    if ($LASTEXITCODE) { throw "$Executable $($Arguments -join ' ') failed ($LASTEXITCODE)." }
}

Push-Location $PSScriptRoot
try {
    if ($Test -or $BuildOnly -or $Rebuild -or !(Test-Path -LiteralPath "$buildPath/main.dart.js") -or !(Test-Path -LiteralPath "$buildPath/sw.js")) {
        $sharedSetup = Join-Path (Split-Path -Parent $PSScriptRoot) 'dev.ps1'
        $sharedSdk = Join-Path (Split-Path -Parent $PSScriptRoot) 'lcs-underground-edition/.tools/flutter/bin/flutter.bat'
        if ((Test-Path -LiteralPath $sharedSetup) -and (Test-Path -LiteralPath $sharedSdk)) {
            . $sharedSetup
        }
        $flutter = (Get-Command flutter.bat -CommandType Application).Source
        $env:FLUTTER_ROOT = Split-Path -Parent (Split-Path -Parent $flutter)
        $dart = Join-Path $env:FLUTTER_ROOT 'bin/cache/dart-sdk/bin/dart.exe'
        $get = @('pub', 'get', '--enforce-lockfile')
        if ($Offline) { $get += '--offline' }
        # Dart resolves the web and test packages without asking Flutter to
        # create Windows desktop plugin symlinks.
        Invoke-CheckedBuildStep $dart $get
        $check = @('--packages=.dart_tool/package_config.json', 'tool/check_content.dart')
        if ($Pack) { $check += $Pack }
        Invoke-CheckedBuildStep $dart $check
        Invoke-CheckedBuildStep $dart @('run', 'build_runner', 'build')
        if ($Test) {
            Invoke-CheckedBuildStep $dart @('analyze', 'lib', 'test', 'tool')
            Invoke-CheckedBuildStep $flutter @('test', '--no-pub', '--concurrency=2', '-r', 'expanded')
        }
        # Flutter compares previous outputs by path. Keep the same absolute
        # spelling as the default Windows build, even for custom pack folders.
        $output = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot $buildPath))
        $build = @('build','web','--no-pub','--no-wasm-dry-run',"--output=$output")
        if ($Pack) { $build += "--dart-define=TV_PACK=$Pack" }
        if ($Editor) { $build += '--target=lib/map_editor/main.dart' }
        Invoke-CheckedBuildStep $flutter $build
        Invoke-CheckedBuildStep $dart @('--packages=.dart_tool/package_config.json', 'tool/inject_service_worker.dart', $buildPath)
    }
    if (!$BuildOnly) {
        # An empty argument can be lost when Windows PowerShell invokes Node.
        if ($Editor) { & node.exe tool/play.mjs --editor $Port }
        elseif ($Pack) { & node.exe tool/play.mjs $Pack $Port }
        else { & node.exe tool/play.mjs --base $Port }
        if ($LASTEXITCODE) { throw 'Preview server stopped with an error.' }
    }
} finally {
    Pop-Location
    foreach ($name in $environment.Keys) {
        [Environment]::SetEnvironmentVariable($name, $environment[$name], 'Process')
    }
}
