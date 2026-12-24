param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [Parameter(Mandatory = $true)][string]$ReleaseZip,
    [Parameter(Mandatory = $true)][string]$Work
)

# T5: install -> uninstall must return the game folder to its pre-install state, must never delete
# anything the installer did not create, and must refuse to act on a damaged install record.
# Every scenario runs in a throw-away fake game folder under $Work; the real game is never touched.
$ErrorActionPreference = 'Stop'

$tmp = Join-Path $Work 't5'
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

$script:fails = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    if ($ok) { Write-Host "[PASS] $name" } else { Write-Host "[FAIL] $name $detail"; $script:fails++ }
}

function Write-Dummy([string]$path, [string]$text) {
    $dir = Split-Path $path -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-State([string]$root) {
    $map = @{}
    Get-ChildItem -Path $root -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length).TrimStart('\')
        if ($_.PSIsContainer) { $map["D|$rel"] = 'dir' }
        else { $map["F|$rel"] = (Get-FileHash -Path $_.FullName -Algorithm SHA256).Hash }
    }
    return $map
}

function Get-StateExcept([string]$root, [string]$pattern) {
    $map = Get-State $root
    foreach ($k in @($map.Keys)) { if ($k -match $pattern) { $map.Remove($k) } }
    return $map
}

function Compare-State([string]$label, $before, $after) {
    $added = @($after.Keys | Where-Object { -not $before.ContainsKey($_) })
    $removed = @($before.Keys | Where-Object { -not $after.ContainsKey($_) })
    $changed = @($before.Keys | Where-Object { $after.ContainsKey($_) -and $before[$_] -ne $after[$_] })
    Check "$label : no extra entries left behind" ($added.Count -eq 0) ("added: " + ($added -join ', '))
    Check "$label : no missing entries" ($removed.Count -eq 0) ("missing: " + ($removed -join ', '))
    Check "$label : every file hash unchanged" ($changed.Count -eq 0) ("changed: " + ($changed -join ', '))
}

function New-FakeGame([string]$name) {
    $root = Join-Path $tmp $name
    $game = Join-Path $root 'game'
    New-Item -ItemType Directory -Force -Path $game | Out-Null
    Write-Dummy (Join-Path $game 'JinGu.exe') 'dummy game executable'
    Write-Dummy (Join-Path $game 'JinGu_Data\app.info') 'JinGu'
    return $game
}

