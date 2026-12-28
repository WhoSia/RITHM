import json
import math
import unittest
from fractions import Fraction as F
from itertools import product

import numpy as np

from r66_t46_finite_persistence import BASELINE, WORLD_H, stationary_cost
from r66_t47_positive_dose_sensor import DOSE_GRID, RHO_GRID, exact_cell as t47_exact_cell, simulate
from r66_t48_time_link_sensor import (
    OUT, exact_t48, gmm_estimate, sample_moments, scan_laws,
)


def _cell(result, dose_str, rho_str):
    return next(c for c in result["exact_cells"]
                if F(c["dose"]) == F(dose_str) and F(c["rho"]) == F(rho_str))


class TestT48TimeLinkSensor(unittest.TestCase):
    def test_level_precision_reproduces_t47(self):
        for dose, rho in product(DOSE_GRID, RHO_GRID):
            mine = exact_t48(dose, rho)
            ref = t47_exact_cell(dose, rho)
            self.assertAlmostEqual(mine["c_A"], ref["c_cond"], places=9)
            self.assertEqual(mine["a_star"], ref["a_star"])
            self.assertEqual(mine["pi2"], ref["pi2"])
            self.assertEqual(mine["states"], 12)

    def test_lag_boundary_law(self):
        for dose in DOSE_GRID:
            zero = exact_t48(dose, F(0))
            self.assertEqual(zero["c1"], zero["a_star"])
            near = exact_t48(dose, F(1, 200))
            self.assertLess(near["c1"], near["a_star"])
        for dose, rho in product(DOSE_GRID, (F(1, 4), F(1, 2), F(3, 4), F(9, 10))):
            law = exact_t48(dose, rho)
            self.assertLess(law["c1"], law["a_star"])
            self.assertLess(law["dc1"], 0)
        for i in range(1, 50):
            rho = F(i, 50)
            self.assertEqual(exact_t48(F(1), rho)["c1"], (2 - rho) / 5)

    def test_lag_derivative_matches_finite_difference(self):
        h = F(1, 1000)
        for dose, rho in product(DOSE_GRID, (F(1, 4), F(1, 2), F(3, 4))):
            analytic = float(exact_t48(dose, rho)["dc1"])
            num = float(exact_t48(dose, rho + h)["c1"] - exact_t48(dose, rho - h)["c1"]) / 0.002
            self.assertLess(abs(analytic - num), 1e-6)

    def test_joint_gain_ratio_and_correlation(self):
        ratios = []
        for rho in RHO_GRID:
            cells = [exact_t48(d, rho) for d in DOSE_GRID]
            for c in cells:
                self.assertLess(c["c_joint"], c["c_A"])
                self.assertGreater(c["corr"], 0.0)
                self.assertLess(c["corr"], 1.0)
            ratios.append((cells[2]["ratio"], cells[1]["ratio"], cells[0]["ratio"]))
        for prev, cur in zip(ratios, ratios[1:]):
            self.assertTrue(all(b < a for a, b in zip(prev, cur)))
        self.assertLessEqual(exact_t48(F(1), F(9, 10))["ratio"], 0.75)
        self.assertGreater(exact_t48(F(1, 4), F(0))["ratio"], 0.95)

    def test_grid_scan_small(self):
        scan = scan_laws(F(1), steps=20)
        self.assertTrue(scan["c1_equals_a_star_at_zero"])
        self.assertTrue(scan["c1_below_a_star_above_zero"])
        self.assertTrue(scan["dc1_negative_above_zero"])
        self.assertIs(scan["linear_law_d1_ok"], True)

    def test_simulated_moments_match_delta_method(self):
        rng = np.random.default_rng(11)
        dose, rho = 1.0, 0.5
        exact = exact_t48(F(1), F(1, 2))
        reps = 200
        groups = 500
        m_periods = groups * 40
        w11, w22, w12 = float(exact["O11"]), float(exact["O22"]), float(exact["O12"])
        det = w11 * w22 - w12 * w12
        W = (w22 / det, -w12 / det, w11 / det)
        D1, D2 = float(exact["D1"]), float(exact["D2"])
        var_lin = 1.0 / ((W[0] * D1 * D1 + 2 * W[1] * D1 * D2 + W[2] * D2 * D2))
        rho_hats, a_hats, c1_hats = [], [], []
        for _ in range(reps):
            on_a, sw, _ = simulate(dose, rho, groups, 40, rng)
            p2, A, p1, C = sample_moments(on_a, sw)
            g1 = A - float(exact["a_star"]) * p2
            g2 = C - float(exact["c1"]) * p1
            rho_hats.append(rho + (W[0] * D1 * g1 + W[1] * (D1 * g2 + D2 * g1) + W[2] * D2 * g2) * var_lin)
            a_hats.append(A / p2)
            c1_hats.append(C / p1)
        self.assertLess(abs(float(np.mean(a_hats)) - float(exact["a_star"])), 0.002)
        self.assertLess(abs(float(np.mean(c1_hats)) - float(exact["c1"])), 0.002)
        sd = float(np.std(rho_hats, ddof=1)) * math.sqrt(m_periods)
        self.assertLess(abs(sd / exact["c_joint"] - 1.0), 0.2)

    def test_gmm_estimate_extrapolates_at_boundary(self):
        thetas = np.array([0.0, 0.0025, 0.005])
        lookup = (thetas, np.array([1.0, 0.999, 0.998]), np.array([1.0, 1.0, 1.0]))
        W = (1.0, 0.0, 1.0)
        # objective (1, 4, 9) * 1e-6 at the three grid points: parabola vertex at -0.0025
        theta_hat, _ = gmm_estimate(1.0, 1.001, 1.0, 1.0, lookup, W)
        self.assertAlmostEqual(theta_hat, -0.0025, places=12)
        # exact match at the zero boundary stays there
        theta_hat, _ = gmm_estimate(1.0, 1.0, 1.0, 1.0, lookup, W)
        self.assertAlmostEqual(theta_hat, 0.0, places=12)

    def test_simulation_determinism(self):
        a = simulate(0.5, 0.5, 20, 10, np.random.default_rng(7))
        b = simulate(0.5, 0.5, 20, 10, np.random.default_rng(7))
        for x, y in zip(a, b):
            np.testing.assert_array_equal(x, y)
        m = sample_moments(a[0], a[1])
        self.assertTrue(all(0.0 <= v <= 1.0 for v in m))

    def test_results_json_consistency(self):
        result = json.loads(OUT.read_text())
        self.assertEqual(result["seed"], 20261229)
        self.assertEqual(result["theta_grid_points"], 401)
        self.assertEqual(len(result["exact_cells"]), 15)
        self.assertEqual(len(result["grid_scans"]), 3)
        for c in result["exact_cells"]:
            ref = exact_t48(F(c["dose"]), F(c["rho"]))
            self.assertEqual(F(c["a_star_exact"]), ref["a_star"])
            self.assertEqual(F(c["c1_exact"]), ref["c1"])
            self.assertAlmostEqual(c["c_joint"], ref["c_joint"], places=9)
            self.assertAlmostEqual(c["c_A"], t47_exact_cell(F(c["dose"]), F(c["rho"]))["c_cond"], places=9)
            self.assertEqual(F(c["welfare_change_exact"]),
                             stationary_cost(WORLD_H, F(c["dose"]), F(c["rho"])) - BASELINE)
        for s in result["grid_scans"]:
            self.assertTrue(s["c1_equals_a_star_at_zero"])
            self.assertTrue(s["c1_below_a_star_above_zero"])
            self.assertTrue(s["ratio_decreasing"])
        rows = result["finite_sample"]
        self.assertEqual(len(rows), 24)
        for m, d in product((2000, 10000), (0.25, 0.5, 1.0)):
            block = sorted((r for r in rows if r["M_group_periods"] == m and r["dose"] == d),
                           key=lambda r: r["true_rho"])
            self.assertEqual([r["true_rho"] for r in block], [0.0, 0.25, 0.5, 0.9])
            probs = [r["p_release"] for r in block]
            self.assertTrue(all(a >= b - 1e-12 for a, b in zip(probs, probs[1:])))
            for r in block:
                self.assertEqual(r["rho_hat"]["nan_count"], 0)
                self.assertAlmostEqual(r["total_loss"], r["measurement_loss"] + r["expected_regret"],
                                       places=9)
        for r in rows:
            if r["M_group_periods"] == 10000 and r["dose"] >= 0.5:
                self.assertLess(abs(r["bias"]), 0.03)
        preds = result["predictions"]
        self.assertTrue(preds["P1"]["passed"])
        self.assertTrue(preds["P3"]["passed"])
        self.assertTrue(preds["P5"]["passed"])
        self.assertTrue(preds["P6"]["passed"])
        self.assertTrue(preds["P7"]["passed"])
        self.assertFalse(preds["P2"]["passed"])
        self.assertEqual(preds["P2"]["c_C_failures_above_zero"], ["1@1/4"])
        self.assertFalse(preds["P4"]["passed"])


if __name__ == "__main__":
    unittest.main()
