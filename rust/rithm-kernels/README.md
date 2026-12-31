# rithm-kernels

Std-only `cdylib` kernels for RITHM. No external crates.

- P23 receipt-admissibility court (`tools/traffic_sources/p23_receipt_latency_court.py`):
  - `rithm_p23_digest`: exact `Observation.digest` (SHA-256 of the Python repr
    tuple) over ASCII fields, with the SHA-256 implementation in `src/sha256.rs`.
  - `rithm_p23_asof`: exact `asof(source, receipts, t)` selection: validates every
    receipt and returns the visible source indices in the Python dict order.
  - Error codes match the Python `ValueError` cases: `-1` duplicate source
    version, `-2` missing/corrupted/premature receipt, `-3` null output pointer.
- RITHM-2.10 generative SSM simulation (`ruby/rithm210/p3/ssm_generative.rb`,
  `ssm_activity.rb`):
  - `rithm_ssm_run_stats`: 6 cells x 6 metrics (mean, sd) for replicates;
  - `rithm_ssm_run_activity`: 6 cells x 2 epochs x 5 activity counters;
  - `src/mt19937.rs` reproduces Ruby 3.3 `Random.new(seed)` (seed <= u32::MAX)
    and `src/ssm.rs` matches the Ruby float order and Kahan-Babuska `Array#sum`.
- RITHM-2.11 R66-T50 baseline/reset simulator (`ruby/rithm211/r66_t50_sim.rb`):
  - `rithm_t50_cell`: 4 doubles per replicate `[m1_hat, m2_hat, rho_hat, u_hat]`;
  - `src/t50.rs` matches the Ruby fallback draw order and summation order bit for bit
    (19.2x on `t50_cell_M2000_reps100`, `ruby/rithm211/test_r66_t50_projection.rb`).
- RITHM-2.11 R66-T51 reset-budget sweep (`ruby/rithm211/r66_t51_kernel.rb`):
  - `rithm_t51_cell`: the T50 kernel restricted to the T51 reset budgets {200, 2000, 20000};
  - `src/t51.rs` delegates to `src/t50.rs` (same draw and summation order, bit-exact parity).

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

`ruby/rithm210/p3/ssm_kernels.rb` loads the same library through Fiddle and
routes `Rithm210GenerativeSSM.run` / `Rithm210GenerativeSSMActivity.run` to the
SSM exports; `RITHM_KERNELS=0` or a missing library keeps the original Ruby
loop. `ruby/rithm210/p3/bench_ssm_kernels.rb --out bench.csv` measures the
Ruby before/after speedup (`test_ssm_kernels.rb` is the parity test).

