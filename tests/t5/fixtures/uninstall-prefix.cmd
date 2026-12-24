@rem Fixture: uninstall.cmd exactly as committed in 23e26fb (pre-review).
@rem Kept only so tests/t5/run_t5.ps1 can prove the empty-path wipe it allowed.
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
set "STATE=%GAME_DIR%\HyupPatch"
set "MANIFEST=%STATE%\jingu-install.txt"
set "RC=0"
set "LEGACY=0"
if not exist "%MANIFEST%" goto :legacy
echo [제거] 설치 기록으로 설치 전 상태를 되돌립니다.
for /f "usebackq tokens=1,2,3 delims=|" %%A in ("%MANIFEST%") do call :handle "%%A" "%%B" "%%C"
goto :cleanup

:handle
if /i "%~1"=="restore" goto :handle_restore
if /i "%~1"=="created" goto :handle_created
if /i "%~1"=="created_tree" goto :handle_created_tree
if /i "%~1"=="merged_tree" goto :handle_merged_tree
exit /b 0

:handle_restore
set "REL=%~2"
set "BAK=%STATE%\%~3"
if not exist "!BAK!" (
    echo [안내] 보관 파일이 없어 복원하지 못했습니다: !REL!
    exit /b 0
)
call :make_dir "!REL!"
copy /Y "!BAK!" "%GAME_DIR%\!REL!" >nul
if errorlevel 1 (
    echo [오류] 복원 실패: !REL!
    set "RC=1"
) else (
    echo [제거] 설치 전 파일로 되돌렸습니다: !REL!
)
exit /b 0

:handle_created
set "REL=%~2"
if not exist "%GAME_DIR%\!REL!" exit /b 0
del /q "%GAME_DIR%\!REL!" >nul 2>nul
if exist "%GAME_DIR%\!REL!" (
    echo [오류] 삭제 실패: !REL!
    set "RC=1"
) else (
    echo [제거] 설치기가 만들었던 파일을 지웠습니다: !REL!
)
exit /b 0

:handle_created_tree
set "REL=%~2"
if not exist "%GAME_DIR%\!REL!\" exit /b 0
rmdir /s /q "%GAME_DIR%\!REL!"
if exist "%GAME_DIR%\!REL!\" (
    echo [오류] 삭제 실패: !REL!
    set "RC=1"
) else (
    echo [제거] 설치기가 만들었던 폴더를 지웠습니다: !REL!
)
exit /b 0

:handle_merged_tree
set "REL=%~2"
set "BAK=%STATE%\%~3"
if exist "%GAME_DIR%\!REL!\" rmdir /s /q "%GAME_DIR%\!REL!"
if not exist "!BAK!" (
    echo [안내] 보관 폴더가 없어 되돌리지 못했습니다: !REL!
    exit /b 0
)
xcopy /E /I /Y /H /K "!BAK!" "%GAME_DIR%\!REL!" >nul
if errorlevel 1 (
    echo [오류] 복원 실패: !REL!
    set "RC=1"
) else (
    echo [제거] 설치 전 폴더로 되돌렸습니다: !REL!
)
exit /b 0

:legacy
set "LEGACY=1"
echo [안내] 이 게임 폴더에 설치 기록^(HyupPatch\jingu-install.txt^)이 없습니다.
echo [안내] 옛 판^(v1.0.2 이하^)으로 설치했거나 기록이 지워진 경우입니다. 한패가 만든 파일만 지우고 공용 로더는 남깁니다.
echo [안내] 남기는 항목: BepInEx\core, winhttp.dll, doorstop_config.ini, .doorstop_version, unstripped_corlib
echo [안내] 다른 BepInEx 모드가 있으면 그대로 두세요. 금고군협전 한패만 썼다면 위 항목을 직접 지우면 됩니다.

:cleanup
if "%LEGACY%"=="0" goto :cleanup_own
if exist "%GAME_DIR%\BepInEx\plugins\JinGuKoreanPatch" (
    rmdir /s /q "%GAME_DIR%\BepInEx\plugins\JinGuKoreanPatch"
    if exist "%GAME_DIR%\BepInEx\plugins\JinGuKoreanPatch" (
        echo [오류] 플러그인 폴더를 지우지 못했습니다: BepInEx\plugins\JinGuKoreanPatch
        set "RC=1"
    ) else (
        echo [제거] JinGuKoreanPatch 플러그인 폴더를 지웠습니다.
    )
)
if exist "%GAME_DIR%\BepInEx\patchers\JinGuFontUnstripper.dll" (
    del /q "%GAME_DIR%\BepInEx\patchers\JinGuFontUnstripper.dll" >nul 2>nul
    if exist "%GAME_DIR%\BepInEx\patchers\JinGuFontUnstripper.dll" (
        echo [오류] 프리로더 파일을 지우지 못했습니다: BepInEx\patchers\JinGuFontUnstripper.dll
        set "RC=1"
    ) else (
        echo [제거] JinGuFontUnstripper.dll 프리로더를 지웠습니다.
    )
)

:cleanup_own
set "CFG=BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg"
if exist "%GAME_DIR%\!CFG!" (
    >nul findstr /l /c:"^|!CFG!^|" "%MANIFEST%" 2>nul
    if errorlevel 1 (
        del /q "%GAME_DIR%\!CFG!" >nul 2>nul
        if exist "%GAME_DIR%\!CFG!" echo [안내] 설정 파일을 지우지 못했습니다: !CFG!
    )
)
call :rmdir_if_empty "BepInEx\plugins\JinGuKoreanPatch"
call :rmdir_if_empty "BepInEx\plugins"
call :rmdir_if_empty "BepInEx\patchers"
call :rmdir_if_empty "BepInEx\core"
call :rmdir_if_empty "BepInEx\config"
call :rmdir_if_empty "unstripped_corlib"
call :rmdir_if_empty "BepInEx"
if "%RC%"=="1" goto :fail
if "%LEGACY%"=="0" (
    if exist "%STATE%" rmdir /s /q "%STATE%"
)
echo [완료] 패치 제거가 완료되었습니다. 세이브 파일과 원본 게임 파일은 그대로 보존됩니다.
pause
exit /b 0

:make_dir
set "REL=%~1"
set "PDIR="
for %%D in ("%GAME_DIR%\!REL!") do set "PDIR=%%~dpD"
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
