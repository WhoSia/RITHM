import json
import unittest
from fractions import Fraction as F
from pathlib import Path

import numpy as np

from r66_t46_finite_persistence import (
    BASELINE, COST, OUT, S, VAR_Q, WORLD_H, estimate, rho_star_bracket,
    simulate, stationary_cost,
)


class TestT46FinitePersistence(unittest.TestCase):
    def test_exact_transport_matches_t45(self):
        c0 = stationary_cost(WORLD_H, 1, F(0))
        self.assertEqual(c0, F(15599, 10010))
        self.assertEqual(stationary_cost(WORLD_H, 1, F(1, 2)), F(334151, 197990))
        self.assertEqual(stationary_cost(WORLD_H, 1, F(9, 10)), F(509027, 283550))
        self.assertEqual(stationary_cost(WORLD_H, 1, F(99, 100)), F(152142541, 83599450))
        self.assertEqual(stationary_cost(WORLD_H, 0, F(0)), BASELINE)
        grid = [stationary_cost(WORLD_H, 1, F(i, 20)) for i in range(20)]
        self.assertTrue(all(a < b for a, b in zip(grid, grid[1:])))
        self.assertLess(grid[0], BASELINE)
        self.assertGreater(grid[-1], BASELINE)
        lo, hi = rho_star_bracket()
        self.assertLess(stationary_cost(WORLD_H, 1, lo), BASELINE)
        self.assertGreaterEqual(stationary_cost(WORLD_H, 1, hi), BASELINE)
        self.assertLess(hi - lo, F(1, 10**17))

    def test_exact_gate_moments(self):
        f = [(q - S) / (1 - S) for q, _ in WORLD_H]
        mean = sum(w * x for (_, w), x in zip(WORLD_H, f))
        var = sum(w * (x - mean) ** 2 for (_, w), x in zip(WORLD_H, f))
        self.assertEqual(mean, F(1, 3))
        self.assertEqual(var, F(1, 27))
        self.assertEqual(VAR_Q, F(3, 100))
        self.assertEqual(sum(w * q for q, w in WORLD_H), F(2, 5))

    def test_simulated_moments_and_determinism(self):
        rng = np.random.default_rng(7)
        on_a, gate = simulate([0.5], 100000, 5, rng)
        v_hat, l_hat = estimate(on_a, gate, 5)
        self.assertLess(abs(v_hat - 0.03), 0.007)
        self.assertLess(abs(l_hat - 0.5 / 27), 0.0035)
        on_a2, gate2 = simulate([0.5], 100000, 5, np.random.default_rng(7))
        np.testing.assert_array_equal(on_a, on_a2)
        np.testing.assert_array_equal(gate, gate2)
        rng0 = np.random.default_rng(8)
        _, l0 = estimate(*simulate([0.0], 100000, 5, rng0), 5)
        self.assertLess(abs(27 * l0), 0.03)

    def test_results_json_consistency(self):
        result = json.loads(OUT.read_text())
        lo, hi = rho_star_bracket()
        ex = result["exact"]
        self.assertEqual(F(ex["rho_star_bracket"]["lo_exact"]), lo)
        self.assertEqual(F(ex["rho_star_bracket"]["hi_exact"]), hi)
        self.assertEqual(BASELINE, F(ex["baseline_exact"]))
        slope = float(F(ex["grid_slope_bound"]["max_secant_exact"]))
        self.assertAlmostEqual(slope, ex["grid_slope_bound"]["decimal"], places=12)
        rows = result["finite_sample"]
        self.assertEqual(len(rows), 15)
        for n in (2000, 10000, 50000):
            cells = {r["true_rho"]: r for r in rows if r["N_group_periods"] == n}
            self.assertEqual(len(cells), 5)
            by_rho = sorted(cells.items())
            probs = [c["p_release_known"] for _, c in by_rho]
            self.assertTrue(all(a >= b for a, b in zip(probs, probs[1:])))
            for _, c in by_rho:
                k = c["rho_hat_known"]
                self.assertAlmostEqual(k["sd"] * np.sqrt(n), k["sd"] * n ** 0.5)
                self.assertTrue(6.0 < k["sd"] * np.sqrt(n) < 9.0)
                self.assertGreaterEqual(c["expected_regret_known"], 0.0)
                if n >= 10000:
                    self.assertLess(abs(k["mean"] - c["true_rho"]), 0.02)
                    self.assertGreaterEqual(c["rho_hat_plug"]["sd"], k["sd"] * 0.9)
                self.assertFalse(np.isnan(k["mean"]))
        for r in result["drift"]:
            self.assertLess(abs(r["pooled_rho_hat"]["mean"] - r["weighted_target"]), 0.02)
            self.assertLessEqual(r["actual_transport_error"],
                                 r["slope_bound_on_transport_error"] + 1e-12)
        self.assertTrue(result["drift"][0]["decision_reversal"])
        self.assertAlmostEqual(result["drift"][0]["current_regime_loss_if_release"],
                               0.1451930876388644, places=9)


if __name__ == "__main__":
    unittest.main()
