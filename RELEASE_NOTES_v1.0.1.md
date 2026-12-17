# 금고군협전 한국어 패치 v1.0.1 (2026-12-18)

Steam 정식판 **《금고군협전 (今古群侠传 / Psychic Kung Fu Master, AppID 3313720, Version 1.12 / Build 23953856)》**용 무수정 BepInEx 5 한국어 패치 고유명사 한자음 표준화 업데이트입니다.

## 주요 변경 내역 (v1.0.0 → v1.0.1)
- **고유명사 한자음 음차 전수 감사 및 교정 (`1,567`건 검수)**: 무공·심법·인명·지명·문파·신병 고유명사의 과도한 풀어쓰기를 한자음 음차 원칙으로 교정 (`translations_by_id.tsv` **460행** / `translations_exact.tsv` **461행** 갱신; 잔존 한자 `0`건, 포맷·태그 오류 `0`건)
- **도면·일반 명사 자연어 보존**: `도면`류 아이템과 일반 호칭·사물 명사는 억지 한자음 변환 없이 자연스러운 한국어로 정밀 보정
- **빌드 프로젝트 경로 정규화**: 공개 소스 `.csproj`의 로컬 절대 경로를 MSBuild 프로퍼티(`$(GameDir)`, `$(BepInExCoreDir)`)로 치환

## 파일 무결성 (SHA-256)
```text
eccc0fef1b1a3d03590c6c1eab0338be25639bfdbed6ef915c1926b17bd023ae  JinGuKoreanPatch_v1.0.1.zip
622afb3a70e849135b1dcfc48eda0fda01adca5a38f368885c2739b137d1663c  BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll
955e96578c657aed365bd685d53562febdf4a47e1eb1527bff678c65fb8b4371  BepInEx/patchers/JinGuFontUnstripper.dll
```
