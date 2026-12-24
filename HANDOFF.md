# 금고군협전 한국어 패치 v1.0.3 (공개 준비, 2026-12-25)

- 기준 `feat/installer-prep`(`d7f1295` 위 이번 검토 반영 커밋), `origin/main` `43ce787`. 공개용 ZIP `dist/JinGuKoreanPatch_v1.0.3.zip`(13,174,344 B, SHA-256 `8fe75df2…`)은 바꾸지 않았다. 게임 실행·push·태그·릴리스 없음.
- **문서 정정(RELEASE_NOTES_v1.0.3.md)**:
  - '알려진 문제'의 안내 상자 가로 잘림 항목 삭제. v103b 실기 화면은 2560×1600이고 기존 `guide.png`(1920×1200)는 DPI 배율 때문에 실제 화면의 왼쪽 위 일부만 담은 캡처였다(v103b `full*.png` 2560×1600, `fieldWide.png` 1916×1065). 예전 측정값(상자 왼쪽 x=1617, 글자 중심 x≈1888) 기준 상자 오른쪽 끝은 약 2160으로 2560 안에 들어간다. 같은 안내 장면의 전체 화면 재캡처는 NOT_RUN으로 옮겼다.
  - '확인한 것'에 v103b 실기 결과 추가(제거 문구 정정 포함): 공개 v1.0.2 위 덮어 설치 exit 0·`[오류]` 0건(43/43 일치), 인물·행낭·무학·대화 창 표시, `uninstall.cmd` exit 0·파일 191개→147개(`pre.sha256` 191개→`removed.sha256` 147개, 한패 전용 7개·`JinGuPatchState` 37개 제거, 남은 147개는 `pre.sha256`과 해시 차이 0), 시험이 끝난 뒤 따로 보관한 원본 폴더로 되돌려 게임 147개(`gamefinal.sha256`=`game.sha256`, `79af74e6…`)·세이브 15개(`saverestore.sha256`=`saveorig.sha256`, `e1020e9e…`)가 시험 전과 일치, Steam Cloud 로컬·Steam 로그 기준 정상. 제거 직후 `removed.sha256`과 시험 전 원본 `game.sha256`은 4개가 달랐다: `BepInEx\cache\chainloader_typeloader.dat`(`4784749d…`→`628b4e83…`), `BepInEx\cache\harmony_interop_cache.dat`(`c99c2c56…`→`c3bfbb95…`), `BepInEx\LogOutput.log`(`7a352255…`→`abddb633…`)는 게임 실행 때 다시 쓰이는 캐시·로그이고, `doorstop_config.ini`(`f881d584…`→`d9602c0a…`)는 보관본 `backup\2.bak`(`pre.sha256` 117행, 같은 값)대로 복원된 것이다. 실제 게임 실행 NOT_RUN 문구 제거, 남은 NOT_RUN은 전체 화면 재캡처·창 모드 1920×1080 같은 장면·원문 언어 대조·ACL 권한 거부 주입.
  - 폰트 패처 DLL 설명 정정: 공개 v1.0.2 DLL과 IL·문자열·메타데이터(매니페스트) 차이 0, MVID와 PE 디버그 디렉터리(CodeView·PdbChecksum 제거, Reproducible 1개)만 변경.
  - ZIP 비교 기준을 공개 v1.0.2 ZIP(`90456af9…`)으로 정정(항목 이름·순서 48개 동일, 항목별 SHA-256 대조 43개 동일·5개 변경): `BepInEx/patchers/JinGuFontUnstripper.dll`(6,144 B `429a83ca…`→`7c540fa0…`), `BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll`(15,872 B `1ff8db08…`→17,408 B `7511d49c…`), `README.md`(`70b0b7c5…`→`71b7c0b9…`), `install.cmd`(`0a2135f4…`→`9d6bb958…`), `uninstall.cmd`(`cf0914e2…`→`7d81d167…`). 직전 내부 후보와의 차이(2개 항목 교체)는 사용자 문서에서 빼고 이 기록에만 남긴다.
  - 2026-12-25 정정(RELEASE_NOTES '확인한 것' 첫 항목): 읽기 전용 기록 시험 문장이 공용 로더 기록(v1~v4)과 패처 파일·플러그인 폴더 기록(w1·w2)의 확인 범위를 구분하지 않아, 오류 줄의 멈춘 대상 경로·기록 파일 바이트 불변·읽기 전용 해제 뒤 재설치 성공·제거 뒤 설치 전 상태 복귀를 모든 경우에 확인한 것처럼 읽혔다. `tests/t5/run_t5.ps1` (v) 절을 대조해 공용 로더 기록 시험(v1~v4)은 실패 코드·`설치 기록을 쓰지 못했습니다` 안내·대상 파일 미변경까지만 확인하고, 패처 파일·플러그인 폴더 기록 시험(w1·w2)에서만 나머지를 확인한다고 문장을 분리했다. 시험 코드·ZIP은 바꾸지 않았고 시험 숫자(23개 시나리오 237검사)는 그대로다.
