[CmdletBinding()]
param(
    [string] $Pack = '',
    [ValidateRange(1,65535)] [int] $Port = 18480,
    [switch] $Rebuild,
    [switch] $BuildOnly,
    [switch] $Test,
    [switch] $Editor,
    [switch] $Preview,
    [switch] $Offline
)

$ErrorActionPreference = 'Stop'
if ($Pack -and $Pack -cnotmatch '^[a-z][a-z0-9_-]{0,47}\z') {
    throw 'Use a lowercase pack ID starting with a letter, up to 48 characters including digits, hyphens and underscores.'
}
if ($Editor -and $Preview) { throw 'Choose -Editor or -Preview.' }
if (!$Preview -and $Pack -eq 'stock') { throw 'Omit -Pack to play the original data.' }
if (!$PSBoundParameters.ContainsKey('Port')) {
    if ($Editor) { $Port = 18477 }
    elseif ($Preview) { $Port = if ($Pack) { 18475 } else { 18474 } }
    elseif ($Pack) { $Port = 18481 }
}
if ($Editor -and $Pack) { throw 'The standalone editor reads stock maps and imports local files. Choose -Editor or -Pack.' }
$buildPath = if ($Editor) { 'build/map-editor' } elseif ($Preview) { 'build/web' } else { 'build/terra-web' }
if ($Pack) { $buildPath += "-$Pack" }
$terra = !$Preview -and !$Editor
$environment = @{}
foreach ($name in 'PATH','APPDATA','FLUTTER_ROOT','PUB_CACHE','FLUTTER_SUPPRESS_ANALYTICS','FLUTTER_WINDOWS','TV_TEST_DATA') {
    $environment[$name] = [Environment]::GetEnvironmentVariable($name)
}

function Invoke-CheckedBuildStep {
    param([string] $Executable, [string[]] $Arguments)
    & $Executable @Arguments
    if ($LASTEXITCODE) { throw "$Executable $($Arguments -join ' ') failed ($LASTEXITCODE)." }
}

function Get-TerraBuildTool {
    param([string] $Name)
    # A real installation and a Windows app alias can both match. Follow
    # PATH order and pass only one executable path to the build step.
    (Get-Command $Name -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
}

Push-Location $PSScriptRoot
try {
    if ($terra -and $Pack -and !$Test -and !$Rebuild -and (Test-Path -LiteralPath 'build/terra-web/terra/content.json') -and !(Test-Path -LiteralPath 'build/terra-web/terra/simulation.wasm')) {
        # A data-only pack needs the Python standard library and an installed game.
        $localPython = Join-Path $env:USERPROFILE '.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe'
        $python = if (Test-Path -LiteralPath $localPython) { $localPython } else { Get-TerraBuildTool 'python.exe' }
        Invoke-CheckedBuildStep $python @('tool/stage_terra.py','--reuse','--pack',$Pack)
    } elseif ($Test -or $BuildOnly -or $Rebuild -or !(Test-Path -LiteralPath "$buildPath/main.dart.js") -or !(Test-Path -LiteralPath "$buildPath/sw.js") -or ($terra -and (!(Test-Path -LiteralPath "$buildPath/terra/content.json") -or (Test-Path -LiteralPath "$buildPath/terra/simulation.wasm")))) {
        $sharedSetup = Join-Path (Split-Path -Parent $PSScriptRoot) 'dev.ps1'
        $sharedSdk = Join-Path (Split-Path -Parent $PSScriptRoot) 'lcs-underground-edition/.tools/flutter/bin/flutter.bat'
        if ((Test-Path -LiteralPath $sharedSetup) -and (Test-Path -LiteralPath $sharedSdk)) {
            . $sharedSetup
        }
        $flutter = Get-TerraBuildTool 'flutter.bat'
        $env:FLUTTER_ROOT = Split-Path -Parent (Split-Path -Parent $flutter)
        $dart = Join-Path $env:FLUTTER_ROOT 'bin/cache/dart-sdk/bin/dart.exe'
        $get = @('pub', 'get', '--enforce-lockfile')
        if ($Offline) { $get += '--offline' }
        # Dart resolves the web and test packages without asking Flutter to
        # create Windows desktop plugin symlinks.
        Invoke-CheckedBuildStep $dart $get
        $check = @('--packages=.dart_tool/package_config.json', 'tool/check_content.dart')
        if ($Pack -and $Preview) { $check += $Pack }
        Invoke-CheckedBuildStep $dart $check
        Invoke-CheckedBuildStep $dart @('run', 'build_runner', 'build')
        if (!$Preview) { $python = Get-TerraBuildTool 'python.exe' }
        if ($terra) {
            New-Item -ItemType Directory -Force -Path 'build/terra-dart' | Out-Null
            Invoke-CheckedBuildStep $dart @('compile','js','-O2','--no-source-maps','lib/terra/worker.dart','-o','build/terra-dart/simulation.js')
        }
        if ($Test) {
            Invoke-CheckedBuildStep $dart @('analyze', 'lib', 'test', 'tool')
            Invoke-CheckedBuildStep $flutter @('test', '--no-pub', '--concurrency=2', '-r', 'expanded')
        }
        # Flutter compares previous outputs by path. Keep the same absolute
        # spelling as the default Windows build, even for custom pack folders.
        $output = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot $buildPath))
        $build = @('build','web','--no-pub','--no-wasm-dry-run',"--output=$output")
        if ($Pack -and $Preview) { $build += "--dart-define=TV_PACK=$Pack" }
        if ($Editor) { $build += '--target=lib/map_editor/main.dart' }
        if ($terra) { $build += '--target=lib/terra/main.dart' }
        Invoke-CheckedBuildStep $flutter $build
        if ($Editor) {
            Invoke-CheckedBuildStep $python @('tool/stage_terra.py', $buildPath, '--editor')
        }
        if ($terra) {
            $stage = @('tool/stage_terra.py', $buildPath)
            if ($Pack) { $stage += @('--pack', $Pack) }
            Invoke-CheckedBuildStep $python $stage
            if (!$Pack) { Invoke-CheckedBuildStep $python @('tool/check_terra_source.py', $buildPath) }
            if ($Test) {
                Invoke-CheckedBuildStep $python @('tool/test_terra_content.py')
                $env:TV_TEST_DATA = (Join-Path $output 'terra')
                Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_campaign.cjs')
                if (!$Pack) {
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_armies.cjs')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_save_errors.cjs')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_routes.cjs', '--siege')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_locations.cjs')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_activity.cjs')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_paging.cjs')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_map.cjs')
                    Invoke-CheckedBuildStep 'node.exe' @('tool/offline_test/terra_monthly.cjs')
                }
            }
        }
        Invoke-CheckedBuildStep $dart @('--packages=.dart_tool/package_config.json', 'tool/inject_service_worker.dart', $buildPath)
    }
    if (!$BuildOnly) {
        # An empty argument can be lost when Windows PowerShell invokes Node.
        if ($Editor) { & node.exe tool/play.mjs --editor $Port }
        elseif ($Preview -and $Pack) { & node.exe tool/play.mjs --preview $Pack $Port }
        elseif ($Preview) { & node.exe tool/play.mjs --base $Port }
        elseif ($Pack) { & node.exe tool/play.mjs --terra $Pack $Port }
        else { & node.exe tool/play.mjs --stock $Port }
        if ($LASTEXITCODE) { throw 'Local server stopped with an error.' }
    }
} finally {
    Pop-Location
    foreach ($name in $environment.Keys) {
        [Environment]::SetEnvironmentVariable($name, $environment[$name], 'Process')
    }
}
