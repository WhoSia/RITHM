# Route-group CI repair — removing legacy root RITHM-2.0 scripts (2026-12-25)

Snapshot `WhoSia/RITHM` `main` `81860f4a974c44d673d6091c7a3238f6cf9f1685`.

## Failure (existing before this repair)
Workflow `RITHM route-group source/identification verification` (`rithm20-ci.yml`) failed on
run 51616214426 (`81860f4`, 2026-12-24) and on runs back to 2026-12-09 in
`python -m unittest discover -s tests -v`:

- `tests/test_repository_layout.py::test_retained_legacy_modules_reside_only_under_src`
  (`AssertionError: True is not false : rithm20_information.py`)
- `tests/test_repository_layout.py::test_retired_20_script_not_silently_reintroduced`
  (`AssertionError: True is not false`)

## Root cause (FACT)
Root copies of the RITHM-2.0 scripts were reintroduced by commit
`e982cc5b6d339313f8be7e2153d33b47c1fbc378` (2026-12-01 23:15 +0900, "R66-T40 add paired
occupancy-gate covariance as minimal scalar measurement"):

| removed root path | git blob SHA-1 | sha256 |
|---|---|---|
| `rithm20.py` | `96a1c53003dabf955c1ffa5dd050542d3ee0fe90` | `f3319529d6d1bbd69a01a279376d603e763def4a361c9d54f5c2d68466d06eda` |
| `rithm20_information.py` | `276127e8a23639a514a356b8bd96ef74c1964f2a` | `5baa56055f90d2ad85e1f17d356e237e6e6b05a433f1fc5fef4a22174c08c102` |

The canonical legacy copy `src/rithm/legacy/rithm20_information.py` (sha256
`33c29ba6e2196d32e5fb9c5d9a4556f567de467766c95a2c352a482173fd24c4`) already exists and was
left untouched; it differs from the removed root copy only in its relative import
(`from .rithm20 import ...`). No `src/rithm/legacy/rithm20.py` was introduced (the layout test
forbids it).

## Change
- Removed the two root files from the working tree. Both remain in Git history at `e982cc5b6d33`.
- `docs/INFORMATION_TIMING.md`: reproduce block now states the 2.0 scripts are archived and runs
  the synthetic test command.
- `docs/REPRODUCIBILITY.md`: the retired `rithm.legacy.rithm20` quick-start line is marked
  archived instead of presented as runnable.
- `docs/PROJECT_HISTORY_20261012.md` was NOT modified; its blob SHA-1 remains
  `032b27bfd10716333b597f4010c57e5a91f0f4e0` (asserted by `test_exact_previous_readme_blob_preserved`).

## Verification (local, Python 3.12 environment)
```
PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=src python3 -m unittest discover -s tests -v
→ Ran 139 tests — OK (skipped=3)
test ! -f src/rithm/legacy/rithm20.py → exit 0
```
The three skips are the two historical 2.0 modules (`test_core`, `test_information`), which skip
because `rithm.legacy.rithm20` is intentionally retired, plus the pre-existing skip in the
observation-operator tests. Synthetic fixtures only; no human source data.