- **T5 추가(tests/t5/run_t5.ps1)**:
  - 기존 (v) 4케이스는 `:put_file`/`:put_tree`의 인라인 기록 쓰기(created 파일·restore 파일·merged_tree·created_tree)만 지나고 `:record_once` 실패 경로를 직접 지나지 않는다는 주석 추가.
  - 새 (w) 시나리오: 공용 로더 기록(winhttp.dll, doorstop_config.ini, .doorstop_version, BepInEx\core, unstripped_corlib)이 이미 있는 기록 파일을 읽기 전용으로 만들고 (w1) 패처 파일(`BepInEx\patchers\JinGuFontUnstripper.dll`), (w2) 플러그인 폴더(`BepInEx\plugins\JinGuKoreanPatch`)의 `:record_once` 기록이 실패하는 경우를 각각 시험했다. 실패 종료 코드·`설치 기록을 쓰지 못했습니다` 안내와 함께 오류 줄에 멈춘 대상 경로가 나오는지(`[오류] 설치 기록을 쓰지 못했습니다: <대상>`), 기록 파일 전체 내용이 실패 전과 바이트 단위로 같은지(`ReadAllBytes` 비교), 대상 미복사·기록 미추가를 확인하고, 읽기 전용을 푼 뒤 다시 설치하면 exit 0·`[오류]` 0건·기록 추가에 성공하며, 이어서 제거하면 설치 전 상태(항목 추가/누락/해시 변경 0)로 돌아가는지 확인했다.
  - Windows 시험 PC T5 전체 재실행: `T5 RESULT: PASS` — **23개 시나리오 237검사 0실패**, exit 0(가짜 게임 폴더만 사용, 창 없이 숨김, BelowNormal, `pwsh -NoProfile -NonInteractive -File`).
- **공개 준비 확인**:
  - `SHA256SUMS.txt` 3행(ZIP `8fe75df2…`, 플러그인 DLL `7511d49c…`, 폰트 패처 DLL `7c540fa0…`)이 ZIP과 ZIP 안 두 DLL 해시에 일치.
  - `README.md` 제목·내려받기 파일 이름 `JinGuKoreanPatch_v1.0.3.zip` 일치, 제거 안내는 압축을 푼 폴더의 `uninstall.cmd` 기준. ZIP 루트 48개 항목에 `RELEASE_NOTES_v1.0.3.md`를 넣지 않는 기존 관행 유지, ZIP은 git 미추적(`*.zip`). 태그는 만들지 않았다(기존 로컬 태그 v1.0.0-20261217, v1.0.1-20261218, v1.0.2; push·태그 금지).
  - `feat/installer-prep`에 로컬 커밋, `origin/main` 위 단일 커밋인 로컬 브랜치 `release/v1.0.3`을 이번 트리로 다시 만듦(추적 파일 트리는 `feat/installer-prep`과 동일, 작성자·커미터는 `origin/main`과 같은 형식).
  - 민감 문자열 검사: `origin/main..release/v1.0.3` 추가 줄, 새 커밋 메시지, ZIP 48개 항목 텍스트와 DLL 원시 바이트(ASCII·UTF-16LE/BE)에서 지정 문자열(계정 이름 2종·리눅스 홈 경로·Windows 사용자 폴더 표기·실행 식별자)과 내부 호스트 이름 0건.
- **문서-코드 충돌**:
  - ① 후보 ZIP 2차 섹션의 안내 상자 잘림 조사 결론은 DPI 배율 때문에 실제 화면의 왼쪽 위만 담은 1920×1200 캡처를 전체 화면으로 오인한 것 → **RESOLVED**(v103b 2560×1600 실기 캡처·좌표로 정정, RELEASE_NOTES '알려진 문제' 삭제). ② 기존 RELEASE_NOTES의 '이전 DLL과 디버그 디렉터리만 변경'·'공개 v1.0.2 대비 두 파일만 교체' 문장은 MVID 누락·직전 내부 후보 기준 → **RESOLVED**(MVID·PE 디버그 디렉터리 명시, 공개 v1.0.2 ZIP 항목 해시 기준 5개 변경으로 재작성). ③ 기존 후보 섹션의 T5 22개 시나리오 211검사는 그 라운드 기록이고 현재 시험은 23개 237검사(이 절). ④ v103b '제거 후 게임 파일 147개와 세이브 파일 15개가 설치 전 해시와 같아졌다' 문구는 제거 직후(`removed.sha256` 147개)와 시험 뒤 원본 폴더 복귀(`gamefinal.sha256`=`game.sha256`·`saverestore.sha256`=`saveorig.sha256`)를 구분하지 않았고, `game.sha256` 대비 4개 차이(캐시·로그 3개, 보관본 복원 `doorstop_config.ini`)도 누락 → **RESOLVED**(RELEASE_NOTES·HANDOFF에서 (a) 제거 exit 0·191→147·차이 4개 이유와 (b) 원본 폴더 복귀 후 게임 147개·세이브 15개 시험 전 일치로 분리). ⑤ 직전 라운드 RELEASE_NOTES '확인한 것' 첫 항목이 읽기 전용 기록 실패 때의 '오류 줄에 멈춘 대상 경로 표시·기록 파일 바이트 불변·재설치 성공·제거 뒤 설치 전 상태 복귀'를 공용 로더 기록과 패처 파일·플러그인 폴더 기록 모두에서 확인한 것처럼 썼으나, `tests/t5/run_t5.ps1` (v) 절은 공용 로더 기록(v1~v4)에서 실패 코드·오류 문구·대상 파일 미변경만 검사하고 나머지는 (w) 절(w1·w2)에서만 검사한다 → **RESOLVED**(RELEASE_NOTES 문장을 두 묶음의 확인 범위로 분리하고 이 절에 기록, 시험 코드는 그대로). 그 밖의 새 충돌 없음.