function Invoke-Batch([string]$scriptPath, [string]$gameDir, [string]$label) {
    if (-not ($gameDir -replace '"', '').StartsWith($tmp, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "refusing to run installer outside the scratch area: $gameDir"
    }
    $env:JINGU_GAME_DIR = $gameDir
    $log = Join-Path $tmp ("log-" + $label + ".txt")
    $p = Start-Process -FilePath $env:ComSpec `
        -ArgumentList @('/c', '"' + $scriptPath + '" <nul') `
        -Wait -PassThru -NoNewWindow -RedirectStandardOutput $log -RedirectStandardError ($log + '.err')
    $text = ''
    if (Test-Path $log) { $text = Get-Content $log -Raw -Encoding UTF8 }
    Remove-Item Env:\JINGU_GAME_DIR -ErrorAction SilentlyContinue
    return [pscustomobject]@{ Code = $p.ExitCode; Output = $text }
}

function Copy-Tree([string]$source, [string]$destination) {
    New-Item -ItemType Directory -Force -Path $destination | Out-Null
    Copy-Item -Path (Join-Path $source '*') -Destination $destination -Recurse -Force
}

function Add-OtherMod([string]$game, [string]$tag = 'Other') {
    Write-Dummy (Join-Path $game ("BepInEx\plugins\" + $tag + "Mod\" + $tag + "Mod.dll")) 'other mod payload'
    Write-Dummy (Join-Path $game ("BepInEx\config\" + $tag + "Mod.cfg")) ('[' + $tag + ']')
    Write-Dummy (Join-Path $game ("BepInEx\patchers\" + $tag + "Patcher.dll")) 'other patcher payload'
}

function Write-Record([string]$game, [string]$stateDir, [string[]]$lines) {
    $dir = Join-Path $game $stateDir
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Write-Dummy (Join-Path $dir 'jingu-install.txt') (($lines -join "`r`n") + "`r`n")
}

# Packages: the released v1.0.2 zip, once with the new scripts and once left untouched (old scripts).
$pkgNew = Join-Path $tmp 'pkg-new'
$pkgOld = Join-Path $tmp 'pkg-old'
Expand-Archive -Path $ReleaseZip -DestinationPath $pkgNew -Force
Expand-Archive -Path $ReleaseZip -DestinationPath $pkgOld -Force
Copy-Item (Join-Path $RepoRoot 'install.cmd') (Join-Path $pkgNew 'install.cmd') -Force
Copy-Item (Join-Path $RepoRoot 'uninstall.cmd') (Join-Path $pkgNew 'uninstall.cmd') -Force
$instNew = Join-Path $pkgNew 'install.cmd'
$uninstNew = Join-Path $pkgNew 'uninstall.cmd'

$loaderFiles = @('winhttp.dll', 'doorstop_config.ini', '.doorstop_version', 'BepInEx\core\BepInEx.dll', 'unstripped_corlib\mscorlib.dll')

# ---------------------------------------------------------------- (a) no BepInEx at all
Write-Host ''
Write-Host '=== (a) game folder without BepInEx'
$gameA = New-FakeGame 'a-no-bepinex'
$before = Get-State $gameA
$r1 = Invoke-Batch $instNew $gameA 'a-install'
Check '(a) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
Check '(a) install output has no error lines' (-not ($r1.Output -match '\[오류\]')) ("output: " + $r1.Output)
Check '(a) install record written' (Test-Path (Join-Path $gameA 'JinGuPatchState\jingu-install.txt'))
$mani = Get-Content (Join-Path $gameA 'JinGuPatchState\jingu-install.txt') -Raw -Encoding UTF8
Check '(a) record marks new loader files' ($mani -match 'created_tree\|BepInEx\\core')
Check '(a) record marks new plugin folder' ($mani -match 'created_tree\|BepInEx\\plugins\\JinGuKoreanPatch')
Check '(a) record marks new patcher dll' ($mani -match 'created\|BepInEx\\patchers\\JinGuFontUnstripper\.dll')
Check '(a) record is in JinGuPatchState only' (-not (Test-Path (Join-Path $gameA 'HyupPatch')))
# BepInEx creates this at first run; uninstall must remove it even though the installer did not.
Write-Dummy (Join-Path $gameA 'BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg') '[Font]'
$r2 = Invoke-Batch $uninstNew $gameA 'a-uninstall'
Check '(a) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Compare-State '(a)' $before (Get-State $gameA)

# ---------------------------------------------------------------- (b) BepInEx with other mods
Write-Host ''
Write-Host '=== (b) existing BepInEx with another mod'
$gameB = New-FakeGame 'b-other-mods'
Write-Dummy (Join-Path $gameB 'BepInEx\core\BepInEx.dll') 'user bepinex core (older build)'
Write-Dummy (Join-Path $gameB 'BepInEx\core\Mono.Cecil.dll') 'user cecil'
Write-Dummy (Join-Path $gameB 'BepInEx\config\BepInEx.cfg') '[Logging]'
Write-Dummy (Join-Path $gameB 'doorstop_config.ini') "[UnityDoorstop]`r`nenabled=true`r`ntargetAssembly=BepInEx\core\BepInEx.Preloader.dll"
Write-Dummy (Join-Path $gameB '.doorstop_version') '3.4.0-user'
Write-Dummy (Join-Path $gameB 'winhttp.dll') 'user doorstop proxy'
Add-OtherMod $gameB
$before = Get-State $gameB
$otherModHash = (Get-FileHash (Join-Path $gameB 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash
$r1 = Invoke-Batch $instNew $gameB 'b-install'
Check '(b) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$mani = Get-Content (Join-Path $gameB 'JinGuPatchState\jingu-install.txt') -Raw -Encoding UTF8
Check '(b) record keeps a copy of the user doorstop file' ($mani -match 'restore\|doorstop_config\.ini\|backup\\')
Check '(b) record keeps a copy of the user BepInEx core' ($mani -match 'merged_tree\|BepInEx\\core\|backup\\trees\\')
Check '(b) our plugin folder is never recorded as a restore target' (-not ($mani -match 'restore\|BepInEx\\plugins\\JinGuKoreanPatch'))
Check '(b) other mod untouched by install' ((Get-FileHash (Join-Path $gameB 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash -eq $otherModHash)
$r2 = Invoke-Batch $uninstNew $gameB 'b-uninstall'
Check '(b) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Compare-State '(b)' $before (Get-State $gameB)

# ---------------------------------------------------------------- (c) user doorstop settings only
Write-Host ''
Write-Host '=== (c) game folder with its own doorstop settings'
$gameC = New-FakeGame 'c-user-doorstop'
Write-Dummy (Join-Path $gameC 'doorstop_config.ini') "[UnityDoorstop]`r`nenabled=false`r`ntargetAssembly=MyLoader\MyLoader.dll"
$before = Get-State $gameC
$r1 = Invoke-Batch $instNew $gameC 'c-install'
Check '(c) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$installedCfg = Get-Content (Join-Path $gameC 'doorstop_config.ini') -Raw -Encoding UTF8
$packageCfg = Get-Content (Join-Path $pkgNew 'doorstop_config.ini') -Raw -Encoding UTF8
Check '(c) installer replaced the user doorstop config during install' ($installedCfg -eq $packageCfg)
$r2 = Invoke-Batch $uninstNew $gameC 'c-uninstall'
Check '(c) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Compare-State '(c)' $before (Get-State $gameC)
Check '(c) user doorstop content restored' ((Get-Content (Join-Path $gameC 'doorstop_config.ini') -Raw -Encoding UTF8) -match 'MyLoader')

# Quoted folder path: users paste "C:\\...\\JinGu" from Explorer, the scripts strip the quotes.
$quoted = '"' + $gameC + '"'
$rq = Invoke-Batch $instNew $quoted 'c-install-quoted'
Check '(c) install accepts a quoted folder path' ($rq.Code -eq 0) ("exit=" + $rq.Code)
$ru = Invoke-Batch $uninstNew $quoted 'c-uninstall-quoted'
Check '(c) uninstall accepts a quoted folder path' ($ru.Code -eq 0) ("exit=" + $ru.Code)
Compare-State '(c quoted)' $before (Get-State $gameC)

# ---------------------------------------------------------------- (d) old v1.0.2 install, no record
Write-Host ''
Write-Host '=== (d) folder installed by v1.0.2 (no install record)'
$gameD = New-FakeGame 'd-legacy-v102'
Copy-Item (Join-Path $pkgOld 'winhttp.dll') $gameD -Force
Copy-Item (Join-Path $pkgOld 'doorstop_config.ini') $gameD -Force
Copy-Item (Join-Path $pkgOld '.doorstop_version') $gameD -Force
Copy-Tree (Join-Path $pkgOld 'BepInEx\core') (Join-Path $gameD 'BepInEx\core')
Copy-Tree (Join-Path $pkgOld 'unstripped_corlib') (Join-Path $gameD 'unstripped_corlib')
Copy-Tree (Join-Path $pkgOld 'BepInEx\patchers') (Join-Path $gameD 'BepInEx\patchers')
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameD 'BepInEx\plugins\JinGuKoreanPatch')
Write-Dummy (Join-Path $gameD 'BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg') '[Font]'
Add-OtherMod $gameD
$otherModHash = (Get-FileHash (Join-Path $gameD 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash
Check '(d) no install record before uninstall' (-not (Test-Path (Join-Path $gameD 'JinGuPatchState\jingu-install.txt')))
$r = Invoke-Batch $uninstNew $gameD 'd-uninstall'
Check '(d) uninstall exit code 0' ($r.Code -eq 0) ("exit=" + $r.Code)
Check '(d) uninstall says the shared loader is kept' ($r.Output -match 'unstripped_corlib' -and $r.Output -match 'winhttp\.dll')
Check '(d) our plugin folder removed' (-not (Test-Path (Join-Path $gameD 'BepInEx\plugins\JinGuKoreanPatch')))
Check '(d) our patcher dll removed' (-not (Test-Path (Join-Path $gameD 'BepInEx\patchers\JinGuFontUnstripper.dll')))
Check '(d) our config removed' (-not (Test-Path (Join-Path $gameD 'BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg')))
Check '(d) no file of ours left' (((Get-ChildItem $gameD -Recurse -Force | Where-Object { $_.Name -match 'JinGuKoreanPatch|JinGuFontUnstripper' }).Count) -eq 0)
Check '(d) other mod survives' ((Get-FileHash (Join-Path $gameD 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash -eq $otherModHash)
Check '(d) other patcher survives' (Test-Path (Join-Path $gameD 'BepInEx\patchers\OtherPatcher.dll'))
foreach ($f in $loaderFiles) {
    Check ("(d) shared loader kept: " + $f) (Test-Path (Join-Path $gameD $f))
}

# ---------------------------------------------------------------- (e) install twice, then uninstall
Write-Host ''
Write-Host '=== (e) reinstall over a folder that already has another mod in BepInEx\plugins'
$gameE = New-FakeGame 'e-reinstall'
Write-Dummy (Join-Path $gameE 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
Add-OtherMod $gameE
$loaderPattern = 'BepInEx|winhttp\.dll|doorstop_config\.ini|\.doorstop_version|unstripped_corlib|JinGuPatchState'
$before = Get-StateExcept $gameE $loaderPattern
$otherModHash = (Get-FileHash (Join-Path $gameE 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash
$r1 = Invoke-Batch $instNew $gameE 'e-install1'
Check '(e) first install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$r2 = Invoke-Batch $instNew $gameE 'e-install2'
Check '(e) second install exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Check '(e) same-version reinstall output has no error lines' (-not ($r2.Output -match '\[오류\]')) ("output: " + $r2.Output)
Check '(e) record still holds the original doorstop copy' ((Get-Content (Join-Path $gameE 'JinGuPatchState\jingu-install.txt') -Raw -Encoding UTF8) -match 'restore\|doorstop_config\.ini')
$r3 = Invoke-Batch $uninstNew $gameE 'e-uninstall'
Check '(e) uninstall exit code 0' ($r3.Code -eq 0) ("exit=" + $r3.Code)
Check '(e) our plugin folder removed' (-not (Test-Path (Join-Path $gameE 'BepInEx\plugins\JinGuKoreanPatch')))
Check '(e) our patcher dll removed' (-not (Test-Path (Join-Path $gameE 'BepInEx\patchers\JinGuFontUnstripper.dll')))
Check '(e) patch config removed' (-not (Test-Path (Join-Path $gameE 'BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg')))
Check '(e) other mod survives' ((Get-FileHash (Join-Path $gameE 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash -eq $otherModHash)
Check '(e) shared loader kept for the other mod: winhttp.dll' (Test-Path (Join-Path $gameE 'winhttp.dll'))
Check '(e) shared loader kept for the other mod: BepInEx\core' (Test-Path (Join-Path $gameE 'BepInEx\core\BepInEx.dll'))
Check '(e) uninstall announces the kept loader and the backups' ($r3.Output -match '다른 모드' -and $r3.Output -match 'JinGuPatchState')
Check '(e) backups kept in the state folder' (Test-Path (Join-Path $gameE 'JinGuPatchState\jingu-install.txt'))
Compare-State '(e) files outside the loader' $before (Get-StateExcept $gameE $loaderPattern)

# ---------------------------------------------------------------- (f) another installer's HyupPatch folder
Write-Host ''
Write-Host '=== (f) game folder that already has a HyupPatch folder'
$gameF = New-FakeGame 'f-hyuppatch'
Write-Record $gameF 'HyupPatch' @('HYUP-INSTALL|1', 'patcher|HyupPatcher', 'created|HyupPatcher\HyupPatcher.dll')
Write-Dummy (Join-Path $gameF 'HyupPatch\backup\1.bak') 'hyup-patcher backup payload'
Write-Dummy (Join-Path $gameF 'HyupPatcher\HyupPatcher.dll') 'hyup-patcher payload'
$before = Get-State $gameF
$r1 = Invoke-Batch $instNew $gameF 'f-install'
Check '(f) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$r2 = Invoke-Batch $uninstNew $gameF 'f-uninstall'
Check '(f) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Compare-State '(f)' $before (Get-State $gameF)

# ---------------------------------------------------------------- (g) v1.0.2 folder, install, uninstall
Write-Host ''
Write-Host '=== (g) install over a v1.0.2 folder, then uninstall'
$gameG = New-FakeGame 'g-over-v102'
Copy-Item (Join-Path $pkgOld 'winhttp.dll') $gameG -Force
Copy-Item (Join-Path $pkgOld 'doorstop_config.ini') $gameG -Force
Copy-Item (Join-Path $pkgOld '.doorstop_version') $gameG -Force
Copy-Tree (Join-Path $pkgOld 'BepInEx\core') (Join-Path $gameG 'BepInEx\core')
Copy-Tree (Join-Path $pkgOld 'unstripped_corlib') (Join-Path $gameG 'unstripped_corlib')
Copy-Tree (Join-Path $pkgOld 'BepInEx\patchers') (Join-Path $gameG 'BepInEx\patchers')
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameG 'BepInEx\plugins\JinGuKoreanPatch')
Add-OtherMod $gameG
$ourPattern = 'JinGuKoreanPatch|JinGuFontUnstripper'
$before = Get-StateExcept $gameG $ourPattern
$otherModHash = (Get-FileHash (Join-Path $gameG 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash
$r1 = Invoke-Batch $instNew $gameG 'g-install'
Check '(g) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
Check '(g) install output has no error lines' (-not ($r1.Output -match '\[오류\]')) ("output: " + $r1.Output)
$mani = Get-Content (Join-Path $gameG 'JinGuPatchState\jingu-install.txt') -Raw -Encoding UTF8
Check '(g) old patch folder is recorded as ours (created_tree)' ($mani -match 'created_tree\|BepInEx\\plugins\\JinGuKoreanPatch')
Check '(g) old patcher dll is recorded as ours (created)' ($mani -match 'created\|BepInEx\\patchers\\JinGuFontUnstripper\.dll')
$r2 = Invoke-Batch $uninstNew $gameG 'g-uninstall'
Check '(g) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Check '(g) no file of ours left' (((Get-ChildItem $gameG -Recurse -Force | Where-Object { $_.Name -match $ourPattern }).Count) -eq 0)
Check '(g) install record folder removed' (-not (Test-Path (Join-Path $gameG 'JinGuPatchState')))
Check '(g) loader restored to the v1.0.2 files' ((Get-Content (Join-Path $gameG 'doorstop_config.ini') -Raw -Encoding UTF8) -eq (Get-Content (Join-Path $pkgOld 'doorstop_config.ini') -Raw -Encoding UTF8))
Compare-State '(g)' $before (Get-StateExcept $gameG $ourPattern)
Check '(g) other mod survives the round trip' ((Get-FileHash (Join-Path $gameG 'BepInEx\plugins\OtherMod\OtherMod.dll') -Algorithm SHA256).Hash -eq $otherModHash)

# ---------------------------------------------------------------- (h) mod added after install
Write-Host ''
Write-Host '=== (h) user adds another mod after install, then uninstalls'
$gameH = New-FakeGame 'h-mod-after-install'
$r1 = Invoke-Batch $instNew $gameH 'h-install'
Check '(h) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$afterInstall = Get-State $gameH
Add-OtherMod $gameH 'Later'
$laterHash = (Get-FileHash (Join-Path $gameH 'BepInEx\plugins\LaterMod\LaterMod.dll') -Algorithm SHA256).Hash
$r2 = Invoke-Batch $uninstNew $gameH 'h-uninstall'
Check '(h) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Check '(h) uninstall announces the kept loader and backups' ($r2.Output -match 'BepInEx\\core' -and $r2.Output -match 'JinGuPatchState')
Check '(h) our plugin folder removed' (-not (Test-Path (Join-Path $gameH 'BepInEx\plugins\JinGuKoreanPatch')))
Check '(h) our patcher dll removed' (-not (Test-Path (Join-Path $gameH 'BepInEx\patchers\JinGuFontUnstripper.dll')))
Check '(h) new mod survives' ((Get-FileHash (Join-Path $gameH 'BepInEx\plugins\LaterMod\LaterMod.dll') -Algorithm SHA256).Hash -eq $laterHash)
Check '(h) new patcher survives' (Test-Path (Join-Path $gameH 'BepInEx\patchers\LaterPatcher.dll'))
$afterUninstall = Get-State $gameH
foreach ($f in $loaderFiles) {
    Check ("(h) loader file untouched: " + $f) ($afterUninstall["F|$f"] -eq $afterInstall["F|$f"])
}
Check '(h) install backups kept for the loader' (Test-Path (Join-Path $gameH 'JinGuPatchState'))

# ---------------------------------------------------------------- (i) empty path in the record
Write-Host ''
Write-Host '=== (i) install record with an empty path'
$gameI = New-FakeGame 'i-empty-path'
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameI 'BepInEx\plugins\JinGuKoreanPatch')
Copy-Item (Join-Path $pkgOld 'winhttp.dll') $gameI -Force
Write-Record $gameI 'JinGuPatchState' @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'created|winhttp.dll', 'created_tree|')
$before = Get-State $gameI
$r = Invoke-Batch $uninstNew $gameI 'i-uninstall'
Check '(i) uninstall refuses a record with an empty path' ($r.Code -ne 0) ("exit=" + $r.Code)
Compare-State '(i)' $before (Get-State $gameI)
Check '(i) game folder still there' (Test-Path (Join-Path $gameI 'JinGu.exe'))

# ---------------------------------------------------------------- (j) path outside the fixed list
Write-Host ''
Write-Host '=== (j) install record with a path the installer never writes'
$gameJ = New-FakeGame 'j-unknown-path'
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameJ 'BepInEx\plugins\JinGuKoreanPatch')
Write-Record $gameJ 'JinGuPatchState' @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'created|JinGu.exe', 'created_tree|JinGu_Data')
$before = Get-State $gameJ
$r = Invoke-Batch $uninstNew $gameJ 'j-uninstall'
Check '(j) uninstall refuses an unknown path' ($r.Code -ne 0) ("exit=" + $r.Code)
Compare-State '(j)' $before (Get-State $gameJ)
Check '(j) game executable untouched' (Test-Path (Join-Path $gameJ 'JinGu.exe'))
Check '(j) our plugin folder still untouched' (Test-Path (Join-Path $gameJ 'BepInEx\plugins\JinGuKoreanPatch\JinGuKoreanPatch.dll'))

# ---------------------------------------------------------------- (k) missing backup
Write-Host ''
Write-Host '=== (k) install record whose backup is gone'
$gameK = New-FakeGame 'k-missing-backup'
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameK 'BepInEx\plugins\JinGuKoreanPatch')
Write-Dummy (Join-Path $gameK 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
Write-Record $gameK 'JinGuPatchState' @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'restore|doorstop_config.ini|backup\9.bak', 'created_tree|BepInEx\plugins\JinGuKoreanPatch')
$before = Get-State $gameK
$r = Invoke-Batch $uninstNew $gameK 'k-uninstall'
Check '(k) uninstall refuses a record with a missing backup' ($r.Code -ne 0) ("exit=" + $r.Code)
Compare-State '(k)' $before (Get-State $gameK)
Check '(k) user doorstop file kept as-is' ((Get-Content (Join-Path $gameK 'doorstop_config.ini') -Raw -Encoding UTF8) -match 'Keep')

# ---------------------------------------------------------------- (l) the pre-fix uninstall.cmd really did this
Write-Host ''
Write-Host '=== (l) pre-fix uninstall.cmd with the same empty-path record'
$uninstOld = Join-Path $PSScriptRoot 'fixtures\uninstall-prefix.cmd'
if (-not (Test-Path $uninstOld)) { throw "missing fixture: $uninstOld" }
$gameL = New-FakeGame 'l-old-script-destroys'
Write-Dummy (Join-Path $gameL 'BepInEx\plugins\JinGuKoreanPatch\JinGuKoreanPatch.dll') 'old patch payload'
Write-Dummy (Join-Path $gameL 'doorstop_config.ini') 'old doorstop'
$before = Get-State $gameL
Write-Record $gameL 'HyupPatch' @('HYUP-JINGU-INSTALL|1', 'patch|1.0.2', 'created_tree|')
$r = Invoke-Batch $uninstOld $gameL 'l-uninstall'
$after = Get-State $gameL
Check '(l) old script deleted the game folder contents' (($before.Keys | Where-Object { -not $after.ContainsKey($_) }).Count -gt 0) `
    ("removed: " + (@($before.Keys | Where-Object { -not $after.ContainsKey($_) }) -join ', '))
Check '(l) old script destroyed JinGu.exe' (-not (Test-Path (Join-Path $gameL 'JinGu.exe')))

# ---------------------------------------------------------------- (m) uninstall twice
Write-Host ''
Write-Host '=== (m) uninstall a second time after a clean removal'
$gameM = New-FakeGame 'm-uninstall-twice'
$before = Get-State $gameM
$r1 = Invoke-Batch $instNew $gameM 'm-install'
Check '(m) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$r2 = Invoke-Batch $uninstNew $gameM 'm-uninstall1'
Check '(m) first uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Compare-State '(m)' $before (Get-State $gameM)
$r3 = Invoke-Batch $uninstNew $gameM 'm-uninstall2'
Check '(m) second uninstall exit code 0' ($r3.Code -eq 0) ("exit=" + $r3.Code)
Check '(m) second run reports the missing record' ($r3.Output -match '설치 기록')
Compare-State '(m after the second run)' $before (Get-State $gameM)

# ---------------------------------------------------------------- (n) restore target gone
Write-Host ''
Write-Host '=== (n) the file to restore was deleted after the install'
$gameN = New-FakeGame 'n-target-missing'
Write-Dummy (Join-Path $gameN 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
$before = Get-State $gameN
$r1 = Invoke-Batch $instNew $gameN 'n-install'
Check '(n) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
Remove-Item (Join-Path $gameN 'doorstop_config.ini') -Force
Check '(n) user doorstop file really gone' (-not (Test-Path (Join-Path $gameN 'doorstop_config.ini')))
$r2 = Invoke-Batch $uninstNew $gameN 'n-uninstall'
Check '(n) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Check '(n) doorstop restored from the backup although the target was gone' (Test-Path (Join-Path $gameN 'doorstop_config.ini'))
Check '(n) restored content is the pre-install copy' ((Get-Content (Join-Path $gameN 'doorstop_config.ini') -Raw -Encoding UTF8) -match 'Keep')
Compare-State '(n)' $before (Get-State $gameN)

# ---------------------------------------------------------------- (o) restore fails (locked file)
Write-Host ''
Write-Host '=== (o) the pre-install copy cannot be written back (file locked by the user)'
$gameO = New-FakeGame 'o-restore-locked'
Write-Dummy (Join-Path $gameO 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
$before = Get-State $gameO
$r1 = Invoke-Batch $instNew $gameO 'o-install'
Check '(o) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$lockPath = Join-Path $gameO 'doorstop_config.ini'
$lock = [System.IO.File]::Open($lockPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
try {
    $r2 = Invoke-Batch $uninstNew $gameO 'o-uninstall'
} finally {
    $lock.Dispose()
}
Check '(o) uninstall reports failure' ($r2.Code -ne 0) ("exit=" + $r2.Code)
Check '(o) install record and backup folder kept' (Test-Path (Join-Path $gameO 'JinGuPatchState\jingu-install.txt'))
Check '(o) backup payload kept' (@(Get-ChildItem (Join-Path $gameO 'JinGuPatchState\backup') -Force -File -ErrorAction SilentlyContinue).Count -gt 0)
Check '(o) message names the kept backup folder' ($r2.Output -match 'JinGuPatchState')
Check '(o) message tells the user to rerun after closing the game' ($r2.Output -match '다시 실행')
Check '(o) our plugin folder is still removed' (-not (Test-Path (Join-Path $gameO 'BepInEx\plugins\JinGuKoreanPatch')))
Check '(o) our patcher dll is still removed' (-not (Test-Path (Join-Path $gameO 'BepInEx\patchers\JinGuFontUnstripper.dll')))
Check '(o) later steps are skipped after the failure: the created loader folder stays' (Test-Path (Join-Path $gameO 'BepInEx\core\BepInEx.dll'))
$r3 = Invoke-Batch $uninstNew $gameO 'o-uninstall-retry'
Check '(o) retry after unlocking exits 0' ($r3.Code -eq 0) ("exit=" + $r3.Code)
Check '(o) retry restored the user doorstop file' ((Get-Content (Join-Path $gameO 'doorstop_config.ini') -Raw -Encoding UTF8) -match 'Keep')
Compare-State '(o)' $before (Get-State $gameO)

# ---------------------------------------------------------------- (p) empty / unreadable record
Write-Host ''
Write-Host '=== (p) install record that is empty'
$gameP = New-FakeGame 'p-empty-record'
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameP 'BepInEx\plugins\JinGuKoreanPatch')
Copy-Item (Join-Path $pkgOld 'winhttp.dll') $gameP -Force
Write-Record $gameP 'JinGuPatchState' @()
$before = Get-State $gameP
$r = Invoke-Batch $uninstNew $gameP 'p-uninstall'
Check '(p) uninstall refuses an empty record' ($r.Code -ne 0) ("exit=" + $r.Code)
Check '(p) uninstall says the record is empty' ($r.Output -match '비었거나 읽히지')
Compare-State '(p)' $before (Get-State $gameP)
Check '(p) our plugin folder still untouched' (Test-Path (Join-Path $gameP 'BepInEx\plugins\JinGuKoreanPatch\JinGuKoreanPatch.dll'))

# ---------------------------------------------------------------- (q) bad backup paths
Write-Host ''
Write-Host '=== (q) install record whose backup path leaves the backup folder or changes type'
$badRecords = @(
    @{ Name = 'q-dotdot'; Lines = @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'restore|doorstop_config.ini|backup\..\..\evil.bak') },
    @{ Name = 'q-absolute'; Lines = @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'restore|doorstop_config.ini|C:\evil.bak') },
    @{ Name = 'q-type'; Lines = @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'merged_tree|BepInEx\core|backup\1.bak') }
)
foreach ($br in $badRecords) {
    $g = New-FakeGame $br.Name
    Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $g 'BepInEx\plugins\JinGuKoreanPatch')
    Write-Dummy (Join-Path $g 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
    Write-Dummy (Join-Path $g 'BepInEx\core\BepInEx.dll') 'core payload'
    if ($br.Name -eq 'q-type') { Write-Dummy (Join-Path $g 'JinGuPatchState\backup\1.bak') 'a file, not a folder copy' }
    Write-Record $g 'JinGuPatchState' $br.Lines
    $before = Get-State $g
    $r = Invoke-Batch $uninstNew $g ($br.Name + '-uninstall')
    Check ('(' + $br.Name + ') uninstall refuses the backup path') ($r.Code -ne 0) ("exit=" + $r.Code)
    Check ('(' + $br.Name + ') uninstall names the bad backup path') ($r.Output -match '보관본')
    Compare-State ('(' + $br.Name + ')') $before (Get-State $g)
}

# ---------------------------------------------------------------- (r) doorstop only, mod added later
Write-Host ''
Write-Host '=== (r) folder had only a doorstop config, a mod was added after the install'
$gameR = New-FakeGame 'r-doorstop-only-mod-after'
Write-Dummy (Join-Path $gameR 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
$r1 = Invoke-Batch $instNew $gameR 'r-install'
Check '(r) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
Add-OtherMod $gameR 'Later'
$laterHash = (Get-FileHash (Join-Path $gameR 'BepInEx\plugins\LaterMod\LaterMod.dll') -Algorithm SHA256).Hash
$r2 = Invoke-Batch $uninstNew $gameR 'r-uninstall'
Check '(r) uninstall exit code 0' ($r2.Code -eq 0) ("exit=" + $r2.Code)
Check '(r) shared loader kept for the new mod: winhttp.dll' (Test-Path (Join-Path $gameR 'winhttp.dll'))
Check '(r) shared loader kept for the new mod: BepInEx\core' (Test-Path (Join-Path $gameR 'BepInEx\core\BepInEx.dll'))
Check '(r) backups kept in the state folder' (Test-Path (Join-Path $gameR 'JinGuPatchState'))
Check '(r) uninstall announces the kept loader' ($r2.Output -match '다른 모드')
Check '(r) new mod survives' ((Get-FileHash (Join-Path $gameR 'BepInEx\plugins\LaterMod\LaterMod.dll') -Algorithm SHA256).Hash -eq $laterHash)
Check '(r) our plugin folder removed' (-not (Test-Path (Join-Path $gameR 'BepInEx\plugins\JinGuKoreanPatch')))
Check '(r) our patcher dll removed' (-not (Test-Path (Join-Path $gameR 'BepInEx\patchers\JinGuFontUnstripper.dll')))

# ---------------------------------------------------------------- (s) own paths missing from the record
Write-Host ''
Write-Host '=== (s) record that does not list our two own paths'
$gameS = New-FakeGame 's-own-paths-unrecorded'
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameS 'BepInEx\plugins\JinGuKoreanPatch')
Write-Dummy (Join-Path $gameS 'BepInEx\patchers\JinGuFontUnstripper.dll') 'old patcher payload'
Write-Dummy (Join-Path $gameS 'winhttp.dll') 'loader payload'
Write-Record $gameS 'JinGuPatchState' @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2', 'created|winhttp.dll')
$reference = Get-State (New-FakeGame 's-reference')
$r = Invoke-Batch $uninstNew $gameS 's-uninstall'
Check '(s) uninstall exit code 0' ($r.Code -eq 0) ("exit=" + $r.Code)
Check '(s) our plugin folder removed although unrecorded' (-not (Test-Path (Join-Path $gameS 'BepInEx\plugins\JinGuKoreanPatch')))
Check '(s) our patcher dll removed although unrecorded' (-not (Test-Path (Join-Path $gameS 'BepInEx\patchers\JinGuFontUnstripper.dll')))
Compare-State '(s)' $reference (Get-State $gameS)

# ---------------------------------------------------------------- (t) record stopped after the header
Write-Host ''
Write-Host '=== (t) install record that stopped after the header and version line'
$gameT = New-FakeGame 't-header-only'
Copy-Tree (Join-Path $pkgOld 'BepInEx\plugins\JinGuKoreanPatch') (Join-Path $gameT 'BepInEx\plugins\JinGuKoreanPatch')
Write-Dummy (Join-Path $gameT 'BepInEx\patchers\JinGuFontUnstripper.dll') 'old patcher payload'
Write-Dummy (Join-Path $gameT 'winhttp.dll') 'loader payload'
Write-Dummy (Join-Path $gameT 'BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg') '[Font]'
Write-Dummy (Join-Path $gameT 'JinGuPatchState\backup\1.bak') 'the copy the installer kept for the user'
Write-Record $gameT 'JinGuPatchState' @('JINGU-PATCH-INSTALL|1', 'patch|1.0.2')
$before = Get-State $gameT
$r = Invoke-Batch $uninstNew $gameT 't-uninstall'
Check '(t) uninstall refuses a record without a work line' ($r.Code -ne 0) ("exit=" + $r.Code)
Check '(t) uninstall says nothing was deleted' ($r.Output -match '아무 파일도 지우지 않았습니다')
Compare-State '(t)' $before (Get-State $gameT)
Check '(t) the backup copy is still there' (Test-Path (Join-Path $gameT 'JinGuPatchState\backup\1.bak'))
Check '(t) our plugin dll is still there' (Test-Path (Join-Path $gameT 'BepInEx\plugins\JinGuKoreanPatch\JinGuKoreanPatch.dll'))
Check '(t) our patcher dll is still there' (Test-Path (Join-Path $gameT 'BepInEx\patchers\JinGuFontUnstripper.dll'))

# ---------------------------------------------------------------- (u) folder restore blocked by a lock
Write-Host ''
Write-Host '=== (u) the pre-install folder cannot be restored while a file the backup does not hold is locked'
$gameU = New-FakeGame 'u-merged-locked'
Write-Dummy (Join-Path $gameU 'winhttp.dll') 'user doorstop proxy'
Write-Dummy (Join-Path $gameU 'doorstop_config.ini') "[UnityDoorstop]`r`ntargetAssembly=Keep\Keep.dll"
Write-Dummy (Join-Path $gameU '.doorstop_version') '3.4.0-user'
Write-Dummy (Join-Path $gameU 'BepInEx\core\BepInEx.dll') 'user bepinex core'
Write-Dummy (Join-Path $gameU 'BepInEx\core\Mono.Cecil.dll') 'user cecil'
$before = Get-State $gameU
$r1 = Invoke-Batch $instNew $gameU 'u-install'
Check '(u) install exit code 0' ($r1.Code -eq 0) ("exit=" + $r1.Code)
$mani = Get-Content (Join-Path $gameU 'JinGuPatchState\jingu-install.txt') -Raw -Encoding UTF8
Check '(u) the user BepInEx core folder is recorded as merged_tree' ($mani -match 'merged_tree\|BepInEx\\core')
Write-Dummy (Join-Path $gameU 'BepInEx\core\LaterMod.dll') 'a file the backup does not have'
$backupTree = (Get-ChildItem (Join-Path $gameU 'JinGuPatchState\backup\trees') -Directory -Force | Select-Object -First 1).FullName
Check '(u) the folder copy does not hold LaterMod.dll' (-not (Test-Path (Join-Path $backupTree 'LaterMod.dll')))
$lock = [System.IO.File]::Open((Join-Path $gameU 'BepInEx\core\LaterMod.dll'), [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
try {
    $r2 = Invoke-Batch $uninstNew $gameU 'u-uninstall'
} finally {
    $lock.Dispose()
}
Check '(u) uninstall reports failure' ($r2.Code -ne 0) ("exit=" + $r2.Code)
Check '(u) uninstall names the folder it could not put back' ($r2.Output -match 'BepInEx\\core')
Check '(u) install record and backup folder kept' (Test-Path (Join-Path $gameU 'JinGuPatchState\jingu-install.txt'))
Check '(u) the copy of the folder is kept' (@(Get-ChildItem $backupTree -Force -File -ErrorAction SilentlyContinue).Count -ge 2)
Check '(u) message tells the user to rerun after closing the game' ($r2.Output -match '다시 실행')
$r3 = Invoke-Batch $uninstNew $gameU 'u-uninstall-retry'
Check '(u) retry after unlocking exits 0' ($r3.Code -eq 0) ("exit=" + $r3.Code)
Compare-State '(u)' $before (Get-State $gameU)
Check '(u) the user BepInEx core is back to the pre-install copy' ((Get-Content (Join-Path $gameU 'BepInEx\core\BepInEx.dll') -Raw -Encoding UTF8) -eq 'user bepinex core')

# ---------------------------------------------------------------- (v) install record cannot be written
# These four cases reach the inline record writes in :put_file and :put_tree. The :record_once
# failure path for our own patcher file and plugin folder is covered by (w) below.
Write-Host ''
Write-Host '=== (v) install record that is read-only'
$vRecord = @('JINGU-PATCH-INSTALL|1', 'patch|1.0.3')
$vLoaderRecord = $vRecord + @('created|winhttp.dll', 'created|doorstop_config.ini', 'created|.doorstop_version')
# Each case reaches a different record write site: created file, restore file, merged_tree, created_tree.
$vCases = @(
    @{ Name = 'v1-created-file'; Lines = $vRecord; Setup = $null; Untouched = 'winhttp.dll'; UntouchedText = $null },
    @{ Name = 'v2-restore-file'; Lines = $vRecord; Setup = 'winhttp.dll'; Untouched = 'winhttp.dll'; UntouchedText = 'user doorstop proxy' },
    @{ Name = 'v3-merged-tree'; Lines = $vLoaderRecord; Setup = 'BepInEx\core\BepInEx.dll'; Untouched = 'BepInEx\core\BepInEx.dll'; UntouchedText = 'user bepinex core' },
    @{ Name = 'v4-created-tree'; Lines = $vLoaderRecord; Setup = $null; Untouched = 'BepInEx\core\BepInEx.dll'; UntouchedText = $null }
)
foreach ($vc in $vCases) {
    $gameV = New-FakeGame $vc.Name
    if ($vc.Setup) { Write-Dummy (Join-Path $gameV $vc.Setup) $vc.UntouchedText }
    Write-Record $gameV 'JinGuPatchState' $vc.Lines
    $maniV = Join-Path $gameV 'JinGuPatchState\jingu-install.txt'
    (Get-Item $maniV).IsReadOnly = $true
    $r = Invoke-Batch $instNew $gameV ($vc.Name + '-install')
    (Get-Item $maniV).IsReadOnly = $false
    Check ('(' + $vc.Name + ') install fails when the record cannot be written') ($r.Code -ne 0) ("exit=" + $r.Code)
    Check ('(' + $vc.Name + ') install reports the record write failure') ($r.Output -match '설치 기록을 쓰지 못했습니다')
    if ($vc.UntouchedText) {
        Check ('(' + $vc.Name + ') install stopped before replacing ' + $vc.Untouched) ((Get-Content (Join-Path $gameV $vc.Untouched) -Raw -Encoding UTF8) -eq $vc.UntouchedText)
    } else {
        Check ('(' + $vc.Name + ') install stopped before copying ' + $vc.Untouched) (-not (Test-Path (Join-Path $gameV $vc.Untouched)))
    }
}

# ---------------------------------------------------------------- (w) :record_once fails for our own paths
Write-Host ''
Write-Host '=== (w) record is read-only when :record_once writes our patcher file and plugin folder'
$wLoaderRecord = @(
    'JINGU-PATCH-INSTALL|1', 'patch|1.0.3',
    'created|winhttp.dll', 'created|doorstop_config.ini', 'created|.doorstop_version',
    'created_tree|BepInEx\core', 'created_tree|unstripped_corlib'
)
$wCases = @(
    @{ Name = 'w1-patcher-record-once'; Lines = $wLoaderRecord; Target = 'BepInEx\patchers\JinGuFontUnstripper.dll'; RecordLine = 'created\|BepInEx\\patchers\\JinGuFontUnstripper\.dll' },
    @{ Name = 'w2-plugin-record-once'; Lines = $wLoaderRecord + @('created|BepInEx\patchers\JinGuFontUnstripper.dll'); Target = 'BepInEx\plugins\JinGuKoreanPatch'; RecordLine = 'created_tree\|BepInEx\\plugins\\JinGuKoreanPatch' }
)
foreach ($wc in $wCases) {
    $gameW = New-FakeGame $wc.Name
    $before = Get-State $gameW
    Write-Record $gameW 'JinGuPatchState' $wc.Lines
    $maniW = Join-Path $gameW 'JinGuPatchState\jingu-install.txt'
    $recordBefore = [System.IO.File]::ReadAllBytes($maniW)
    (Get-Item $maniW).IsReadOnly = $true
    $r = Invoke-Batch $instNew $gameW ($wc.Name + '-install')
    (Get-Item $maniW).IsReadOnly = $false
    $recordAfter = [System.IO.File]::ReadAllBytes($maniW)
    Check ('(' + $wc.Name + ') install fails when :record_once cannot write the record') ($r.Code -ne 0) ("exit=" + $r.Code)
    Check ('(' + $wc.Name + ') install reports the record write failure') ($r.Output -match '설치 기록을 쓰지 못했습니다') ("output: " + $r.Output)
    $stopLine = '[오류] 설치 기록을 쓰지 못했습니다: ' + $wc.Target
    Check ('(' + $wc.Name + ') install stop message names ' + $wc.Target) ($r.Output -match ('(?m)^' + [regex]::Escape($stopLine) + '\r?$')) ("output: " + $r.Output)
    Check ('(' + $wc.Name + ') install record is byte-for-byte unchanged after the failure') ([System.Linq.Enumerable]::SequenceEqual([byte[]]$recordBefore, [byte[]]$recordAfter)) ("before=" + $recordBefore.Length + " after=" + $recordAfter.Length)
    Check ('(' + $wc.Name + ') install stopped before copying ' + $wc.Target) (-not (Test-Path (Join-Path $gameW $wc.Target)))
    Check ('(' + $wc.Name + ') record still lacks the failed line') (-not ((Get-Content $maniW -Raw -Encoding UTF8) -match $wc.RecordLine))
    $r2 = Invoke-Batch $instNew $gameW ($wc.Name + '-install-unlocked')
    Check ('(' + $wc.Name + ') install succeeds after the record is writable again') ($r2.Code -eq 0) ("exit=" + $r2.Code)
    Check ('(' + $wc.Name + ') successful install has no error lines') (-not ($r2.Output -match '\[오류\]')) ("output: " + $r2.Output)
    Check ('(' + $wc.Name + ') successful install records ' + $wc.Target) ((Get-Content $maniW -Raw -Encoding UTF8) -match $wc.RecordLine)
    $r3 = Invoke-Batch $uninstNew $gameW ($wc.Name + '-uninstall')
    Check ('(' + $wc.Name + ') uninstall after the retry exits 0') ($r3.Code -eq 0) ("exit=" + $r3.Code)
    Compare-State ('(' + $wc.Name + ' retry)') $before (Get-State $gameW)
}

Write-Host ''
if ($script:fails -eq 0) {
    Write-Host 'T5 RESULT: PASS'
    exit 0
}
Write-Host "T5 RESULT: FAIL ($script:fails)"
exit 1
