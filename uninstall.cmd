@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion
set "GAME_DIR="
set "DEFAULT_DIR=C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu"
if defined JINGU_GAME_DIR (
    set "GAME_DIR=%JINGU_GAME_DIR%"
) else (
    if exist "%DEFAULT_DIR%\JinGu.exe" (
        set "GAME_DIR=%DEFAULT_DIR%"
    ) else (
        set /p "GAME_DIR=JinGu.exe가 있는 폴더 경로를 입력하세요: "
    )
)
if not defined GAME_DIR goto :fail
set GAME_DIR=!GAME_DIR:"=!
if not defined GAME_DIR goto :fail
if "!GAME_DIR:~-1!"=="\" set "GAME_DIR=!GAME_DIR:~0,-1!"
if not exist "%GAME_DIR%\." goto :fail
if not exist "%GAME_DIR%\JinGu.exe" (
    if exist "%GAME_DIR%\JinGu\JinGu.exe" (
        set "GAME_DIR=%GAME_DIR%\JinGu"
    )
)
if not exist "%GAME_DIR%\JinGu.exe" goto :fail
set "STATE=%GAME_DIR%\JinGuPatchState"
set "MANIFEST=%STATE%\jingu-install.txt"
set "OUR_PLUGINS=BepInEx\plugins\JinGuKoreanPatch"
set "OUR_PATCHER=BepInEx\patchers\JinGuFontUnstripper.dll"
set "CFG=BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg"
set "RC=0"
set "LEGACY=0"
set "KEEP_LOADER=0"
set "PRECHECK_FAIL=0"
set "PRE_LOADER=0"
set "PRE_WINHTTP=0"
set "PRE_CORE=0"
set "LINES=0"
set "HAS_HEADER=0"
set "WORK_LINES=0"
if not exist "%MANIFEST%" goto :legacy
echo [제거] 설치 기록을 먼저 검사합니다. 기록에 문제가 있으면 파일을 하나도 지우지 않습니다.
for /f "usebackq tokens=1,2,3 delims=|" %%A in ("%MANIFEST%") do call :precheck "%%A" "%%B" "%%C"
if "%PRECHECK_FAIL%"=="1" goto :abort
if "%LINES%"=="0" goto :abort_unreadable
if not "%HAS_HEADER%"=="1" goto :abort_no_header
if "%WORK_LINES%"=="0" goto :abort_no_tasks
:precheck_ok
if "%PRE_WINHTTP%"=="1" if "%PRE_CORE%"=="1" set "PRE_LOADER=1"
echo [제거] 한패 소유 파일과 폴더를 지웁니다.^(설치 기록에 있든 없든 지웁니다.^)
call :rm_our_tree
call :rm_our_file
call :check_loader
if "%KEEP_LOADER%"=="1" (
    echo [안내] BepInEx\plugins 또는 BepInEx\patchers에 다른 모드가 남아 있어 공용 로더^(BepInEx\core, winhttp.dll, doorstop_config.ini, .doorstop_version, unstripped_corlib^)는 지우지 않고 그대로 둡니다.
    echo [안내] 남은 모드는 계속 동작하며, 설치 전 보관본은 "%STATE%"에 그대로 두었습니다.
) else (
    echo [제거] 설치 기록대로 설치 전 상태를 되돌립니다.
    for /f "usebackq tokens=1,2,3 delims=|" %%A in ("%MANIFEST%") do call :restore_loader "%%A" "%%B" "%%C"
)
goto :finish

