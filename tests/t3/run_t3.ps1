param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [Parameter(Mandatory = $true)][string]$Work,
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu'
)

# T3: a hook class whose target type disappeared from the game must be skipped on its own,
# while every other hook class of the same assembly is still registered.
$ErrorActionPreference = 'Stop'
$tests = Split-Path -Parent $PSScriptRoot
$here = Join-Path $tests 't3'
$t3 = New-Item -ItemType Directory -Force -Path (Join-Path $Work 't3') | Select-Object -ExpandProperty FullName
$build = Join-Path $t3 'build'
$compile = New-Item -ItemType Directory -Force -Path (Join-Path $t3 'compile') | Select-Object -ExpandProperty FullName
$run = New-Item -ItemType Directory -Force -Path (Join-Path $t3 'run') | Select-Object -ExpandProperty FullName

$b = & (Join-Path $tests 'build-plugin.ps1') -RepoRoot $RepoRoot -OutputDir $build -GameDir $GameDir
$csc = $b.Csc
$fw = $b.Framework
$refs = $b.RefsDir
$stdRefs = @('/nostdlib+', "/r:$(Join-Path $fw 'mscorlib.dll')")

function Compile([string]$outFile, [string[]]$sourceList, [string[]]$extraRefs) {
    $target = if ([System.IO.Path]::GetExtension($outFile) -eq '.exe') { 'exe' } else { 'library' }
    $cscArgs = @('/nologo', "/target:$target", "/out:$outFile") + $stdRefs
    foreach ($r in $extraRefs) { $cscArgs += "/r:$r" }
    $cscArgs += $sourceList
    $log = & $csc $cscArgs 2>&1
    if ($LASTEXITCODE -ne 0 -or $log) {
        if ($log) { $log | ForEach-Object { Write-Host ($_ -as [string]) } }
        throw "compile failed: $outFile"
    }
}

# Stub targets: one assembly variant has StubTargets.Victim, the other does not.
Compile (Join-Path $compile 'MissingTarget.dll') @((Join-Path $here 'MissingTarget_present.cs')) @()
Compile (Join-Path $run 'MissingTarget.dll') @((Join-Path $here 'MissingTarget_absent.cs')) @()
Compile (Join-Path $run 'StableTarget.dll') @((Join-Path $here 'StableTarget.cs')) @()

# Test program: compiled against the present variant, so the hook class attribute binds at compile time.
$testRefs = @(
    (Join-Path $compile 'MissingTarget.dll'),
    (Join-Path $run 'StableTarget.dll'),
    $b.Dll,
    (Join-Path $refs '0Harmony.dll')
)
Compile (Join-Path $run 'JinGuKoreanPatch.Tests.exe') @((Join-Path $here 'Tests.cs')) $testRefs
Copy-Item $b.Dll (Join-Path $run 'JinGuKoreanPatch.dll') -Force
# HarmonyX in this BepInEx build resolves MonoMod at first use, so the runtime folder needs the
# whole BepInEx\core set, exactly as the installer lays it down next to the game.
Copy-Item (Join-Path $b.CoreDir '*.dll') -Destination $run -Force

Write-Host ''
Write-Host '=== T3 run'
$exe = Join-Path $run 'JinGuKoreanPatch.Tests.exe'
$out = & $exe 2>&1
$out | ForEach-Object { Write-Host ($_ -as [string]) }
$code = $LASTEXITCODE
Write-Host "T3 exit code: $code"
exit $code
