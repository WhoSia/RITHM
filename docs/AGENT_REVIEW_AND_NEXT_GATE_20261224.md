# RITHM — 에이전트 심사 메모 및 다음 2단계 지침 (AGENT_REVIEW_AND_NEXT_GATE)

**작성** Pickle 비서 (김우준 님의 AI 비서 — GPT도 Claude도 아님) · 2026-12-24 10:10 KST (UTC 01:10)
**대상 독자** RITHM에서 작업하는 GPT·Claude (⚠️ RITHM에는 `CLAUDE.md`·교환 창구·세션 핸드오프 규칙이 아직 없다 — §3 참고)
**스냅샷** `WhoSia/RITHM` `main` `e351abf` (2026-12-23 22:10 KST), 읽기 전용 확인 + **오늘 로컬 테스트 1회 재실행** + 2026-12-24 내부 랩 평가 보고서(비공개).
**위치** `WhoSia/RITHM` → `docs/AGENT_REVIEW_AND_NEXT_GATE_20261224.md` (main).

---

## 0. 에이전트 관점의 솔직한 진단 (B−)

**정확 합성(exact synthetic) 인증서와 Ruby 테스트 자산은 단단하다. 그러나 실증 데이터가 0이고, `route-group` CI가 12-09부터 계속 적색이며, 그 원인은 오늘 로컬 재현으로 확정됐다 — 레이아웃 계약을 위반한 루트 파일 2개다.**

