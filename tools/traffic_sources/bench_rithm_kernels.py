#!/usr/bin/env python3
"""Benchmark the rithm-kernels P23 asof kernel against the pure-Python path.

Each workload runs in a fresh child interpreter with RITHM_KERNELS=0 (before)
and RITHM_KERNELS=1 (after); the parent checks an exact result digest across
modes and writes workload,before_ms,after_ms,speedup,parity to CSV.

Usage: python3 tools/traffic_sources/bench_rithm_kernels.py --out bench.csv
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

WORKLOADS = (
    ("p23_court", 5),
    ("p23_evaluate_congestion_delayed", 7),
    ("p23_evaluate_fast", 7),
    ("p23_asof_x52", 9),
    ("p23_asof_x1_cold", 30),
)


def _key_rows(mapping):
    return [[key[0], key[1], key[2].isoformat(), v.oid, v.version, v.count]
            for key, v in mapping.items()]


def run_workload(name):
    """Return (elapsed_ms, json_serializable_result); only the core call is timed."""
    import p23_receipt_latency_court as p

    if name == "p23_court":
        t0 = time.perf_counter()
        result = p.court()
        return (time.perf_counter() - t0) * 1000.0, result
    if name.startswith("p23_evaluate_"):
        world = name[len("p23_evaluate_"):]
        t0 = time.perf_counter()
        result = p.evaluate(world)
        return (time.perf_counter() - t0) * 1000.0, result
    if name == "p23_asof_x52":
        src, r, _, times = p.world("congestion_delayed")
        t0 = time.perf_counter()
        got = [p.asof(src, r, times[k]) for k in range(7, 59)]
        elapsed = (time.perf_counter() - t0) * 1000.0
        return elapsed, [_key_rows(m) for m in got]
    if name == "p23_asof_x1_cold":
        import rithm_kernels
        src, r, _, times = p.world("congestion_delayed")
        rithm_kernels.reset_cache()
        t0 = time.perf_counter()
        got = p.asof(src, r, times[30])
        elapsed = (time.perf_counter() - t0) * 1000.0
        return elapsed, _key_rows(got)
    raise ValueError(name)


def child(name, repeats):
    times = []
    digest = ""
    for _ in range(repeats):
        elapsed_ms, result = run_workload(name)
        times.append(elapsed_ms)
        digest = hashlib.sha256(
            json.dumps(result, sort_keys=True, default=str).encode()).hexdigest()
    print(json.dumps({"min_ms": min(times), "digest": digest}))


def parent(out_path):
    rows = []
    for name, repeats in WORKLOADS:
        results = {}
        for mode in ("0", "1"):
            env = dict(os.environ, RITHM_KERNELS=mode)
            proc = subprocess.run(
                [sys.executable, str(Path(__file__).resolve()), "--child", name,
                 "--repeats", str(repeats)],
                capture_output=True, text=True, check=True, env=env, cwd=str(HERE.parents[1]))
            results[mode] = json.loads(proc.stdout.strip().splitlines()[-1])
        parity = "exact" if results["0"]["digest"] == results["1"]["digest"] else "MISMATCH"
        before, after = results["0"]["min_ms"], results["1"]["min_ms"]
        rows.append((name, before, after, before / after if after else float("inf"), parity))
    lines = ["workload,before_ms,after_ms,speedup,parity"]
    for name, before, after, speedup, parity in rows:
        lines.append(f"{name},{before:.3f},{after:.3f},{speedup:.2f},{parity}")
    Path(out_path).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out")
    ap.add_argument("--child")
    ap.add_argument("--repeats", type=int, default=1)
    args = ap.parse_args()
    if args.child:
        child(args.child, args.repeats)
    else:
        if not args.out:
            ap.error("--out is required")
        parent(args.out)
