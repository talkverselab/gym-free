# HANDOFF — Gym Free 그림·애니메이션 파이프라인 (2026-10-02, 10-10 갱신)

## 0. 2026-10-10 갱신 (아래 1~3절보다 우선)
- **Grok 29~32차 반영 완료**(Grok 커밋 dab1849·4c344f8·af72056·b91ce91, 51종목): 35종목·68프레임 채택, 16종목 기존 유지.
  판정·채택 목록은 `docs/grok-prompt-round33.md` 머리말과 `build/grok29_32_accept.txt`. 커밋 `ff42c08`.
- **푸시 완료**(9924ac2·d6af720·ff42c08·8b837c9), **애니메이션 팩 rev 19 게시**(Kling 7차 5종목 + 이번 35종목).
- **CI 테스트 수정**(`8b837c9`): `exercise_illustration_test`의 원화/애니 수정 시각 비교가 checkout 순서 때문에 무작위로 실패했다(run 74). 30초 여유를 둠.
- **다음 할 일**: ① Grok 33차 전송(`docs/grok-prompt-round33.md`, 19종목) ② 반영한 35종목으로 리뷰 게이트 → Kling(팩 10-30 만료)
  ③ 헬스기구 ~40종목 게이트.
- **맥 gh 계정**: talkverselab·gpyungbusan 둘 다 로그인돼 있고 다른 세션이 활성 계정을 gpyungbusan 으로 바꿔 둘 때가 있다.
  전역 전환 대신 명령마다 `GH_TOKEN=$(gh auth token --user talkverselab) git push …`(publish_anims.py·gh release 도 같은 방식).
- **맥 Flutter 3.47.6**(Homebrew, 프로젝트 고정 3.41.7 아님): `flutter analyze` 는 되지만 `flutter test` 는 objective_c 훅 컴파일
  (`dartaotruntime`)이 시작하자마자 멈춘다(샌드박스 밖에서도). 테스트·APK 는 CI(또는 노트북)로 확인. 디스크 여유 ≈48GB.

이 문서는 세션(노트북 ↔ 맥미니)을 옮겨 다니며 이어서 작업하기 위한 인수인계 메모다.
배경 지식은 `CLAUDE.md`(「부드러운 재생 2 — AI 영상」 절)와 `docs/grok-prompt-round29.md` 머리말에 있다.

## 1. 지금 상태

| 항목 | 값 |
|---|---|
| 카탈로그 | 172종목, **전부 원화 있음**(일립티컬·스텝 머신은 25차에서 들어옴) |
| AI(Kling) 애니메이션 | **73종목**(`art/anim/<id>/ai.json`), 나머지 99종목은 광학 흐름 |
| 애니메이션 팩 | 게시된 rev **18**. 로컬 커밋 `9924ac2`(밴드 스쿼트·밴드 컬·해머 컬·바이시클 홀드·밴드 레터럴 레이즈 5종목)는 **아직 게시·푸시 안 됨** → rev 19 예정 |
| APK | 빌드 **54** 릴리스 업로드 완료(폰 미연결이라 adb 설치는 안 함). 다음 빌드 번호 55 |
| 테스트 | `flutter analyze` 클린, 테스트 94건 통과(빌드 54 기준) |
| Kling 유닛 | talkverse.lab 키 **975.6**(1,000유닛 팩, 2026-09-30 구매, **10-30 만료**, 한자 프로젝트와 공용 — gym-free 몫 450~530) + jhaha84 키 2.8 |
| Grok | 29~32차 프롬프트(`docs/grok-prompt-round29~32.md`, 49종목) 전송 대기. **커밋 `b91ce91` 미확인** |

## 2. 막혀 있는 것 (맥미니 세션 기준)

