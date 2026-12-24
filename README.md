# 금고군협전 (今古群侠传 / Psychic Kung Fu Master) 한국어 패치 v1.0.3

Steam 정식판 **《금고군협전 (AppID 3313720, Version 1.12 / Build 23953856)》**용 무수정 BepInEx 5 한국어 패치입니다.
원본 게임의 실행·스크립트·에셋 파일을 일절 덮어쓰지 않고 메모리 후킹 방식으로 동작합니다.

## 수록 내역
- **게임 텍스트 전수 번역 (28,454개 고유 중국어 문자열 → ID 28,489행 / 정확 일치 28,860행)**: 2단계 전문 무협 번역·퇴고 파이프라인으로 전량 번역·검수 완료 (잔존 한자 0건, 포맷/태그 오류 0건)
- **v1.0.1 고유명사 한자음 음차 전수 감사**: 무공·심법·인명·지명·문파·신병 고유명사 **1,567건** 전수 검수 및 풀어쓰기 교정(ID 460행 / 정확 일치 461행 한자음 음차 표준화, 도면·일반 명사 자연어 유지)
- **무수정 BepInEx 5.4.23.6 + `JinGuFontUnstripper.dll` 프리로더**: Unity `2021.3.15f1c1`의 스트립된 `UnityEngine.Font` 네이티브 호출을 메모리에서 복원하며, Windows Mono BCL(`unstripped_corlib`, MIT 라이선스)을 `doorstop_config.ini`로 연동
- **한국어 폰트 (SIL OFL 1.1)**: `NotoSansKR-Medium.ttf` + `SongMyung-Regular.ttf` (레거시 UGUI `Text` 및 `TextMeshPro` 동적 SDF 자동 폴백)

