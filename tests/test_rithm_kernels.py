import os
import random
import sys
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools" / "traffic_sources"))
import p23_receipt_latency_court as p23
import rithm_kernels

T = datetime(2025, 10, 1, tzinfo=timezone.utc)
KERNEL = rithm_kernels.kernel_available()


def _random_case(rng, non_ascii=False):
    """Random source/receipt snapshot in the style of world() plus edge values."""
    minutes = 60
    src, receipts = [], []
    for k in range(minutes):
        end = T + timedelta(minutes=5 * (k + 1))
        for h in (0, 1):
            tz = rng.choice([timezone.utc, timezone(timedelta(hours=9)), timezone(timedelta(hours=-5))])
            when = (end - timedelta(minutes=5) if h == 0 else end).astimezone(tz)
            oid = f"A-{k}-{h}" if not non_ascii else f"A-{k}-{h}-에"
            version = 1 if rng.random() < 0.9 else rng.randint(2, 4)
            src.append(p23.Observation(oid, "A", "inbound", when, version, rng.randint(0, 30)))
    for s in src:
        delay = rng.choice([1, 22, 60, 90])
        recv = s.end + timedelta(minutes=delay, seconds=rng.choice([0, 1]))
        dg = s.digest
        receipts.append(p23.Receipt(
            s.oid, s.version, recv, dg,
            origin=rng.random() < 0.95, attested=rng.random() < 0.95,
            cache=rng.choice(["origin", "origin", "origin", "stale", "unverified"])))
    decisions = [T + timedelta(minutes=5 * (k + 1) + 2, microseconds=rng.choice([0, 7]))
                 for k in range(10, minutes)]
    return src, receipts, decisions


class P23KernelBridgeTests(unittest.TestCase):
    def test_bridge_disabled_returns_none(self):
        old = os.environ.get("RITHM_KERNELS")
        os.environ["RITHM_KERNELS"] = "0"
        try:
            src, receipts, decisions = _random_case(random.Random(7))
            self.assertIsNone(rithm_kernels.asof_kernel(src, receipts, decisions[0]))
        finally:
            if old is None:
                os.environ.pop("RITHM_KERNELS", None)
            else:
                os.environ["RITHM_KERNELS"] = old

    def test_non_ascii_inputs_fall_back_to_python(self):
        rng = random.Random(11)
        src, receipts, decisions = _random_case(rng, non_ascii=True)
        self.assertIsNone(rithm_kernels.asof_kernel(src, receipts, decisions[0]))
        self.assertEqual(p23.asof(src, receipts, decisions[0]),
                         p23._asof_python(src, receipts, decisions[0]))


@unittest.skipUnless(KERNEL, "rithm-kernels cdylib not built (cargo build --release --offline)")
class P23KernelParityTests(unittest.TestCase):
    def test_digest_matches_python_digest_on_random_and_edge_inputs(self):
        rng = random.Random(105)
        edge = [
            ("A-0-0", "A", "inbound", T + timedelta(minutes=5), 1, 10),
            ("q'uote", 'li"nk', "dir\\slash", T + timedelta(hours=9), 7, 123456789),
            ("both'\"", "tab\there", "nl\r\n\x01\x7f",
             datetime(1960, 2, 29, 23, 55, 0, 999999, tzinfo=timezone.utc), 3, 4),
            ("\x00nul", "a", "b", T.replace(microsecond=123000), 2, 0),
        ]
        for _ in range(200):
            when = T + timedelta(minutes=5 * rng.randint(-1000, 1000),
                                 microseconds=rng.choice([0, 1, 123000, 999999]))
            when = when.astimezone(rng.choice([timezone.utc, timezone(timedelta(hours=9))]))
            edge.append((f"o{rng.randint(0,99)}", rng.choice(["A", "B'"]),
                         rng.choice(["inbound", "out\"bound"]), when,
                         rng.randint(1, 50), rng.randint(0, 1000)))
        for oid, link, direction, end, version, count in edge:
            obs = p23.Observation(oid, link, direction, end, version, count)
            got = rithm_kernels.observation_digest(oid, link, direction, end, version, count)
            self.assertEqual(got, obs.digest)

    def test_asof_parity_on_random_worlds(self):
        rng = random.Random(20261231)
        for _ in range(12):
            src, receipts, decisions = _random_case(rng)
            for decision in decisions:
                want = p23._asof_python(src, receipts, decision)
                got = rithm_kernels.asof_kernel(src, receipts, decision)
                self.assertIsNotNone(got, "kernel must handle ASCII inputs")
                self.assertEqual(got, want)
                self.assertEqual(list(got), list(want))

    def test_asof_error_parity(self):
        src, receipts, decisions = _random_case(random.Random(3))
        decision = decisions[-1]
        m = "missing, corrupted, prematurely received source"
        corrupt = list(receipts)
        corrupt[0] = p23.Receipt(corrupt[0].oid, corrupt[0].version, corrupt[0].received,
                                 "0" * 64, corrupt[0].origin, corrupt[0].attested, corrupt[0].cache)
        early = list(receipts)
        early[0] = p23.Receipt(early[0].oid, early[0].version, src[0].end - timedelta(seconds=1),
                               early[0].digest, early[0].origin, early[0].attested, early[0].cache)
        missing = [p23.Receipt("zz", 1, T + timedelta(minutes=5), receipts[0].digest)] + receipts
        cases = [
            ("duplicate source version", src + [src[0]], receipts),
            (m, src, missing),
            (m, src, corrupt),
            (m, src, early),
        ]
        for message, source, recs in cases:
            with self.assertRaises(ValueError) as py_err:
                p23._asof_python(source, recs, decision)
            with self.assertRaises(ValueError) as k_err:
                rithm_kernels.asof_kernel(source, recs, decision)
            self.assertEqual(str(k_err.exception), str(py_err.exception))
            self.assertEqual(str(k_err.exception), message)

    def test_snapshot_cache_invalidates_when_lists_change(self):
        rng = random.Random(17)
        src, receipts, decisions = _random_case(rng)
        decision = decisions[-1]
        self.assertIsNotNone(rithm_kernels.asof_kernel(src, receipts, decision))
        extra = p23.Observation("Z", "A", "inbound", T + timedelta(days=3), 1, 4)
        new_src = src + [extra]
        new_receipts = receipts + [
            p23.Receipt("Z", 1, extra.end + timedelta(minutes=1), extra.digest)]
        got = rithm_kernels.asof_kernel(new_src, new_receipts, extra.end + timedelta(minutes=2))
        want = p23._asof_python(new_src, new_receipts, extra.end + timedelta(minutes=2))
        self.assertEqual(got, want)
        self.assertIn(("A", "inbound", extra.end.astimezone(timezone.utc)), got)

    def test_evaluate_and_court_parity_with_env_toggle(self):
        on = {name: p23.evaluate(name) for name in ("fast", "congestion_delayed", "uniform_60")}
        court_on = p23.court()
        old = os.environ.get("RITHM_KERNELS")
        os.environ["RITHM_KERNELS"] = "0"
        try:
            self.assertIsNone(rithm_kernels.asof_kernel(*p23.world("fast")[:2], T + timedelta(days=5)))
            off = {name: p23.evaluate(name) for name in ("fast", "congestion_delayed", "uniform_60")}
            court_off = p23.court()
        finally:
            if old is None:
                os.environ.pop("RITHM_KERNELS", None)
            else:
                os.environ["RITHM_KERNELS"] = old
        self.assertEqual(on, off)
        self.assertEqual(court_on, court_off)


if __name__ == "__main__":
    unittest.main()