- 맥의 `gh`가 **`gpyungbusan` 계정**으로 로그인돼 있어 private 저장소(`talkverselab/gym-free`, Grok 저장소 `talkverselab/yonder-pilot-lagoon-lark`)를 못 읽고, `git push`도 "Repository not found". **`talkverselab` 계정으로 바꿔야 한다**:
  - 노트북 PowerShell(직접 연 창)에서 `gh auth token | ssh talkverse@100.73.137.80 "gh auth login --with-token; gh auth setup-git; gh auth status"`
  - 또는 맥에서 `gh auth login -h github.com -p https -w` 후 `gh auth switch -u talkverselab`.
- 노트북·PC에 SSH로 들어가서 `gh`/`git`을 쓰는 건 **안 된다**(Windows 자격 증명 저장소가 SSH 세션에서 안 열림 → "token invalid").
- 맥 디스크 여유 ≈5GB → Flutter·Android SDK 설치 불가. **APK 빌드는 노트북에서만**(또는 `RELEASE_TOKEN` 시크릿을 넣어 CI가 올리게).

## 3. 다음 할 일 (순서대로)

1. **푸시 + 팩 게시**: `git push origin main` → `python tools/art/publish_anims.py`(rev 19). 썸네일은 안 바뀌었으니 APK 재빌드 불필요.
2. **Grok 커밋 `b91ce91` 확인**: `CLAUDE.md`·메모리의 재개 절차대로 — 프레임 내려받기(`build/grok<N>/`) → 정리된 프레임으로 큰 시트(3종목/장) → 기존 원화와 프레임 단위 비교 → 나은 프레임만 `art/plates/`에 복사 → `thumbs.py`·`interpolate.py --force` → 테스트 → 팩 게시 → 커밋·푸시 → **썸네일이 바뀌면 노트북에서 APK 빌드·업로드**.
3. **리뷰 게이트**: 반영한 종목으로 `build/kling-review<N>/{a,b}/`에 시트·`motions.txt`·`ids.txt`를 만들고 Opus 에이전트 2개에 검토시킴(5개 체크, `PASS/FAIL/SUMMARY` 형식). 통과율 25~30%.
4. **Kling**: 통과 종목만 `APIS_DIR=~/apis-tools ~/.venvs/gymart/bin/python tools/art/ai_animate.py --backend kling --install <ids>`(맥) / 노트북은 `python tools/art/ai_animate.py …`(키는 `OneDrive\APIs\_KEYS_paid.env`). 배치 전 잔여 유닛 실측, 2종목씩 백그라운드. `review_sheet.py <ids>`로 클립 검토, 이상한 쌍은 `rejected/`로 옮기고 재실행(두 번 실패 → `ai.json` 삭제 + `interpolate.py --force`). 게시 → 커밋.
5. 탈락분은 다음 Grok 라운드 문서(33차~)로.
6. 헬스기구 ~40종목(아직 게이트 안 돌림)도 같은 순서로. 팩 만료(10-30) 전에 쓸 수 있는 만큼.

## 4. 기계별 준비 상태

| | 노트북(Windows) | 맥미니 |
|---|---|---|
| repo | `C:\Users\Johnjeon\gym-free` | `~/gym-free` |
| Python(cv2·numpy·PIL·requests) | 시스템 `python` | `~/.venvs/gymart/bin/python` |
| Kling 키 | `OneDrive\APIs\_KEYS_paid.env` | `~/apis-tools/_KEYS_paid.env` → `APIS_DIR=~/apis-tools` |
| gh(talkverselab) | 대화형 창에서만 OK | **계정 교체 필요**(위 2절) |
| Flutter/APK | OK | 불가(디스크) |
| adb | `C:\Users\Johnjeon\AppData\Local\Android\Sdk\platform-tools\adb.exe` | — |

## 5. 결정 사항 (바꾸지 말 것)
- 머슬업은 원화 2장으로 확정, 매달리기(dead_hang)는 정지 종목이라 광학 흐름 유지.
- 출시 후 업그레이드(유료 유닛 아까움): 옛 빨간 선이 남은 초기 17종목 재생성, 한다리 브릿지 ③, 이동 작은 기구 종목의 광학 흐름 유지 여부.
- Kling 전에는 반드시 리뷰 에이전트 게이트. 시크릿 값은 어디에도 적지 않는다.