- **NOT_RUN**: 같은 안내 장면 전체 화면 재캡처, 창 모드 1920×1080의 같은 안내 장면, 원문 언어 화면 대조, ACL 권한 거부 실패 주입, 게임 실행, push·태그·릴리스.

# 금고군협전 한국어 패치 v1.0.3 (후보 ZIP 2차, 2026-12-24)

- 기준 `feat/installer-prep` `ce6fe5a` 위의 로컬 작업. push·태그·게시·병합하지 않았다.
- **설치 기록 오류 표시 수정(실기에서 확인된 결함)**: `install.cmd`의 `:record_once`는 바로 앞 `call :known_path`가 남긴 ERRORLEVEL 1을 `>>"%MANIFEST%" echo ...`가 0으로 되돌리지 않아, 기록을 실제로 쓴 뒤에도 `if errorlevel 1`이 항상 참이 되어 `[오류] 설치 기록을 쓰지 못했습니다`를 두 번 출력했다(공개판 v1.0.2 위 설치에서 확인). 또 `:record_once`를 호출한 두 곳(`:put_file`, `:put_tree`)이 반환값을 보지 않아, 기록이 정말 실패해도 설치가 계속됐다.
  - 이제 기록 쓰기 명령 자체의 결과로 판정한다: `>>"%MANIFEST%" echo <줄>|| (echo [오류] ... & exit /b 1)` 형태. Windows cmd에서 리디렉션이 실패하면 `||` 분기가 실행되고, 성공하면 이전 ERRORLEVEL과 무관하게 `||`가 실행되지 않으며, 기록 줄 끝에 공백이 붙지 않는 것을 실측으로 확인했다. 적용 위치: `:record_once`(install.cmd:169-176), `:put_file`의 restore/created 기록(104, 110행), `:put_tree`의 merged_tree/created_tree 기록(145, 151행), 새 기록의 헤더·버전 줄(44, 48행).
  - 호출한 쪽은 `call :record_once ...` 바로 다음 줄에 `if errorlevel 1 exit /b 1`(92, 133행)을 두어, 기록 실패 시 `:put_file`/`:put_tree`가 1을 반환하고 `install.cmd:60-72`의 `if errorlevel 1 goto :fail`로 설치를 멈춘다.
  - `uninstall.cmd`는 같은 실수가 없다: 설치 기록(`jingu-install.txt`)을 쓰는 곳이 없고(읽기만 한다), 기록 파일로 향하는 `>`/`>>` 리디렉션이 한 곳도 없다. `call :make_dir` 뒤의 ERRORLEVEL 검사는 모두 곧바로 copy/xcopy/mkdir 결과를 본다. `uninstall.cmd`는 바꾸지 않았다.
- **T5 시험 추가(tests/t5/run_t5.ps1)**:
  - 정상 설치 출력에 `[오류]`가 없는지 검사: (a) 새 설치, (e) 두 번째 설치(같은 판 재설치), (g) 공개판 v1.0.2 위 설치 출력(3검사).
  - 새 시나리오 (v) '설치 기록을 쓸 수 없음(읽기 전용)': 기록 파일을 읽기 전용으로 만든 뒤 네 기록 쓰기 지점(created 파일 v1, restore 파일 v2, merged_tree v3, created_tree v4)을 각각 지나게 해 실패 종료 코드·`설치 기록을 쓰지 못했습니다` 안내·해당 파일 미복사/미변경을 검사한다(12검사).
  - **고치기 전 스크립트 재현**: `install.cmd`만 `ce6fe5a` 판(`4a5fee1a…`)으로 되돌린 사본에서 새 시험을 먼저 돌려 **10검사 실패**((a)·(g) 출력의 `[오류]`, (v) 네 케이스의 exit 0과 복사·교체 진행)를 확인했다. 고친 뒤 같은 시험은 `T5 RESULT: PASS` — **22개 시나리오 211검사 0실패**(exit 0, Windows 시험 PC headless, 창 없이, 가짜 게임 폴더만 사용).
- **폰트 패처 DLL의 개인 경로 제거**:
  - 후보 ZIP의 `JinGuFontUnstripper.dll`(6,144 B, `429a83ca…`)에 빌드기 PDB 절대 경로(사용자 홈 디렉터리 아래 `.../Release/net472/JinGuFontUnstripper.pdb`)가 ASCII 문자열로 박혀 있었다(공개 v1.0.2 ZIP의 같은 파일에도 있음). `JinGuKoreanPatch.dll`(17,408 B, `7511d49c…`)에는 개인 경로·RSDS·PDB 문자열이 없다.
  - 두 csproj의 Release 구성에 `<DebugType>none</DebugType>`·`<DebugSymbols>false</DebugSymbols>`를 추가했다(다음 SDK 빌드부터 PDB·CodeView 경로 미포함).
  - Windows 시험 PC에서 Roslyn csc로 다시 빌드했다: `/nologo /nostdlib+ /target:library /langversion:latest /deterministic /warn:4 /optimize+ /highentropyva+ /debug-`, 참조 `mscorlib`·`System`·`System.Core`(프레임워크 4.0.30319)와 게임 `BepInEx\core\Mono.Cecil.dll`, 입력 `src\JinGuFontUnstripper\JinGuFontUnstripper.cs` + `[assembly: TargetFramework(".NETFramework,Version=v4.7.2", FrameworkDisplayName = ".NET Framework 4.7.2")]` 한 줄(리포 밖 임시 파일) — 경고 0/오류 0, 6,144 B, SHA-256 `7c540fa0…`.
  - IL 비교(`ilcompare`, Mono.Cecil 0.11.5): 매니페스트 45항목(형식 5·메서드 10·필드 6·`ldstr` 11·IL 명령 160) **차이 0**, 허용 차이 MVID와 PE 디버그 디렉터리(이전 CodeView+PdbChecksum+Reproducible 3개 → 새 Reproducible 1개)뿐. 새 DLL 원시 바이트의 ASCII·UTF-16LE/BE 검사에서 지정 문자열 5종(빌드 사용자 계정 이름 2종, 리눅스 홈 경로, Windows 사용자 폴더 경로 표기, 실행 식별자) 0건.
  - csproj 변경 자체는 .NET 8 SDK Release 빌드로도 확인했다(같은 매니페스트 차이 0, 디버그 디렉터리 Reproducible 1개, CodeView 경로 없음). 채택 DLL은 Windows 시험 PC의 csc 빌드다.
