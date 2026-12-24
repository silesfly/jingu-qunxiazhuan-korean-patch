param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [Parameter(Mandatory = $true)][string]$OutputDir,
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu'
)

# Builds src/JinGuKoreanPatch with the Roslyn csc.exe shipped in Visual Studio and the game's own
# assemblies as references. The Windows host has no .NET SDK, so MSBuild/dotnet build cannot be used.
$ErrorActionPreference = 'Stop'

function Find-Csc {
    $found = @()
    foreach ($root in @("$env:ProgramFiles\Microsoft Visual Studio", "${env:ProgramFiles(x86)}\Microsoft Visual Studio")) {
        if (-not (Test-Path $root)) { continue }
        foreach ($ver in (Get-ChildItem $root -Directory -ErrorAction SilentlyContinue)) {
            foreach ($ed in (Get-ChildItem $ver.FullName -Directory -ErrorAction SilentlyContinue)) {
                $candidate = Join-Path $ed.FullName 'MSBuild\Current\Bin\Roslyn\csc.exe'
                if (Test-Path $candidate) { $found += $candidate }
            }
        }
    }
    if ($found.Count -eq 0) { throw 'Roslyn csc.exe not found under Visual Studio' }
    return $found[0]
}

$fw = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
$managed = Join-Path $GameDir 'JinGu_Data\Managed'
$core = Join-Path $GameDir 'BepInEx\core'
foreach ($p in @($managed, $core)) {
    if (-not (Test-Path $p)) { throw "missing game directory: $p" }
}

$out = New-Item -ItemType Directory -Force -Path $OutputDir | Select-Object -ExpandProperty FullName
$refs = New-Item -ItemType Directory -Force -Path (Join-Path $out 'refs') | Select-Object -ExpandProperty FullName
$src = Join-Path $RepoRoot 'src\JinGuKoreanPatch'
if (-not (Test-Path $src)) { throw "missing source directory: $src" }

$refFiles = @(
    (Join-Path $managed 'Assembly-CSharp.dll'),
    (Join-Path $managed 'UnityEngine.dll'),
    (Join-Path $managed 'UnityEngine.CoreModule.dll'),
    (Join-Path $managed 'UnityEngine.UI.dll'),
    (Join-Path $managed 'UnityEngine.TextRenderingModule.dll'),
    (Join-Path $managed 'Unity.TextMeshPro.dll'),
    (Join-Path $managed 'UnityEngine.TextCoreFontEngineModule.dll'),
    (Join-Path $core 'BepInEx.dll'),
    (Join-Path $core '0Harmony.dll')
)
foreach ($f in $refFiles) {
    if (-not (Test-Path $f)) { throw "missing reference: $f" }
    Copy-Item $f (Join-Path $refs (Split-Path $f -Leaf)) -Force
}

$csc = Find-Csc
$sources = Get-ChildItem $src -Filter '*.cs' | ForEach-Object { $_.FullName }
$dll = Join-Path $out 'JinGuKoreanPatch.dll'

$cscArgs = @(
    '/nologo', '/nostdlib+', '/target:library', '/langversion:latest', '/deterministic', '/warn:4',
    "/out:$dll",
    "/r:$(Join-Path $fw 'mscorlib.dll')",
    "/r:$(Join-Path $fw 'System.dll')",
    "/r:$(Join-Path $fw 'System.Core.dll')"
)
foreach ($f in (Get-ChildItem $refs -Filter '*.dll')) {
    $cscArgs += "/r:$($f.FullName)"
}
$cscArgs += $sources

Write-Host "build: $csc"
$log = & $csc $cscArgs 2>&1
$code = $LASTEXITCODE
if ($log) { $log | ForEach-Object { Write-Host ($_ -as [string]) } }
if ($code -ne 0) { throw "plugin build failed (exit $code)" }
$warningLines = @($log | Where-Object { $_ -match ': warning ' })
if ($warningLines.Count -gt 0) { throw "plugin build has $($warningLines.Count) warning(s)" }
if (-not (Test-Path $dll)) { throw "plugin build produced no dll" }

Write-Host ("plugin build OK: {0} ({1} bytes), warnings 0, errors 0" -f $dll, (Get-Item $dll).Length)
[pscustomobject]@{
    Csc      = $csc
    Framework = $fw
    RefsDir  = $refs
    CoreDir  = $core
    Dll      = $dll
    Warnings = $warningLines.Count
}
