@echo off
chcp 65001 >nul
setlocal EnableExtensions DisableDelayedExpansion
set "GAME_DIR="
set "DEFAULT_DIR=C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu"
if exist "%DEFAULT_DIR%\JinGu.exe" (
    set "GAME_DIR=%DEFAULT_DIR%"
) else (
    echo [안내] 기본 Steam 경로에서 금고군협전^(JinGu.exe^)을 찾지 못했습니다.
    set /p "GAME_DIR=JinGu.exe가 있는 폴더 경로를 입력하세요 ^(예: D:\SteamLibrary\steamapps\common\JinGu\JinGu^): "
)
if not defined GAME_DIR goto :fail
set "GAME_DIR=%GAME_DIR:"=%"
if not defined GAME_DIR goto :fail
if not exist "%GAME_DIR%\." goto :fail
if not exist "%GAME_DIR%\JinGu.exe" (
    if exist "%GAME_DIR%\JinGu\JinGu.exe" (
        set "GAME_DIR=%GAME_DIR%\JinGu"
    )
)
if not exist "%GAME_DIR%\JinGu.exe" (
    echo [오류] "%GAME_DIR%\JinGu.exe" 파일을 찾을 수 없습니다.
    pause
    exit /b 1
)
echo [설치] BepInEx 5.4.23.6 런타임 + Windows Mono BCL + 금고군협전 한국어 패치 복사 중...
copy /Y "%~dp0winhttp.dll" "%GAME_DIR%\" >nul
if errorlevel 1 goto :fail
copy /Y "%~dp0doorstop_config.ini" "%GAME_DIR%\" >nul
if errorlevel 1 goto :fail
copy /Y "%~dp0.doorstop_version" "%GAME_DIR%\" >nul
if errorlevel 1 goto :fail
xcopy /E /I /Y "%~dp0BepInEx\core" "%GAME_DIR%\BepInEx\core" >nul
if errorlevel 1 goto :fail
xcopy /E /I /Y "%~dp0unstripped_corlib" "%GAME_DIR%\unstripped_corlib" >nul
if errorlevel 1 goto :fail
if not exist "%GAME_DIR%\BepInEx\patchers" (
    mkdir "%GAME_DIR%\BepInEx\patchers"
    if errorlevel 1 goto :fail
)
copy /Y "%~dp0BepInEx\patchers\JinGuFontUnstripper.dll" "%GAME_DIR%\BepInEx\patchers\" >nul
if errorlevel 1 goto :fail
xcopy /E /I /Y "%~dp0BepInEx\plugins\JinGuKoreanPatch" "%GAME_DIR%\BepInEx\plugins\JinGuKoreanPatch" >nul
if errorlevel 1 goto :fail
echo [완료] 금고군협전 한국어 패치 v1.0.2 설치가 완료되었습니다.
echo [참고] 원본 게임 파일^(data.unity3d, Assembly-CSharp.dll^)은 일절 수정되지 않았습니다.
echo [안내] Steam에서 게임을 실행해 주세요.
pause
exit /b 0

:fail
echo [오류] 설치 실패: 게임 경로와 파일, 쓰기 권한, 게임 실행 여부를 확인하세요.
pause
exit /b 1