- **후보 ZIP 2차**: `JinGuKoreanPatch_v1.0.3.zip` — 13,174,344 B, 48파일, SHA-256 `8fe75df2e415ebb9fc58e3b48101986fadf42190695f9f74be5b83c1fa26c20f`. 직전 후보(`2bab884a…`, 13,174,454 B)에서 `install.cmd`(`4a5fee1a…` → `9d6bb958…`, 6,667 B·210줄 CRLF)와 `BepInEx/patchers/JinGuFontUnstripper.dll`(`429a83ca…` → `7c540fa0…`) 2개만 교체했다. 항목 이름·순서 48개 동일, 나머지 46개 항목은 압축된 원시 바이트까지 직전 후보와 같다(`unzip -t` CRC PASS, `.ps1` 없음, `.cmd` 단독 LF 0). ZIP 안 48개 파일 내용·파일명에서 지정 문자열 5종(ASCII·UTF-16LE·UTF-16BE) 0건.
  - 후보 ZIP은 작업 폴더 `dist/`(git 미추적)와 Windows 시험 PC의 임시 후보 폴더(%TEMP% 아래)에 같은 SHA-256으로 두었고, 그 폴더의 이전 후보는 이름 뒤에 `-2bab884a`를 붙여 남겼다.
- **SHA-256 (v1.0.3 후보 2차 패키지·변경 파일)**:

```
8fe75df2e415ebb9fc58e3b48101986fadf42190695f9f74be5b83c1fa26c20f JinGuKoreanPatch_v1.0.3.zip (후보 2차)
7511d49c84c4a22e7b3fefec7114b17869e2fb49c7a0fb0eb3c88b755fdcac4b BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll (변경 없음)
7c540fa0fd14ce6184f9f9963d20ee70b6359ddf5f83dd6f58fca9952685aad2 BepInEx/patchers/JinGuFontUnstripper.dll (재빌드)
9d6bb95806a4ef4dce3e1d9219be6a551080d234230c1b99cde163618297caad install.cmd
7d81d1678a2a52f6199f55844d1fd03098ce3488576e29630ea9cc138fdc4a6e uninstall.cmd (변경 없음)
71b7c0b9968a032246908820f2e4cb256c056660301a54f0d873ee5bf27faa2f README.md (변경 없음)
5bf2e2739c943a6b061a65eae356c3d78f6d8e3eb66b09dc4ae65384e531a02b tests/t5/run_t5.ps1
```

- **guide.png 오른쪽 위 안내 상자 잘림 조사(고치지 않음, 참고)**:
  - 화면(1920×1200, `guide.png`): 상자 왼쪽 바깥 테두리 x=1617(흰 테두리 1617–1623, 금색 선 1624–1627, 안쪽 1628~), 위 금색 선 y=7~10, 아래 금색 선 y=391~394. 오른쪽 테두리는 화면(1920) 밖이라 보이지 않는다. 글자는 9줄, 줄 간격 42px.
  - 번역문(`translations_exact.tsv:23505-23506`, `translations_by_id.tsv:23215`): 원문 71자 → 한국어 113자(1.59배). 이 패치 폰트(NotoSansKR-Medium)로 줄바꿈을 재현하면 글자 크기 ≈43px, 줄 폭 상한 503~512px(그래서 9줄, 가장 넓은 줄 502px), 글자 중심 x≈1888(각 줄 시작 위치 오차 ≤2.1px)로 맞는다. 상자 안쪽 폭 ≈520px(중심 1888 기준)이므로 오른쪽 안쪽 끝은 ≈2148 — **약 228px이 화면 밖**이다.
  - 플러그인: `JinGuKoreanPatch.cs`는 `Text.text`/`TMP_Text.text` 문자열 치환과 글꼴 교체(`EnsureUiFont`, TMP 폴백)만 한다. `RectTransform`·`fontSize`·정렬·`layout`·`sizeDelta`를 건드리는 코드는 없다 → 상자의 크기·위치는 게임이 정한다.
  - 번역 길이 영향: 랩 폭 상한(≈508px)이 고정이라 43px 기준 원문 71자(≈3,053px)도 같은 상한에 걸려 6~7줄이 된다 → 상자 폭은 원문에서도 같은 ≈520px, 가로 위치가 같다면 원문에서도 오른쪽이 ≈228px 잘렸을 것으로 계산된다. 번역 길이로 설명되는 것은 세로뿐(6~7줄 → 9줄, 약 84~126px 더 높음, 아래 끝 y≈401로 화면 안).
  - 결론(추정): 가로 잘림은 플러그인이나 번역 길이가 아니라 게임의 안내 상자 배치(중심이 화면 오른쪽 끝 x≈1888에 걸림)에서 온다. 다만 원문 언어로 같은 화면을 실행해 실측하지 않았고(게임 실행 금지), 원문 글꼴 메트릭·상자 프리팹 값도 확인하지 않았으므로 확정은 아니다.
  - **정정(v103b 실기)**: 위 '1920×1200 화면 밖 약 228px' 결론은 잘못이다. v103b 실기에서 게임 화면은 2560×1600이고(`full*.png` 2560×1600), `guide.png`(1920×1200)는 DPI 배율 때문에 실제 화면의 왼쪽 위 일부만 담은 캡처였다. 예전 측정값(상자 왼쪽 x=1617, 글자 중심 x≈1888) 기준으로 상자 오른쪽 끝은 약 2160으로 2560 안에 들어간다. 같은 안내 장면을 전체 화면으로 다시 캡처해 확인하지는 못했으므로 '알려진 문제'에서 제외하고 NOT_RUN으로 옮겼다.