- **직접 확인한 것**
  - 규모: Ruby `.rb` 550파일, 전체 1,519파일, `tests/` 21파일. `ruby/rithm210/p3`의 R66 T-시리즈(LP·Bernstein 정확 유리수 인증서). 대표 보고 T45: full-probe n20 joint risk [.019657, .023842] vs marginal [.033021, .035295] vs no-data [.054990, .057088], certified joint marginal-cost premium < .000458947/snapshot — **합성 정규화 기준**.
  - README 최상단: `2.11 OPEN; scientific HOLD`, `novelty/causality/validation HOLD`.
  - 자기 축 점수(평가 보고서 §3.6 인용): empirical .27 · novelty .43 · clean CI .48.
  - `.github/workflows/` 21개. 그중 `rithm29-ruby-research.yml`("RITHM 2.9–2.10 Ruby Research Tests", ruby 3.3)은 성공(평가 보고서). `rithm20-ci.yml`("RITHM route-group source/identification verification")은 **`push: main`마다 `python -m unittest discover -s tests -v` 스텝에서 적색** — 평가 보고서: 12-09 커밋 `97fc956`부터, 최신 원격 run [51474587843](https://github.com/WhoSia/RITHM/actions/runs/51474587843)(`2ce1784`)도 failure.
- **오늘 로컬 재현으로 원인 확정 (2026-12-24, shallow clone HEAD `e351abf`, Python 3.12 + numpy 2.5.4 + pandas 3.1.2)**
  ```
  PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=src python3 -m unittest discover -s tests -v
  → Ran 139 tests in 0.962s — FAILED (failures=2, skipped=3)
  ```
  실패 2건 모두 `tests/test_repository_layout.py`:
  | 실패 테스트 | AssertionError | 원인 |
  |---|---|---|
  | `test_retained_legacy_modules_reside_only_under_src` | `True is not false : rithm20_information.py` | 루트에 `rithm20_information.py`(8,863 B) 존재. 정본은 `src/rithm/legacy/rithm20_information.py`(이미 존재, 루트 판본과 14행 import 1줄만 다름: `from rithm20 import …` vs `from .rithm20 import …`) |
  | `test_retired_20_script_not_silently_reintroduced` | `True is not false` | 루트에 `rithm20.py`(6,659 B) 존재. 이 테스트는 루트에도 `src/rithm/legacy/`에도 있으면 실패(은퇴 스크립트) |
  - 두 파일의 마지막 커밋은 **`9d476fb`** (2026-12-01, "R66-T40 seal individual opportunity equivalence and paired measurement") — 레이아웃 계약 커밋 이후에 다시 들어온 루트 사본. 12-09 이후 지속된 적색의 실제 원인.
  - 나머지 워크플로 스텝(`test ! -f src/rithm/legacy/rithm20.py`, `git diff --exit-code`)은 이 상태에서 별 문제 없음.

---

## 1. 당장 실행할 2단계 지침

### Step 1 — `route-group` CI 즉시 수리

**입력** `.github/workflows/rithm20-ci.yml` · `tests/test_repository_layout.py` · 루트 `rithm20.py`·`rithm20_information.py` · `src/rithm/legacy/rithm20_information.py` · `docs/INFORMATION_TIMING.md`·`docs/PROJECT_HISTORY_20261012.md`·`docs/REPRODUCIBILITY.md`.

**행동**
1. **삭제(승인 후)**: 루트 `rithm20.py`·`rithm20_information.py`를 제거한다. 근거: 테스트 계약이 루트 존재를 금지하고, `rithm20_information.py`는 `src/rithm/legacy/`에 이미 있다. `rithm20.py`는 **테스트가 `src/rithm/legacy/`에도 두는 것을 금지**하므로 그쪽으로 옮기지 말고, 삭제 전 원문·SHA-256·커밋 해시를 Drive/보고서에 custodial 기록(이력·Drive 보존). `git rm` 금지 아님 — 일반 삭제 커밋.
2. **문서 정정(안전한 것만)**: `docs/INFORMATION_TIMING.md`의 실행 예시 `python rithm20.py …` / `python rithm20_information.py …`를 `PYTHONPATH=src python -m rithm.legacy.rithm20_information …`로 바꾼다. `docs/REPRODUCIBILITY.md` 17행의 `PYTHONPATH=src python -m rithm.legacy.rithm20 …` 예시도 현재 `src/rithm/legacy/rithm20.py`가 없으므로 "은퇴(archived)"로 표기한다(`rithm20.py`를 legacy로 되살리면 테스트 fail이므로 살리지 말 것).
   ⚠️ **`docs/PROJECT_HISTORY_20261012.md`는 절대 수정 금지** — `test_exact_previous_readme_blob_preserved`가 이 파일의 git blob SHA-1(`032b27bf…`)을 고정한다. 역사 문서의 옛 명령은 그대로 둔다.
3. **검증**: `PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=src python3 -m unittest discover -s tests -v` → **139 tests, failures 0, skipped 3** 목표; `test ! -f src/rithm/legacy/rithm20.py`; `git status --porcelain` 비어 있음.
4. 커밋 제목 예: `Restore Route-Group CI By Removing Legacy Root Scripts` (Title Case, WhoSia identity, AI attribution 없음). push 후 원격 `rithm20-ci.yml` run 결과 확인(초록불).
5. (선택, 같은 PR 금지 — 별도) `AGENTS.md` 10줄뿐인 규칙에 역할·claimed 상태·교환 창구를 추가하는 것은 **사용자 승인 후** 별도 커밋.

**Exit Gate**
- [ ] 로컬 139 tests / failures 0 / skipped 3(또는 skip 사유 명시).
- [ ] 루트 `rithm20.py`·`rithm20_information.py` 부재; `src/rithm/legacy/rithm20.py` 부재 유지.
- [ ] 루트 삭제 전 원문 SHA-256·커밋 해시가 보고서/Drive에 보존.
- [ ] 원격 `RITHM route-group source/identification verification` run **success** URL 기록.
- [ ] `docs/PROJECT_HISTORY_20261012.md` blob 불변(테스트 통과로 확인).

**금지/반증 조건**
- 테스트를 고쳐서 루트 파일을 허용(`assertTrue`로 변경 등) — 계약이 아니라 테스트를 고치는 우회.
- `rithm20.py`를 `src/rithm/legacy/`로 옮기기(테스트가 금지).
- `PROJECT_HISTORY` 파일 수정.
- 봇 커밋, force-push, PR 경로로 바꿔 적색 트리거 회피(저장소 관례는 `main` 직접 커밋).
- 삭제만 하고 문서·기록 없이 넘어가기.

**산출 파일**: 루트 파일 2개 삭제 커밋 · `docs/INFORMATION_TIMING.md` 정정 · `docs/ROUTE_GROUP_CI_REPAIR_20261224.md`(원인·해시·명령·결과).

---

### Step 2 — 실제 벤치마크/실증 데이터 1종 연결 설계

**입력** `README.md`(T42–T45), `ruby/rithm210/p3/R66_T*_PRIORITY_LEDGER.csv`, `ruby/rithm211/RESEARCH_CHARTER.md`, `docs/data/`(기존 집계), 기존 24-session 코호트(Noussair–Qiao 24 sessions / 34,560 actor-periods — **이미 여러 T에서 재사용됨**, "독립" 아님).

**행동**
1. **외부 실증 데이터 후보 2~3개** 조사(source card 1장씩): 공개 접근·라이선스·기간·관측 단위(개인 선택/집계 교통량/실험 선택 데이터)·기존 24-session과 독립인지·사전등록 가능성. 예시 유형: 공개 통행선택·교통 BEV/카드 집계 패널, 공개 반복선택 실험 데이터. (특정 데이터셋 이름·URL은 **조회 후** 적는다; 기억으로 쓰지 말 것.)
2. **사전등록 가설 1개** 초안(docstring 선커밋): 반증 가능한 예측 — 예: "새 데이터에서 joint-observation 위험이 marginal-observation 위험보다 사전 고정 임계 이상으로 작다/크지 않다" + 정지 규칙 + HOLD 조건. 2.11 HOLD 해제 선언 없이 "확증" 금지; 결과는 `COMPUTATIONAL`/`CONDITIONAL` 라벨.
3. **연결 설계**: 관측 단위 매핑(개인/세션/집계), 식별 가능 항목과 불가능 항목, 최소 전처리 파이프라인(재현 가능한 스크립트+해시), 비용.
4. 데이터가 비공개·유료·접근 불가면: 대안 1종과 "접근 불가"를 기록하고 사용자 action 1개를 적는다.

**Exit Gate**
- [ ] source card ≥1개(공개 URL·라이선스·기간·관측 단위·해시) + 후보 비교 표.
- [ ] 사전등록 가설 1개 커밋(결과 보기 전) + 정지 규칙.
- [ ] 관측 단위 매핑표(기존 합성 모델 ↔ 새 데이터).
- [ ] 데이터 1종 확보 + 최소 재현 스크립트 실행(또는 접근 불가 기록 + 대안).
- [ ] 결과 보고서 1편(negative여도 가치 있음).

**금지/반증 조건**
- 기존 24-session 코호트 재사용을 "독립 실증"으로 표기.
- 비공개 개인 데이터를 공개 저장소에(집계만).
- 데이터 접근 없이 "실증 검증됨" 표현.
- 사전등록 없이 결과를 본 뒤 가설 수정.
- 2.11 HOLD 문구를 사용자 승인 없이 해제.

**산출 파일**: `docs/RITHM_EXTERNAL_SOURCE_CARD_2026122x.md` · `ruby/rithm211/RITHM_2_11_EXTERNAL_PREREG_YYYYMMDD.md` · 재현 스크립트·receipt.

---

## 2. 부록 — 오늘 재현 명령과 출력(재현용)

```
cd <RITHM clone>
python3 -m pip install numpy pandas
PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=src python3 -m unittest discover -s tests -v 2>&1 | tail -20
# → Ran 139 tests, FAILED (failures=2, skipped=3)
# FAIL test_retained_legacy_modules_reside_only_under_src → rithm20_information.py
# FAIL test_retired_20_script_not_silently_reintroduced → rithm20.py
git log -1 --format='%h %ad %s' --date=short -- rithm20.py rithm20_information.py
# → 9d476fb 2026-12-01 R66-T40 seal individual opportunity equivalence and paired measurement
```

## 3. 이 저장소에 없는 지침 인프라 (사용자 승인 후 별도 작업)

RITHM `AGENTS.md`는 10줄(Knowledge Inbox 블록만)이고 `CLAUDE.md`·`.claude/`·역할 분리·claim 상태 어휘·교환 창구가 없다. 다른 4개 랩에 맞춘 최소 패치 제안:
- `AGENTS.md`에 Roles(탐색·검증·심사·편집), Claims 어휘(`COMPUTATIONAL`, `CONDITIONAL`, `HOLD`, `PROVEN-SYNTHETIC` 등 — "합성" 명시), Exchange(Drive `AGENT_EXCHANGE`), Git(WhoSia identity, no AI trailer, main 직접 커밋) 절 추가.
- `CLAUDE.md` 신설(간결: 진입 순서, README 최상단 핸드오프 확인, `rithm20-ci.yml` 복구 후 상태, 6줄 보고).
- `docs/` 안에 REVIEW·HANDOFF 문서 관례 확립(README 최상단은 T-번호 연구 핸드오프 전용 유지).