:precheck
set /a LINES+=1
set "REC=%~1"
set "P=%~2"
set "B=%~3"
if "%REC%"=="" goto :pre_bad_unknown
if /i "%REC%"=="JINGU-PATCH-INSTALL" (
    if "!LINES!"=="1" set "HAS_HEADER=1"
    exit /b 0
)
if /i "%REC%"=="patch" exit /b 0
if /i "%REC%"=="created" goto :pre_path
if /i "%REC%"=="created_tree" goto :pre_path
if /i "%REC%"=="restore" goto :pre_backup
if /i "%REC%"=="merged_tree" goto :pre_backup
goto :pre_bad_unknown
:pre_path
set /a WORK_LINES=WORK_LINES+1
if "%P%"=="" goto :pre_bad_empty
call :is_known_path "%P%"
if errorlevel 1 goto :pre_bad_unknown_path
exit /b 0
:pre_backup
set /a WORK_LINES=WORK_LINES+1
if "%P%"=="" goto :pre_bad_empty
call :is_known_path "%P%"
if errorlevel 1 goto :pre_bad_unknown_path
if /i "%P%"=="winhttp.dll" set "PRE_WINHTTP=1"
if /i "%P%"=="BepInEx\core" set "PRE_CORE=1"
if "%B%"=="" goto :pre_bad_backup
call :check_backup "%REC%" "%B%"
exit /b 0
:pre_bad_empty
set "PRECHECK_FAIL=1"
echo [오류] 설치 기록에 경로가 빈 줄이 있습니다: %REC%
exit /b 0
:pre_bad_unknown_path
set "PRECHECK_FAIL=1"
echo [오류] 설치기가 만들지 않는 경로가 기록에 있습니다: %P%
exit /b 0
:pre_bad_backup
set "PRECHECK_FAIL=1"
echo [오류] 설치 전 보관본이 없습니다: %P% %B%
exit /b 0
:pre_bad_unknown
set "PRECHECK_FAIL=1"
echo [오류] 알아보지 못하는 설치 기록이 있습니다: %REC%
exit /b 0

:check_backup
set "BREC=%~1"
set "BB=%~2"
if /i not "%BB:~0,7%"=="backup\" goto :cb_bad
echo %BB%| findstr /l /c:".." /c:"/" /c:":" >nul 2>nul
if not errorlevel 1 goto :cb_bad
if not exist "%STATE%\%BB%" goto :cb_missing
if /i "%BREC%"=="restore" goto :cb_want_file
if not exist "%STATE%\%BB%\" goto :cb_bad
exit /b 0
:cb_want_file
if not exist "%STATE%\%BB%\" exit /b 0
goto :cb_bad
:cb_missing
set "PRECHECK_FAIL=1"
echo [오류] 설치 전 보관본이 없습니다: %BREC% %BB%
exit /b 0
:cb_bad
set "PRECHECK_FAIL=1"
echo [오류] 설치 전 보관본 경로가 올바르지 않습니다^(보관 폴더 밖이거나 파일·폴더 종류가 기록과 다름^): %BREC% %BB%
exit /b 0

:is_known_path
if /i "%~1"=="winhttp.dll" exit /b 0
if /i "%~1"=="doorstop_config.ini" exit /b 0
if /i "%~1"==".doorstop_version" exit /b 0
if /i "%~1"=="BepInEx\core" exit /b 0
if /i "%~1"=="unstripped_corlib" exit /b 0
if /i "%~1"=="BepInEx\patchers\JinGuFontUnstripper.dll" exit /b 0
if /i "%~1"=="BepInEx\plugins\JinGuKoreanPatch" exit /b 0
exit /b 1

:rm_our_tree
if not exist "%GAME_DIR%\%OUR_PLUGINS%\" exit /b 0
rmdir /s /q "%GAME_DIR%\%OUR_PLUGINS%"
if exist "%GAME_DIR%\%OUR_PLUGINS%\" (
    echo [오류] 플러그인 폴더를 지우지 못했습니다: %OUR_PLUGINS%
    set "RC=1"
) else (
    echo [제거] 한패 플러그인 폴더를 지웠습니다: %OUR_PLUGINS%
)
exit /b 0
:rm_our_file
if not exist "%GAME_DIR%\%OUR_PATCHER%" exit /b 0
del /q "%GAME_DIR%\%OUR_PATCHER%" >nul 2>nul
if exist "%GAME_DIR%\%OUR_PATCHER%" (
    echo [오류] 폰트 패처 파일을 지우지 못했습니다: %OUR_PATCHER%
    set "RC=1"
) else (
    echo [제거] 폰트 패처 파일을 지웠습니다: %OUR_PATCHER%
)
exit /b 0