- **문서-코드 충돌**:
  - ① 실기 증거의 PENDING("install.cmd:149–155 오류 분기와 newinstall.log/manifest.log 불일치 — 기록 성공인데 오류 출력 후 성공 종료") → **RESOLVED**(install.cmd 수정, T5 (a)·(e)·(g)·(v) 검사로 고정). ② 바로 아래 v1.0.3 1차 섹션의 'T5 21개 시나리오 196검사'는 그 라운드 기록이고 현재 시험은 22개 시나리오 211검사다(이 섹션에 기록). ③ 공개 v1.0.2 ZIP의 `JinGuFontUnstripper.dll`에 빌드기 PDB 경로가 남아 있는데 v1.0.2 섹션의 '빌드 프로젝트 경로 정규화'는 csproj만 정규화했고 산출 DLL의 디버그 경로는 그대로였다 → 공개 v1.0.2 ZIP 기준 **PENDING**(재패키징은 이번 범위 밖), v1.0.3 후보 2차 기준 **RESOLVED**. 그 밖의 새 충돌 없음.
- **NOT_RUN**: 실제 게임 실행·인게임 확인(게임 실행 금지, 다른 담당이 확인 중), T3·플러그인 DLL 재빌드(플러그인 소스 무변경), ACL 권한 거부 실패 주입(파일 읽기 전용만 시험), guide 안내 상자의 원문 언어 화면 실측, v1.0.2 공개 ZIP 재패키징, hyup-patcher와의 실제 동시 설치, push·태그·릴리스·병합.

# 금고군협전 한국어 패치 v1.0.3 (후보 ZIP, 2026-12-24)

- 기준 `feat/installer-prep` `5078e99`(v1.0.3 후보 ZIP 준비) 위의 로컬 작업. push·태그·게시·병합하지 않았다. 시작 시 작업 트리에 커밋하지 않은 변경은 없었다.
- **제거 안내 문구 정정(리뷰 잔여 지적)**: `uninstall.cmd`는 게임 폴더에 복사되지 않는다(`install.cmd:31`의 `PKG=%~dp0`는 압축을 푼 폴더이고, `install.cmd`가 복사하는 7개 경로에 `uninstall.cmd`는 없다). `uninstall.cmd:5-19`는 `%~dp0`를 쓰지 않고 `JINGU_GAME_DIR` 환경 변수 → 기본 Steam 경로(`C:\Program Files (x86)\Steam\steamapps\common\JinGu\JinGu`) → 없으면 `JinGu.exe`가 있는 폴더 경로 입력 순으로 게임 폴더를 찾는다. 그래서 `README.md:21`을 '압축을 푼 폴더의 `uninstall.cmd`를 실행'으로 고치고, `install.cmd`로 설치했든 압축 안의 파일을 게임 폴더에 직접 복사해 설치했든 압축을 푼 폴더에서 실행하며 `install.cmd`는 이 파일을 게임 폴더에 복사하지 않는다는 점을 명시했다. `install.cmd:189` 안내도 '이 install.cmd가 있는 폴더의 uninstall.cmd'로 명확히 했다. 설치·제거 동작과 `uninstall.cmd`는 바꾸지 않았다.
- **후보 ZIP**: `JinGuKoreanPatch_v1.0.3.zip` — 13,174,454 B, 48파일(공개 v1.0.2 ZIP과 같은 최상위 평면 구조), SHA-256 `2bab884aa62a6158b5633f2ba2a8dd994e316abafc5e331ef203821a0ff86c1d`. 직전 후보(`a8528852…`, 13,174,304 B)에서 `README.md`(`71b7c0b9…`)와 `install.cmd`(`4a5fee1a…`) 2개만 교체했고 추가·삭제 0, 나머지 46개는 직전 후보와 바이트 동일하다. v1.0.2 ZIP 대비로는 `BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll`(17,408 B, `7511d49c…`, 다시 빌드하지 않고 직전 후보의 DLL 그대로), `install.cmd`, `uninstall.cmd`(`7d81d167…`), `README.md` 4개만 다르다. `.cmd`는 CRLF 유지(단독 LF 0, BOM 없음), ZIP에 `.ps1` 파일 없음(48개 entries 검사).
- **검증 (Windows 시험 PC headless, 창 없이, 가짜 게임 폴더만 사용, 실제 게임·GPU·학습 프로세스 무접촉)**:
  - `tests/t5/run_t5.ps1`(`-RepoRoot` 작업 트리 사본, `-ReleaseZip` 공개 v1.0.2 ZIP 사본): `T5 RESULT: PASS` **21개 시나리오 196검사 0실패**(exit 0).
  - 후보 ZIP 검증: `unzip -t` CRC PASS, 48개 entries. 직전 후보 ZIP과 비교해 내용이 바뀐 항목은 `README.md`·`install.cmd`뿐이고 나머지 46개(TSV 2종·폰트·런타임·DLL 포함)는 바이트 동일. ZIP 안 `JinGuKoreanPatch.dll` SHA-256 `7511d49c…`(17,408 B) 유지, ZIP 안 `install.cmd` CRLF 191줄·단독 LF 0, `README.md`·`install.cmd` 해시가 작업 트리와 일치.
  - 후보 ZIP은 작업 폴더 `dist/`(git 미추적)와 Windows 시험 PC의 임시 후보 폴더(%TEMP% 아래)에 같은 SHA-256으로 두었다(양쪽 해시 `2bab884a…` 일치, 같은 폴더의 다른 후보 ZIP `ReXiuxianKoreanPatch_v1.1.3.zip`은 무변경 `88f7f579…`).
  - 이전 라운드(5078e99)에서 플러그인 빌드 경고 0/오류 0, T3 PASS, T5 196검사 PASS, ZIP 설치→제거 왕복 PASS를 확인했다. 이번 라운드는 README·install.cmd 문구와 ZIP만 바꿨고 플러그인 소스·`uninstall.cmd`는 그대로라 T3·플러그인 재빌드는 다시 돌리지 않았다.