## 설치 방법
1. 기존에 타 비공식 패치로 원본 게임 파일을 덮어쓴 적이 있다면 Steam에서 **게임 파일 무결성 검사**를 먼저 실행해 원본을 복원하세요.
2. `JinGuKoreanPatch_v1.0.3.zip` 압축을 풉니다.
3. `install.cmd`를 실행하거나, 압축 안의 파일들을 `JinGu.exe`가 있는 폴더(`Steam\steamapps\common\JinGu\JinGu\`)에 그대로 복사합니다.
4. Steam에서 게임을 실행합니다.

설치기는 이번에 새로 만든 파일·폴더와 설치 전부터 있던 파일을 구분해 `JinGuPatchState\jingu-install.txt`에 기록합니다. 이미 있던 `BepInEx`, 다른 모드, 사용자의 `doorstop_config.ini`·`winhttp.dll`은 삭제하지 않고 보관본을 따로 남깁니다. (다른 설치기가 쓰는 `HyupPatch` 폴더는 만들지도 읽지도 않습니다.)

## 제거 방법
- 압축을 푼 폴더의 `uninstall.cmd`를 실행합니다(`install.cmd`는 이 파일을 게임 폴더에 복사하지 않습니다. `install.cmd`로 설치했든 압축 안의 파일을 게임 폴더에 직접 복사해 설치했든 압축을 푼 폴더에서 실행합니다). 게임 폴더는 `JINGU_GAME_DIR` 환경 변수, 기본 Steam 경로(`C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu\`), 또는 실행할 때 입력한 `JinGu.exe`가 있는 폴더 경로로 찾습니다. 설치 기록(`JinGuPatchState\jingu-install.txt`)을 기준으로 동작합니다. (세이브 파일 및 원본 게임 파일 무손상)
  - 실행 전에 기록 전체를 먼저 검사합니다. 다음 중 하나라도 있으면 **파일을 하나도 지우지 않고 중단**하고 그대로 안내합니다: 설치기가 실제로 쓰는 경로 목록에 없는 경로 / 경로가 빈 줄 / 알아보지 못하는 줄 / 첫 줄(`JINGU-PATCH-INSTALL`)이 없는 기록(헤더는 첫 줄에서만 인정합니다) / 실제로 읽었을 때 줄이 하나도 없는 기록(빈 파일) / 되돌릴 작업 줄(`created`, `created_tree`, `restore`, `merged_tree`)이 하나도 없는 기록(기록이 헤더와 버전 줄까지만 남고 잘린 경우 — 보관본도 그대로 둡니다) / 보관본 경로가 `JinGuPatchState\backup` 밖이거나 `..` 또는 드라이브·슬래시를 포함한 줄 / 보관본이 사라졌거나 파일·폴더 종류가 기록(`restore`=파일, `merged_tree`=폴더)과 다른 줄.
  - 검사를 통과하면 한패 파일(`BepInEx\plugins\JinGuKoreanPatch`, `BepInEx\patchers\JinGuFontUnstripper.dll`, `BepInEx\config\com.hyupwiki.jingu.koreanpatch.cfg`)은 기록에 있든 없든 항상 지웁니다. 제거 후 옛 한패가 되살아나지 않습니다.
  - 설치기가 새로 만든 공용 로더 파일·폴더(`BepInEx\core`, `unstripped_corlib`, `winhttp.dll`, `doorstop_config.ini`, `.doorstop_version`)는 삭제합니다. 설치 전부터 있던 로더는 설치기가 보관해 둔 원본 내용으로 되돌아갑니다(설치 전 파일이 제거 도중 사라졌더라도 보관본에서 복원합니다).
  - 설치 전부터 로더가 있었는지는 `doorstop_config.ini` 하나만 있는지로 판정하지 않고, **`winhttp.dll`과 `BepInEx\core`가 함께 설치 전부터 있었는지**(기록에 `restore`/`merged_tree`로 남았는지)로 판정합니다.
  - 설치기가 만든 공용 로더이고 제거 직후 `BepInEx\plugins` 또는 `BepInEx\patchers`에 이 패치 것이 아닌 파일이 남아 있으면(설치 전부터 있었거나 설치 뒤에 넣었거나) 로더는 지우지 않고 안내합니다. 이 경우 남은 모드가 계속 동작하도록 보관본과 설치 기록(`JinGuPatchState`)을 그대로 남겨 둡니다.
  - 설치 전부터 있던 공용 로더는 제거 직후 다른 모드가 남아 있어도 지우지 않고 보관본으로 되돌립니다. 이 되돌리기를 마치면 `JinGuPatchState`(보관본·설치 기록)를 지웁니다. 되돌리기를 끝내지 못하면 다음 항목처럼 `JinGuPatchState`를 남깁니다.
  - 되돌리기를 끝내지 못하면(게임이 파일을 잡고 있어 복사·삭제가 실패하면) 그 단계에서 되돌리기를 멈추고 실패로 끝납니다. 설치 전부터 있었던 폴더를 되돌릴 때는 기존 폴더를 지운 뒤 폴더가 그대로 남아 있으면(게임이나 다른 프로그램이 폴더 안 파일을 잡고 있으면) 옛 파일과 새 파일이 섞인 로더를 남기지 않으려고 되돌리지 않고 실패로 끝납니다. 이미 되돌린 항목은 그대로 두고 남은 항목·공용 로더·`JinGuPatchState`는 지우지 않으며, 보관본 위치와 수동 복원 방법을 화면에 안내합니다. 게임·Steam을 모두 종료한 뒤 같은 파일을 다시 실행하면 남은 복원을 이어서 합니다.
- 설치 기록이 없는 v1.0.2 이전 설치본은 공용 로더(`BepInEx\core`, `winhttp.dll`, `doorstop_config.ini`, `.doorstop_version`, `unstripped_corlib`)를 다른 모드와 공유하고 있어 지우지 않습니다. 패치 플러그인·폰트 패처·패치 설정만 제거하고, 남긴 항목을 화면에 안내합니다.

## 저작권 및 라이선스
- 본 배포물에는 원작 게임의 바이너리·에셋 파일이나 제3자 패치 파일이 일절 포함되지 않습니다.
- 동봉된 BepInEx 5는 LGPL-2.1(`LICENSE-BepInEx.txt`), Windows Mono BCL(`unstripped_corlib`)은 MIT 라이선스, 한국어 폰트(`NotoSansKR-Medium.ttf`, `SongMyung-Regular.ttf`)는 SIL Open Font License 1.1(`BepInEx/plugins/JinGuKoreanPatch/fonts/OFL.txt`)을 따릅니다.