:check_loader
set "KEEP_LOADER=0"
if "%PRE_LOADER%"=="1" exit /b 0
if exist "%GAME_DIR%\BepInEx\plugins" (
    for /r "%GAME_DIR%\BepInEx\plugins" %%F in (*) do set "KEEP_LOADER=1"
)
if exist "%GAME_DIR%\BepInEx\patchers" (
    for /r "%GAME_DIR%\BepInEx\patchers" %%F in (*) do set "KEEP_LOADER=1"
)
exit /b 0

:restore_loader
if "%KEEP_LOADER%"=="1" exit /b 0
if "%RC%"=="1" exit /b 0
set "REC=%~1"
set "P=%~2"
set "B=%~3"
if /i "%P%"=="%OUR_PLUGINS%" exit /b 0
if /i "%P%"=="%OUR_PATCHER%" exit /b 0
if /i "%REC%"=="restore" goto :rl_restore
if /i "%REC%"=="created" goto :rl_created
if /i "%REC%"=="created_tree" goto :rl_created_tree
if /i "%REC%"=="merged_tree" goto :rl_merged
exit /b 0
:rl_restore
if not exist "%STATE%\%B%" (
    echo [오류] 설치 전 보관본이 사라졌습니다: %P% %B%
    set "RC=1"
    exit /b 0
)
call :make_dir "%P%"
copy /Y "%STATE%\%B%" "%GAME_DIR%\%P%" >nul
if errorlevel 1 (
    echo [오류] 설치 전 파일로 되돌리지 못했습니다: %P%
    set "RC=1"
) else (
    echo [제거] 설치 전 파일로 되돌렸습니다: %P%
)
exit /b 0
:rl_created
if not exist "%GAME_DIR%\%P%" exit /b 0
del /q "%GAME_DIR%\%P%" >nul 2>nul
if exist "%GAME_DIR%\%P%" (
    echo [오류] 삭제 실패: %P%
    set "RC=1"
) else (
    echo [제거] 설치기가 만들었던 파일을 지웠습니다: %P%
)
exit /b 0
:rl_created_tree
if not exist "%GAME_DIR%\%P%\" exit /b 0
rmdir /s /q "%GAME_DIR%\%P%"
if exist "%GAME_DIR%\%P%\" (
    echo [오류] 삭제 실패: %P%
    set "RC=1"
) else (
    echo [제거] 설치기가 만들었던 폴더를 지웠습니다: %P%
)
exit /b 0
:rl_merged
if not exist "%STATE%\%B%\" (
    echo [오류] 설치 전 보관 폴더가 사라졌습니다: %P% %B%
    set "RC=1"
    exit /b 0
)
if exist "%GAME_DIR%\%P%\" rmdir /s /q "%GAME_DIR%\%P%"
if exist "%GAME_DIR%\%P%\" (
    echo [오류] 설치 전 폴더를 지우지 못했습니다^(게임이나 다른 프로그램이 폴더 안 파일을 잡고 있습니다^): %P%
    echo [안내] 옛 로더와 새 로더가 섞이지 않도록 되돌리기를 여기서 멈췄습니다. 보관본은 그대로 두었습니다.
    set "RC=1"
    exit /b 0
)
xcopy /E /I /Y /H /K "%STATE%\%B%" "%GAME_DIR%\%P%" >nul
if errorlevel 1 (
    echo [오류] 설치 전 폴더로 되돌리지 못했습니다: %P%
    set "RC=1"
) else (
    echo [제거] 설치 전 폴더로 되돌렸습니다: %P%
)
exit /b 0

:legacy
set "LEGACY=1"
echo [안내] 이 게임 폴더에 설치 기록^(JinGuPatchState\jingu-install.txt^)이 없습니다.
echo [안내] 옛 판^(v1.0.2 이하^)으로 설치했거나 기록이 지워진 경우입니다. 한패 파일만 지우고 공용 로더는 남깁니다.
echo [안내] 남기는 항목: BepInEx\core, winhttp.dll, doorstop_config.ini, .doorstop_version, unstripped_corlib
call :rm_our_tree
call :rm_our_file
goto :finish

