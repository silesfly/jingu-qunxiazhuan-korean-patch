@echo off
chcp 65001 >nul
setlocal
set "DEFAULT_DIR=C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu"
if exist "%DEFAULT_DIR%\JinGu.exe" (
    set "GAME_DIR=%DEFAULT_DIR%"
) else (
    set /p "GAME_DIR=JinGu.exe가 있는 폴더 경로를 입력하세요: "
)
set "GAME_DIR=%GAME_DIR:"=%"
if not exist "%GAME_DIR%\JinGu.exe" (
    if exist "%GAME_DIR%\JinGu\JinGu.exe" (
        set "GAME_DIR=%GAME_DIR%\JinGu"
    )
)
if exist "%GAME_DIR%\BepInEx\plugins\JinGuKoreanPatch" (
    rmdir /s /q "%GAME_DIR%\BepInEx\plugins\JinGuKoreanPatch"
    echo [완료] JinGuKoreanPatch 플러그인 폴더를 제거했습니다.
) else (
    echo [안내] 설치된 JinGuKoreanPatch 폴더를 찾지 못했습니다.
)
if exist "%GAME_DIR%\BepInEx\patchers\JinGuFontUnstripper.dll" (
    del /q "%GAME_DIR%\BepInEx\patchers\JinGuFontUnstripper.dll"
)
if exist "%GAME_DIR%\BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg" (
    del /q "%GAME_DIR%\BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg"
)
echo [완료] 패치 제거가 완료되었습니다. 세이브 파일과 원본 게임 파일은 그대로 보존됩니다.
pause
