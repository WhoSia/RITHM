import json
import math
import unittest
from fractions import Fraction as F
from itertools import product

import numpy as np

from r66_t46_finite_persistence import BASELINE, WORLD_H, stationary_cost
from r66_t47_positive_dose_sensor import (
    DOSE_GRID, OUT, RHO_GRID, apparent_fiber, conditional_law, conditional_moments,
    exact_cell, fine_scan, float_a_star, invert_a_star, rho_lookup, simulate,
)


def _cell_exact(result, dose_str, rho_str):
    return next(c for c in result["exact_cells"]
                if F(c["dose"]) == F(dose_str) and F(c["rho"]) == F(rho_str))


class TestT47PositiveDoseSensor(unittest.TestCase):
    def test_exact_conditional_law_recovers_world_h_at_rho_zero(self):
        for dose in DOSE_GRID:
            cell = exact_cell(dose, F(0))
            self.assertEqual(cell["u_app"], F(4))
            self.assertEqual(cell["v_app"], F(28))
            self.assertTrue(cell["feasible"])
            self.assertEqual(cell["excess"], F(0))
            self.assertEqual(cell["cost"], stationary_cost(WORLD_H, dose, F(0)))
            self.assertEqual(cell["a_star"], (1 - dose + dose * 4) / 10)
            self.assertTrue(cell["da_star"] < 0)
            self.assertAlmostEqual(float(cell["a_star"]), float_a_star(float(dose), 0.0),
                                   places=9)

    def test_persistence_leaves_t43_fiber(self):
        for dose, rho in product(DOSE_GRID, RHO_GRID[1:]):
            cell = exact_cell(dose, rho)
            self.assertFalse(cell["feasible"])
            self.assertGreater(cell["excess"], 0)
            self.assertLess(cell["da_star"], 0)
        deep = exact_cell(F(1), F(9, 10))
        self.assertLess(deep["u_app"], F(19, 7))
        self.assertGreater(deep["v_app"], deep["upper"])

    def test_derivative_matches_finite_difference(self):
        h = F(1, 1000)
        for dose, rho in product(DOSE_GRID, (F(1, 4), F(1, 2), F(3, 4))):
            analytical = float(conditional_law(dose, rho)["da_star"])
            hi = float(conditional_law(dose, rho + h)["a_star"])
            lo = float(conditional_law(dose, rho - h)["a_star"])
            self.assertLess(abs(analytical - (hi - lo) / 0.002), 1e-6)

    def test_a_star_monotone_and_lookup_inverts(self):
        for dose in DOSE_GRID:
            scan = fine_scan(dose, steps=50)
            self.assertTrue(scan["strictly_decreasing"])
            self.assertTrue(scan["derivative_negative_on_grid"])
            self.assertTrue(scan["feasible_only_at_rho_zero"])
        for dose in DOSE_GRID:
            grid, vals = rho_lookup(float(dose), steps=400)
            self.assertTrue(bool(np.all(np.diff(vals) < 0)))
        for dose, rho in product(DOSE_GRID, (0.1, 0.5, 0.9)):
            grid, vals = rho_lookup(float(dose), steps=400)
            a_val = float_a_star(float(dose), rho)
            self.assertLess(abs(invert_a_star(a_val, grid, vals) - rho), 1e-3)
            self.assertAlmostEqual(a_val, float(exact_cell(dose, F(str(rho)))["a_star"]), places=9)

    def test_simulated_precision_matches_delta_method(self):
        rng = np.random.default_rng(11)
        m_periods, reps = 20000, 200
        a_hats = []
        for _ in range(reps):
            on_a, sw, both_sw = simulate(1.0, 0.25, 500, 40, rng)
            a_hat, _, _ = conditional_moments(on_a, sw, both_sw)
            a_hats.append(a_hat)
        exact = exact_cell(F(1), F(1, 4))
        self.assertLess(abs(np.mean(a_hats) - float(exact["a_star"])), 0.002)
        sd_a = float(np.std(a_hats, ddof=1))
        c_sim = sd_a * math.sqrt(m_periods) / abs(float(exact["da_star"]))
        self.assertLess(abs(c_sim / exact["c_cond"] - 1.0), 0.2)

    def test_simulation_determinism(self):
        a = simulate(0.5, 0.5, 40, 10, np.random.default_rng(7))
        b = simulate(0.5, 0.5, 40, 10, np.random.default_rng(7))
        for x, y in zip(a, b):
            np.testing.assert_array_equal(x, y)
        seen = apparent_fiber(F(1), F(2, 5), F(7, 25))
        self.assertTrue(seen["feasible"])
        self.assertEqual(seen["excess"], F(0))

    def _check_block(self, block, m, result):
        self.assertEqual([r["true_rho"] for r in block], [0.0, 0.25, 0.5, 0.9])
        probs = [r["p_release"] for r in block]
        self.assertTrue(all(a >= b - 1e-12 for a, b in zip(probs, probs[1:])))
        for r in block:
            self.assertEqual(r["rho_hat"]["nan_count"], 0)
            self.assertGreater(r["sd_sqrt_m"], 0)
            self.assertGreaterEqual(r["expected_regret"], 0.0)
            self.assertAlmostEqual(r["total_loss"],
                                   r["measurement_loss"] + r["expected_regret"], places=9)
            w = F(_cell_exact(result, str(r["dose"]), str(r["true_rho"]))["welfare_change_exact"])
            self.assertAlmostEqual(r["measurement_loss"], m * float(w), places=6)
            if r["true_rho"] > 0:
                self.assertGreater(r["excess_hat"]["mean"], 0)
            if r["measurement_loss"] > 0 and m == 10000:
                self.assertGreater(r["measurement_loss"], 100 * r["expected_regret"])

    def test_results_json_consistency(self):
        result = json.loads(OUT.read_text())
        self.assertEqual(result["seed"], 20261228)
        self.assertEqual(len(result["exact_cells"]), 15)
        for c in result["exact_cells"]:
            reference = exact_cell(F(c["dose"]), F(c["rho"]))
            self.assertEqual(F(c["cost_exact"]), reference["cost"])
            self.assertEqual(F(c["a_star_exact"]), reference["a_star"])
            self.assertAlmostEqual(c["c_cond_delta_method"], reference["c_cond"], places=9)
            self.assertEqual(c["fiber_feasible"], F(c["rho"]) == 0)
            self.assertEqual(c["fiber_feasible"], bool(F(c["excess_exact"]) == 0))
            self.assertEqual(F(c["cost_exact"]) - BASELINE, F(c["welfare_change_exact"]))
        for scan in result["fine_scans"]:
            self.assertTrue(scan["strictly_decreasing"])
            self.assertTrue(scan["feasible_only_at_rho_zero"])
            self.assertGreater(scan["min_excess_above_zero_decimal"], 0)
        rows = result["finite_sample"]
        self.assertEqual(len(rows), 24)
        for m, dose in product((2000, 10000), (0.25, 0.5, 1.0)):
            block = sorted((r for r in rows if r["M_group_periods"] == m and r["dose"] == dose),
                           key=lambda r: r["true_rho"])
            self._check_block(block, m, result)
        for r in rows:
            if r["M_group_periods"] == 10000 and r["dose"] >= 0.5:
                self.assertLess(abs(r["rho_hat"]["mean"] - r["true_rho"]), 0.03)


if __name__ == "__main__":
    unittest.main()
