# rithm-kernels

Std-only `cdylib` kernel for the RITHM P23 receipt-admissibility court
(`tools/traffic_sources/p23_receipt_latency_court.py`). No external crates.

- `rithm_p23_digest`: exact `Observation.digest` (SHA-256 of the Python repr
  tuple) over ASCII fields, with the SHA-256 implementation in `src/sha256.rs`.
- `rithm_p23_asof`: exact `asof(source, receipts, t)` selection: validates every
  receipt and returns the visible source indices in the Python dict order.
- Error codes match the Python `ValueError` cases: `-1` duplicate source
  version, `-2` missing/corrupted/premature receipt, `-3` null output pointer.

Build and test (offline):

```sh
cargo test --release --offline
cargo clippy --offline --all-targets -- -D warnings
cargo build --release --offline
```

`tools/traffic_sources/rithm_kernels.py` loads the library with `ctypes`,
caches the packed `(source, receipts)` snapshot and falls back to the original
Python `asof` when `RITHM_KERNELS=0`, when the library is missing or when an
input is outside the exact kernel subset (non-ASCII strings, non-aware dates).
`tools/traffic_sources/bench_rithm_kernels.py --out bench.csv` measures the
before/after speedup.
