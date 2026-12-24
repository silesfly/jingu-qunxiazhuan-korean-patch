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
        echo [안내] 기본 Steam 경로에서 금고군협전^(JinGu.exe^)을 찾지 못했습니다.
        set /p "GAME_DIR=JinGu.exe가 있는 폴더 경로를 입력하세요 ^(예: D:\SteamLibrary\steamapps\common\JinGu\JinGu^): "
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
if not exist "%GAME_DIR%\JinGu.exe" (
    echo [오류] "%GAME_DIR%\JinGu.exe" 파일을 찾을 수 없습니다.
    pause
    exit /b 1
)
set "PKG=%~dp0"
if "!PKG:~-1!"=="\" set "PKG=!PKG:~0,-1!"
set "STATE=%GAME_DIR%\JinGuPatchState"
set "MANIFEST=%STATE%\jingu-install.txt"
set "BACKUP=%STATE%\backup"
set "N=0"
if not exist "%STATE%" (
    mkdir "%STATE%"
    if errorlevel 1 goto :fail
)
if exist "%MANIFEST%" (
    echo [설치] 이전 설치 기록을 찾았습니다. 설치 전 상태 기록을 유지하고 새 파일만 반영합니다.
) else (
    >"%MANIFEST%" echo JINGU-PATCH-INSTALL^|1|| (
        echo [오류] 설치 기록을 쓰지 못했습니다: JinGuPatchState\jingu-install.txt
        goto :fail
    )
    >>"%MANIFEST%" echo patch^|1.0.3|| (
        echo [오류] 설치 기록을 쓰지 못했습니다: JinGuPatchState\jingu-install.txt
        goto :fail
    )
    echo [설치] 설치 전 상태를 기록합니다. 제거하면 이 상태로 되돌립니다.
)
if not exist "%BACKUP%" (
    mkdir "%BACKUP%"
    if errorlevel 1 goto :fail
)
echo [설치] BepInEx 5.4.23.6 런타임 + Windows Mono BCL + 금고군협전 한국어 패치 복사 중...
call :put_file "winhttp.dll"
if errorlevel 1 goto :fail
call :put_file "doorstop_config.ini"
if errorlevel 1 goto :fail
call :put_file ".doorstop_version"
if errorlevel 1 goto :fail
call :put_tree "BepInEx\core"
if errorlevel 1 goto :fail
call :put_tree "unstripped_corlib"
if errorlevel 1 goto :fail
call :put_file "BepInEx\patchers\JinGuFontUnstripper.dll"
if errorlevel 1 goto :fail
call :put_tree "BepInEx\plugins\JinGuKoreanPatch"
if errorlevel 1 goto :fail
echo [완료] 금고군협전 한국어 패치 v1.0.3 설치가 완료되었습니다.
echo [참고] 원본 게임 파일^(data.unity3d, Assembly-CSharp.dll^)은 일절 수정되지 않았습니다.
echo [안내] 제거할 때 설치 전 상태로 되돌리려고 설치 전 파일과 설정을 "%STATE%"에 보관했습니다.
echo [안내] Steam에서 게임을 실행해 주세요.
pause
exit /b 0

:put_file
set "REL=%~1"
set "SRC=%PKG%\!REL!"
if not exist "%SRC%" (
    echo [오류] 배포 파일이 없습니다: !REL!
    exit /b 1
)
call :make_dir "!REL!"
if errorlevel 1 exit /b 1
call :is_ours "!REL!"
if not errorlevel 1 (
    call :record_once "created" "!REL!"
    if errorlevel 1 exit /b 1
    goto :put_file_copy
)
call :known_path "!REL!"
if errorlevel 1 (
    if exist "%GAME_DIR%\!REL!" (
        call :next_backup_name
        copy /Y "%GAME_DIR%\!REL!" "%BACKUP%\!N!.bak" >nul
        if errorlevel 1 (
            echo [오류] 기존 파일 보관 실패: !REL!
            exit /b 1
        )
        >>"%MANIFEST%" echo restore^|!REL!^|backup\!N!.bak|| (
            echo [오류] 설치 기록을 쓰지 못했습니다: !REL!
            exit /b 1
        )
        echo [설치] 기존 파일을 보관했습니다: !REL!
    ) else (
        >>"%MANIFEST%" echo created^|!REL!|| (
            echo [오류] 설치 기록을 쓰지 못했습니다: !REL!
            exit /b 1
        )
    )
)
:put_file_copy
copy /Y "%SRC%" "%GAME_DIR%\!REL!" >nul
if errorlevel 1 (
    echo [오류] 복사 실패: !REL!
    exit /b 1
)
exit /b 0

:put_tree
set "REL=%~1"
if not exist "%PKG%\!REL!\" (
    echo [오류] 배포 폴더가 없습니다: !REL!
    exit /b 1
)
call :is_ours "!REL!"
if not errorlevel 1 (
    call :record_once "created_tree" "!REL!"
    if errorlevel 1 exit /b 1
    goto :put_tree_copy
)
call :known_path "!REL!"
if not errorlevel 1 goto :put_tree_copy
if exist "%GAME_DIR%\!REL!\" (
    call :next_backup_name
    xcopy /E /I /Y /H /K "%GAME_DIR%\!REL!" "%BACKUP%\trees\!N!" >nul
    if errorlevel 1 (
        echo [오류] 기존 폴더 보관 실패: !REL!
        exit /b 1
    )
    >>"%MANIFEST%" echo merged_tree^|!REL!^|backup\trees\!N!|| (
        echo [오류] 설치 기록을 쓰지 못했습니다: !REL!
        exit /b 1
    )
    echo [설치] 기존 폴더를 보관했습니다: !REL!
) else (
    >>"%MANIFEST%" echo created_tree^|!REL!|| (
        echo [오류] 설치 기록을 쓰지 못했습니다: !REL!
        exit /b 1
    )
)
:put_tree_copy
xcopy /E /I /Y "%PKG%\!REL!" "%GAME_DIR%\!REL!" >nul
if errorlevel 1 (
    echo [오류] 복사 실패: !REL!
    exit /b 1
)
exit /b 0

:is_ours
if /i "%~1"=="BepInEx\plugins\JinGuKoreanPatch" exit /b 0
if /i "%~1"=="BepInEx\patchers\JinGuFontUnstripper.dll" exit /b 0
exit /b 1

:record_once
call :known_path "%~2"
if not errorlevel 1 exit /b 0
>>"%MANIFEST%" echo %~1^|%~2|| (
    echo [오류] 설치 기록을 쓰지 못했습니다: %~2
    exit /b 1
)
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
        exit /b 1
    )
)
exit /b 0

:known_path
set "REL=%~1"
>nul findstr /l /c:"^|!REL!^|" "%MANIFEST%"
if not errorlevel 1 exit /b 0
>nul findstr /e /l /c:"^|!REL!" "%MANIFEST%"
if not errorlevel 1 exit /b 0
exit /b 1

:next_backup_name
set /a N+=1
if exist "%BACKUP%\!N!.bak" goto :next_backup_name
if exist "%BACKUP%\trees\!N!" goto :next_backup_name
exit /b 0

:fail
echo [오류] 설치 실패: 게임 경로와 파일, 쓰기 권한, 게임 실행 여부를 확인하세요.
echo [안내] 일부 파일이 이미 복사되었다면 이 install.cmd가 있는 폴더의 uninstall.cmd를 실행해 설치 전 상태로 되돌린 뒤 다시 설치하세요.
pause
exit /b 1
