# 금고군협전 한국어 패치 v1.0.0 (2026-12-17)

Steam 정식판 **《금고군협전 (今古群侠传 / Psychic Kung Fu Master, AppID 3313720, Version 1.12 / Build 23953856)》**용 무수정 BepInEx 5 한국어 패치 첫 정식 릴리스입니다.

## 주요 변경 및 수록 내역
- **전수 번역 및 2단계 퇴고**: 고유 중국어 문자열 **28,454건** 전량 번역·검수 (`translations_by_id.tsv` 28,489행, `translations_exact.tsv` 28,860행, 잔존 한자 0건, 포맷 오류 0건)
- **원본 무수정 BepInEx 5.4.23.6 아키텍처**: `Assembly-CSharp.dll`·`data.unity3d`를 일절 변조하지 않고 `JinGuFontUnstripper.dll` 프리로더 + Windows Mono BCL(`unstripped_corlib`) + `JinGuKoreanPatch.dll` 메모리 후킹으로 구동
- **실기 GPU QA 및 UI 보정 완료**: Steam 직접 실행·타이틀·인게임 HUD·튜토리얼 실기 캡처 검수 및 버튼 줄바꿈(`새 게임`·`불러오기`·`미획득`·`생략`) 교정
- **SIL OFL 1.1 한국어 폰트 동봉**: `NotoSansKR-Medium.ttf`, `SongMyung-Regular.ttf`

## 파일 무결성 (SHA-256)
```text
17ba0dd438e624a1e6fa5467e2404664f005b773a00d9cf2822a64e32d41cf26  JinGuKoreanPatch_v1.0.0.zip
622afb3a70e849135b1dcfc48eda0fda01adca5a38f368885c2739b137d1663c  BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll
955e96578c657aed365bd685d53562febdf4a47e1eb1527bff678c65fb8b4371  BepInEx/patchers/JinGuFontUnstripper.dll
```
