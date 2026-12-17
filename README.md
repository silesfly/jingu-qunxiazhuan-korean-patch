# 금고군협전 (今古群侠传 / Psychic Kung Fu Master) 한국어 패치 v1.0.1

Steam 정식판 **《금고군협전 (AppID 3313720, Version 1.12 / Build 23953856)》**용 무수정 BepInEx 5 한국어 패치입니다.
원본 게임의 실행·스크립트·에셋 파일을 일절 덮어쓰지 않고 메모리 후킹 방식으로 동작합니다.

## 수록 내역
- **게임 텍스트 전수 번역 (28,454개 고유 중국어 문자열 → ID 28,489행 / 정확 일치 28,860행)**: 2단계 전문 무협 번역·퇴고 파이프라인으로 전량 번역·검수 완료 (잔존 한자 0건, 포맷/태그 오류 0건)
- **v1.0.1 고유명사 한자음 음차 전수 감사**: 무공·심법·인명·지명·문파·신병 고유명사 **1,567건** 전수 검수 및 풀어쓰기 교정(ID 460행 / 정확 일치 461행 한자음 음차 표준화, 도면·일반 명사 자연어 유지)
- **무수정 BepInEx 5.4.23.6 + `JinGuFontUnstripper.dll` 프리로더**: Unity `2021.3.15f1c1`의 스트립된 `UnityEngine.Font` 네이티브 호출을 메모리에서 복원하며, Windows Mono BCL(`unstripped_corlib`, MIT 라이선스)을 `doorstop_config.ini`로 연동
- **한국어 폰트 (SIL OFL 1.1)**: `NotoSansKR-Medium.ttf` + `SongMyung-Regular.ttf` (레거시 UGUI `Text` 및 `TextMeshPro` 동적 SDF 자동 폴백)

## 설치 방법
1. 기존에 타 비공식 패치로 원본 게임 파일을 덮어쓴 적이 있다면 Steam에서 **게임 파일 무결성 검사**를 먼저 실행해 원본을 복원하세요.
2. `JinGuKoreanPatch_v1.0.1.zip` 압축을 풉니다.
3. `install.cmd`를 실행하거나, 압축 안의 파일들을 `JinGu.exe`가 있는 폴더(`Steam\steamapps\common\JinGu\JinGu\`)에 그대로 복사합니다.
4. Steam에서 게임을 실행합니다.

## 제거 방법
- `uninstall.cmd`를 실행하면 패치 플러그인과 프리로더가 즉시 제거됩니다. (세이브 파일 및 원본 게임 파일 무손상)

## 저작권 및 라이선스
- 본 배포물에는 원작 게임의 바이너리·에셋 파일이나 제3자 패치 파일이 일절 포함되지 않습니다.
- 동봉된 BepInEx 5는 LGPL-2.1(`LICENSE-BepInEx.txt`), Windows Mono BCL(`unstripped_corlib`)은 MIT 라이선스, 한국어 폰트(`NotoSansKR-Medium.ttf`, `SongMyung-Regular.ttf`)는 SIL Open Font License 1.1(`BepInEx/plugins/JinGuKoreanPatch/fonts/OFL.txt`)을 따릅니다.