:finish
if exist "%GAME_DIR%\%CFG%" (
    del /q "%GAME_DIR%\%CFG%" >nul 2>nul
    if exist "%GAME_DIR%\%CFG%" echo [안내] 패치 설정 파일을 지우지 못했습니다: %CFG%
)
call :rmdir_if_empty "BepInEx\plugins"
call :rmdir_if_empty "BepInEx\patchers"
if "%RC%"=="1" goto :keep_state
if "%KEEP_LOADER%"=="1" goto :keep_state
call :rmdir_if_empty "BepInEx\core"
call :rmdir_if_empty "BepInEx\config"
call :rmdir_if_empty "unstripped_corlib"
call :rmdir_if_empty "BepInEx"
:keep_state
if "%RC%"=="1" goto :state_kept_failed
if "%KEEP_LOADER%"=="1" goto :done
call :rmdir_if_empty "JinGuPatchState"
if exist "%STATE%" rmdir /s /q "%STATE%"
goto :done
:state_kept_failed
echo [안내] 설치 전 상태 되돌리기를 끝내지 못했습니다. 이미 되돌린 항목은 그대로 두고, 남은 항목·공용 로더·백업 폴더는 지우지 않았습니다: %STATE%
echo [안내] 게임과 Steam을 모두 종료한 뒤 이 파일을 다시 실행하면 남은 복원을 이어서 합니다.
echo [안내] 직접 되돌리려면 %STATE%\backup 안의 보관본을 기록^(jingu-install.txt^)의 경로에 복사하세요.
:done
if "%RC%"=="1" goto :fail
echo [완료] 패치 제거가 완료되었습니다. 세이브 파일과 원본 게임 파일은 그대로 보존됩니다.
pause
exit /b 0

:abort_no_header
echo [오류] 설치 기록의 첫 줄^(JINGU-PATCH-INSTALL^)이 없습니다. 기록이 잘렸거나 다른 파일입니다.
echo [안내] 설치 기록 검사에 실패해 아무 파일도 지우지 않았습니다. 게임 폴더는 그대로입니다.
pause
exit /b 1

:abort_no_tasks
echo [오류] 설치 기록에 되돌릴 작업 줄^(created, created_tree, restore, merged_tree^)이 하나도 없습니다. 기록이 헤더와 버전 줄까지만 남고 잘렸습니다.
echo [안내] 설치 기록 검사에 실패해 아무 파일도 지우지 않았습니다. 게임 폴더는 그대로입니다. 보관본도 그대로 두었습니다: %STATE%\backup
pause
exit /b 1

:abort_unreadable
echo [오류] 설치 기록이 비었거나 읽히지 않아 아무 파일도 지우지 않았습니다: %MANIFEST%
echo [안내] 게임 파일은 그대로입니다. 기록을 복구한 뒤 다시 실행하세요.
pause
exit /b 1

:abort
echo [오류] 설치 기록 검사에 실패해 아무 파일도 지우지 않았습니다. 게임 폴더는 그대로입니다.
pause
exit /b 1

:make_dir
set "REL=%~1"
set "PDIR="
for %%D in ("%GAME_DIR%\%~1") do set "PDIR=%%~dpD"
if not defined PDIR exit /b 0
if not exist "!PDIR!" (
    mkdir "!PDIR!" >nul 2>nul
    if errorlevel 1 (
        echo [오류] 폴더 생성 실패: !PDIR!
        set "RC=1"
    )
)
exit /b 0

:rmdir_if_empty
if not exist "%GAME_DIR%\%~1\" exit /b 0
rmdir "%GAME_DIR%\%~1" >nul 2>nul
exit /b 0

:fail
echo [오류] 제거 실패: 게임 경로와 파일, 쓰기 권한, 게임 실행 여부를 확인하세요.
pause
exit /b 1