- **SHA-256 (v1.0.3 후보 패키지·변경 파일)**:

```
2bab884aa62a6158b5633f2ba2a8dd994e316abafc5e331ef203821a0ff86c1d JinGuKoreanPatch_v1.0.3.zip (후보)
7511d49c84c4a22e7b3fefec7114b17869e2fb49c7a0fb0eb3c88b755fdcac4b BepInEx/plugins/JinGuKoreanPatch/JinGuKoreanPatch.dll (v1.0.3 빌드)
4a5fee1a54e53b62490a480a3d5f1fee59efad6d65cc3f69718466aac212c324 install.cmd
7d81d1678a2a52f6199f55844d1fd03098ce3488576e29630ea9cc138fdc4a6e uninstall.cmd
71b7c0b9968a032246908820f2e4cb256c056660301a54f0d873ee5bf27faa2f README.md
1cbc1fffac525cb7f04891b10a34729733160229a272528c0e8cc26a3cc2f2c5 src/JinGuKoreanPatch/JinGuKoreanPatch.cs
```

- **문서-코드 충돌**: ① README 26행 '보관본은 JinGuPatchState에 남겨 둡니다'가 `PRE_LOADER=1` 복원 성공 시 `uninstall.cmd`가 `JinGuPatchState`를 지우는 동작과 달랐다 → **RESOLVED**(README를 두 경우로 분리). ② README 21행 '게임 폴더의 `uninstall.cmd`를 실행'이 `install.cmd`가 `uninstall.cmd`를 게임 폴더에 복사하지 않는 실제 동작과 달랐고, `install.cmd:189`의 '이 폴더'도 어느 폴더인지 모호했다 → **RESOLVED**(압축을 푼 폴더=`install.cmd`가 있는 폴더 기준으로 문구 정정, `uninstall.cmd:5-19`의 게임 경로 탐색 방식 명시). 그 밖의 새 충돌 없음.
- **NOT_RUN**: 실제 게임 실행·인게임 확인(게임/Steam/창 미사용), T3·플러그인 재빌드(플러그인 소스·DLL 무변경), 권한 거부(ACL) 실패 주입, hyup-patcher와의 실제 동시 설치, 후보 ZIP의 공개·태그·릴리스·병합.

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

## feat/installer-prep (T3·T5·T6, 2026-12-23, 리뷰 반영 2차·3차 2026-12-24)

