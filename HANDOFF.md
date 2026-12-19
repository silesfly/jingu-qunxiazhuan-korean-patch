# 금고군협전 한국어 패치 v1.0.2

- 기반 v1.0.1 ZIP의 TSV만 추출. `translations_by_id.tsv` 28,489행과 `translations_exact.tsv` 28,860행 중 이중 이스케이프 4+8행 교정. 강호상견곤법 ID -1922872238 및 입문 설명 일치. ID 원문은 language_raw.json과 대조.
- 빈값, 한자·가나, 디코딩 후 리터럴 `\n`, 중괄호·서식·태그 불일치 0. 플러그인 및 폰트 패처 Release 빌드 통과(패키징 시 현재 소스로 재빌드, 경고 0/오류 0).
- 설치·제거 오류 분기 8+3개 정적 확인. 설치기는 개별 복사 실패를 보고하며 이미 복사한 파일을 되돌리지는 않음.
- v1.0.2 릴리스 ZIP `JinGuKoreanPatch_v1.0.2.zip` 빌드: v1.0.1과 동일한 48파일 flat 구조(신규 빌드 DLL 2종 + 수정 TSV 2종 + `install.cmd`/`uninstall.cmd`/`README.md` + 기존 런타임/폰트/라이선스). `unzip -t` CRC PASS, 교체 대상 외 41개 파일 v1.0.1 해시 보존, TSV 28,489+28,860=57,349행 PASS.
- 기준 커밋 `2c208db050d6595152f8a8170cfbba8f2bc3c945`. `SHA256SUMS.txt`는 v1.0.2 패키지 기준으로 갱신. `.gitattributes`에 `*.cmd text eol=crlf whitespace=cr-at-eol`를 추가해 CRLF `.cmd`의 `git diff --check` PASS.
- 2026-12-20 RTX 5090 Windows Steam 실측: 원본 게임 폴더를 별도 보존한 뒤 동일 경로의 SHA-256 일치 복제본에서 ZIP의 install.cmd 및 uninstall.cmd를 cmd.exe로 실행(각 exit 0). JinGu Korean Patch 1.0.2, IdMap=28489, ExactMap=28860, 폰트 3종 OK. 한국어 타이틀(새 게임·계속하기·불러오기) 캡처 확인.
- BepInEx 오류·예외 0건. 정상 종료·제거 후 대상 플러그인 디렉터리 부재 확인. 기존 한패·모드 포함 원본 폴더 복귀, 게임·세이브 전체 상대경로와 파일별 SHA-256 전후 일치.
- SHA-256 (게임 목록 / 세이브 목록 / 화면 / BepInEx 로그):
  - 483a57e27cecf8acc7f1031750eb5d08b11c851269f8ac8183a589e8fec76428
  - 36c5aad6ed40596ab52bdc1b749ba5655c17597e786fc1fda4750926b1da210f
  - 94b8143bd73bbf53551671adea0e7192a192ab37248d9475824dfd41dc712105
  - 6b39438e98e930bd8455036df24f5eb5e55d1edf0e1f77dc2bb2889eddb01f38
- NOT_RUN: Windows 실패 주입, 세이브 로드·저장 및 전체 플레이.

## SHA-256 (기반 ZIP·v1.0.2 패키지·변경 파일)

```
eccc0fef1b1a3d03590c6c1eab0338be25639bfdbed6ef915c1926b17bd023ae JinGuKoreanPatch_v1.0.1.zip (기반)
90456af9804797d23175703519ff0552bbecd39f4afdc42b6509c2130c64d4f3 JinGuKoreanPatch_v1.0.2.zip (v1.0.2 패키지)
429a83ca14ee2486c045342cdeca14a4eeace2308cf9e8f650c75616345d1ccc BepInEx/patchers/JinGuFontUnstripper.dll (v1.0.2 빌드)
1ff8db08faad9210578137a94f2e0cb099367f62c2b7ffe58c7cb6772db4ffe9 BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll (v1.0.2 빌드)
3cdd3331e0a6c2061710c5de705eb81bb0e35f8e84b22ebff950ebe60b83f96d .gitattributes
73d6becb45d3eca18ab7a8ba2c3844dcf3c80571c66c25df111e6833389af149 translations_by_id.tsv
16182186c68ad8cc3730d03da97c7cc31128ee4890aa4135649765a9f3746a22 translations_exact.tsv
6a7f91e38cb672495e169507dd74e6cefe0b1ca6d9baa21390ffd5c4397ad078 .gitignore
70b0b7c5cd7f659d608c806cd03e2d9560580f183fa133ded4e894192997a054 README.md
0a2135f45ef2eee2cce9a86cbe75b87c937933c76818572e41fff0cead5de1f2 install.cmd
2279441b11256728e12b6f55340c3f62394e3343dd817d51aa6dee58716d6397 JinGuKoreanPatch.cs
cf0914e2a7c46c06794dd026ef9ce0277a23d46b5d19c11434d6c732e76b42dc uninstall.cmd
```