- **T3**: `JinGuKoreanPatch.cs` 등록 루프를 `HarmonyBootstrap.Register`로 분리해 `GetCustomAttribute<HarmonyPatch>()` 조회를 클래스별 try 안으로 옮겼다. 게임에서 사라진 대상 타입을 가리키는 패치 클래스 1개만 건너뛰고 나머지는 등록하며, 건너뛴 개수를 로그로 남긴다. 테스트에서 내부 타입에 접근하도록 `AssemblyInfo.cs`(`InternalsVisibleTo("JinGuKoreanPatch.Tests")`) 추가.
- **T5 (리뷰 반영)**:
  - 상태 폴더를 `JinGuPatchState`로 분리했다(공용 설치기 hyup-patcher가 쓰는 `HyupPatch`는 만들지도 읽지도 않는다). 이전 이름은 게시된 적이 없어 마이그레이션 코드는 없다.
  - `install.cmd`는 설치기가 쓰는 7개 경로만 기록하고, 한패 소유 경로 2개(`BepInEx\plugins\JinGuKoreanPatch`, `BepInEx\patchers\JinGuFontUnstripper.dll`)는 언제나 `created`/`created_tree`로만 기록한다(기존 v1.0.2 파일이 있어도 백업·복원 대상이 아니다).
  - `uninstall.cmd`는 **적용 전에 기록 전체를 검사**한다. 고정 경로 목록에 없는 경로, 빈 경로, 모르는 줄, 첫 줄(`JINGU-PATCH-INSTALL`)이 없는 기록(헤더는 첫 줄에서만 인정한다), 실제로 읽은 줄이 하나도 없는 기록(빈 파일·읽기 불가), 되돌릴 작업 줄(`created`/`created_tree`/`restore`/`merged_tree`)이 하나도 없는 기록(헤더와 버전 줄까지만 남고 잘린 기록 — 보관본을 지우지 않고 exit 1로 중단한다), 보관본이 사라진 줄, 보관본 경로가 `JinGuPatchState\backup` 밖이거나 `..`/드라이브·슬래시를 포함한 줄, 보관본의 파일·폴더 종류가 기록(`restore`=파일, `merged_tree`=폴더)과 다른 줄 중 하나라도 있으면 아무 파일도 지우지 않고 exit 1로 중단한다(`%GAME_DIR%\`로 확장되는 빈 경로 사고를 막는다).
  - 한패 소유 경로 2개는 기록 검사를 통과하면 기록에 있든 없든 항상 지운다(제거 후 옛 한패가 되살아나지 않는다).
  - 공용 로더 판정은 `doorstop_config.ini` 하나로 하지 않고 **`winhttp.dll`과 `BepInEx\core`가 함께 설치 전부터 있었는지**(둘 다 `restore`/`merged_tree`로 기록됐는지)로 한다. 판정되면 기록대로 복원한다.
  - 설치기가 만든 로더이고 제거 직후 `BepInEx\plugins`·`BepInEx\patchers`에 다른 모드 파일이 남아 있으면(설치 전부터 있었거나 설치 뒤에 넣었거나) 로더를 건드리지 않고 안내하며 보관본을 남긴다.
  - `restore` 기록은 되돌릴 자리에 파일이 없어도 보관본에서 복원한다. `merged_tree` 기록은 기존 폴더를 `rmdir`한 뒤 폴더가 남아 있으면(게임이 폴더 안 파일을 잡고 있어 지우지 못했으면) 옛 파일과 새 파일이 섞인 로더를 남기지 않으려고 `xcopy`를 하지 않고 `RC=1`로 멈춘다. 복원·삭제가 하나라도 실패하면 그 지점에서 되돌리기를 멈추고(`RC=1`), 이미 되돌린 항목만 남긴 채 공용 로더와 `JinGuPatchState`를 지우지 않고 보관본 위치·수동 복원 안내를 출력한 뒤 exit 1로 끝난다. 게임을 닫고 다시 실행하면 남은 복원을 이어서 한다.
- **T6 (코드 변경 없음, 계기 전수 확인)**: `Assembly-CSharp.dll` 전수 조사(Mono.Cecil, 2026-12-23).
  - `LanguageUtils::GetStr(String)` 호출부 **196곳**, `LanguageUtils::GetStr(Int32, String)` 호출부는 **1곳**뿐이며 그 1곳은 `GetStr(String)` 내부다. IL: `IL_0014 ldarg.0 / IL_0015 callvirt Object::GetHashCode() / IL_001a ldarg.0 / IL_001b call GetStr(Int32,String)` — **id 인자를 원문 문자열의 런타임 해시로 계산해 넘긴다**.
  - 따라서 `GetStr(Int32,String)` 호출부 중 ID와 문자열이 모두 상수인 곳은 **0곳**(일치 0 / 불일치 0, 상수 쌍 없음). ID는 원문의 해시이므로 원문이 바뀌면 ID도 바뀌고, 옛 번역이 매칭되려면 해시 충돌이 필요하다 → 리뷰 지적 시나리오 불가, T6 불필요.
  - 교차 확인: dev가 구운 `DBLoad.Language::Init()` 28,489행의 `m_id`는 간체 원문의 .NET Framework 해시와 일치(`交谈`→`-492000446`, 중복 트리플 9건도 각 쌍의 한쪽 id와 일치). 게임 내 동작(한국어 출력)과 일치하므로 런타임 해시 = 구운 id.
- **검증** (Windows 시험 PC headless, 창 없이, 게임 미실행):
  - 4차 라운드(2026-12-24, 리드 재리뷰 2건): ① 기록이 헤더·버전 줄까지만 남고 잘린 경우를 사전 검사에서 잡는다(`WORK_LINES`로 `created`/`created_tree`/`restore`/`merged_tree` 줄을 세고 0이면 `:abort_no_tasks`로 무삭제·exit 1, 헤더는 첫 줄에서만 인정한다) ② `merged_tree` 복원은 `rmdir` 뒤 폴더가 남아 있으면 오류 안내·`RC=1`·보관본 유지로 멈춘다(잠긴 파일 때문에 `xcopy`가 성공해 섞인 로더가 남던 문제). 시나리오 (t)·(u)를 더했고 **고치기 전 스크립트에서 (t) 6검사·(u) 5검사가 실패**하는 것을 먼저 확인한 뒤 수정해 전부 통과했다.
  - 4차 라운드 결과: `T5 RESULT: PASS` **21개 시나리오 196검사 0실패**(수정 전 같은 시험: 185검사 통과·11검사 실패). 플러그인 소스는 바뀌지 않아 T3는 재실행하지 않았다(아래 T3 항목은 2차 라운드 결과).
  - 3차 라운드(2026-12-24): `tests/t5/run_t5.ps1` 직접 실행 → `T5 RESULT: PASS`(19개 시나리오 175검사 0실패).
  - T3 PASS(2차): 대상 타입 소실 시 skip=1·나머지 훅 등록, v1.0.2 방식 루프 재생은 등록 0건으로 중단(수정 전 실패 재현).
  - T5 PASS **21개 시나리오 196검사 0실패**(4차 기준, 가짜 게임 폴더만 사용, 진짜 게임 폴더 무접촉): (a) BepInEx 없음, (b) 다른 모드+사용자 BepInEx, (c) 사용자 doorstop(+인용부호 경로), (d) v1.0.2 설치본(기록 없음, 다른 모드 추가) → **우리 파일 0개·공용 로더 유지**, (e) 다른 모드가 있는 폴더에 재설치 후 제거 → 우리 파일 0개·다른 모드 보존·**로더 유지**(설치 전 로더 없음+남은 모드), (f) `HyupPatch` 폴더 동시 존재(설치·제거 후 그 폴더 무변화), (g) v1.0.2 위에 설치 후 제거(우리 파일 0개·로더 v1.0.2 복원·다른 모드 보존), (h) 설치 후 다른 모드 추가 뒤 제거(새 모드 보존·로더 무변화·안내), (i) 빈 경로 기록 → 무변화·exit 1, (j) 목록 밖 경로(`created|JinGu.exe`, `created_tree|JinGu_Data`) → 무변화·exit 1, (k) 보관본 누락 → 무변화·exit 1, (l) **수정 전** `uninstall.cmd`(픽스처, 23e26fb 원본)에 같은 빈 경로 기록 → 가짜 게임 폴더의 `JinGu.exe`까지 실제로 삭제됨(P0 재현), (m) 정상 제거 뒤 **재제거**(기록 없음 안내·exit 0·폴더 무변화), (n) **복원 대상이 사라진 뒤 제거**(doorstop을 지운 뒤 제거 → 보관본에서 복원), (o) **파일 잠금으로 복원 실패**(exit 1·`JinGuPatchState`·보관본 유지·안내·이후 단계 중단, 잠금 해제 후 재실행하면 완전 복원), (p) **빈 기록**(exit 1·무변화), (q) **잘못된 보관본 경로 3종**(`..` 이탈·절대 경로·파일/폴더 종류 불일치 → exit 1·무변화), (r) **doorstop만 있던 폴더에 설치 뒤 다른 모드 추가** → 로더 유지·새 모드 보존(수정 전 코드는 이 로더를 지웠다), (s) **기록에 없는 우리 소유 2경로**(기록 검사 통과 뒤 기록에 없어도 삭제 → 설치 전 상태 복귀), (t) **헤더·버전 줄만 남은 잘린 기록 + 보관본 존재** → 무변화·보관본 유지·exit 1, (u) **보관본에 없는 DLL을 잠근 상태로 제거** → `merged_tree` 복원이 실패로 멈춤(exit 1·`JinGuPatchState`·보관본 유지·안내), 잠금을 푼 뒤 재실행하면 설치 전 상태로 완전 복귀.
  - 플러그인 Release 빌드(2차, Roslyn csc + 게임 참조 어셈블리): **경고 0 / 오류 0**, `JinGuKoreanPatch.dll` 17,408 바이트(3차 라운드에서는 재빌드하지 않았다).
- **NOT_RUN**: 실제 게임 실행·인게임 확인(게임/Steam 프로세스 무접촉), 권한 거부(ACL) 실패 주입(파일 잠금만 시험), v1.0.2 ZIP 재패키징, hyup-patcher와의 실제 동시 설치, T3 재실행(플러그인 소스 무변경).

## SHA-256 (feat/installer-prep 변경 파일, 작업 트리 기준)

```
0207e8552ee6f02b29aaaa2e82c52f6a55849c403121347f77e0574a1b1c1849 install.cmd
7d81d1678a2a52f6199f55844d1fd03098ce3488576e29630ea9cc138fdc4a6e uninstall.cmd
b5d01b5d89495741ad879ddcad2e8dbdf50c77fd979bbc53ec3011af7feb8082 README.md
21fb0e1b28efd5715c86319b9591d1e06e4235eaf3c5d070f5942e22c0d348d6 src/JinGuKoreanPatch/JinGuKoreanPatch.cs
964a2a3d769108af9403c7f883d56e83bcae0c4a2b7c333957e2f2307220a2b2 src/JinGuKoreanPatch/AssemblyInfo.cs
ff88ceda320cd768bf134946964dafbbe21f99cd9de2cc27bd3dbb2c85a3aa90 tests/build-plugin.ps1
4026084af8fa76721e283ea68f25556c1f6c7df8ce3ecee0281266164b43dc93 tests/run-windows-tests.ps1
71390aa5708c24e881f5f24a51ffa13abc1a7bfe23ffe903e995e9664af02c0d tests/t3/MissingTarget_absent.cs
1206ec6ef3063f2858bc489990e9d3afa43dd4b0abc6b1714607145f62ff7cf5 tests/t3/MissingTarget_present.cs
331aa30075916fa3eedbaad9cc909a9cccbbae496a028ef65b9d001aca231437 tests/t3/StableTarget.cs
2f2085434e4fb645845c1f58b31f057bf5926c7c34882e3e6edf443a770da98f tests/t3/Tests.cs
cb88c2aeffbd0c4f22aae97c963af64f7f75174e9a3a3569a9b2ce855c1d3729 tests/t3/run_t3.ps1
f27845c3cd5c4d4da5f37dd2187c85b4f33a7d5978c35c53edbae6f8e2fd8956 tests/t5/run_t5.ps1
ed852837d079ebed8d0cb82a099352d4ed45e3989a75079cd3ee6d212764a981 tests/t5/fixtures/uninstall-prefix.cmd
```
