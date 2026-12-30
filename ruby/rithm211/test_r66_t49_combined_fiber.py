import json
import unittest
from fractions import Fraction as F

import numpy as np

from r66_t46_finite_persistence import BASELINE, WORLD_H, stationary_cost
from r66_t49_combined_fiber import (
    OUT, WORLD_K, full_cost_float, invert_exact, invert_float, moments, reset_u,
)


class TestT49CombinedFiber(unittest.TestCase):
    def test_closed_form_recovers_both_worlds(self):
        for world in (WORLD_H, WORLD_K):
            m1, m2, u, _ = moments(world)
            self.assertEqual(invert_exact(m1, m2, u), world)

    def test_h_and_k_share_baseline_moments_but_not_u(self):
        h, k = moments(WORLD_H), moments(WORLD_K)
        self.assertEqual(h[:2], k[:2])
        self.assertEqual((h[2], k[2]), (F(4), F(35, 11)))
        self.assertEqual(k[3], (19 * k[2] ** 2 - 80 * k[2] + 100) / 3)  # T43 lower curve

    def test_opposite_decisions_at_rho_zero(self):
        self.assertEqual(stationary_cost(WORLD_H, 1, F(0)), F(15599, 10010))
        self.assertEqual(stationary_cost(WORLD_K, 1, F(0)), F(1366396, 799585))
        for i in range(20):
            self.assertGreater(stationary_cost(WORLD_K, 1, F(i, 20)), BASELINE)

    def test_float_cost_matches_exact_chain(self):
        for world in (WORLD_H, WORLD_K):
            qs = np.array([float(q) for q, _ in world])
            ws = np.array([float(w) for _, w in world])
            for rho in (F(0), F(1, 4), F(9, 10)):
                self.assertAlmostEqual(full_cost_float(qs, ws, float(rho)),
                                       float(stationary_cost(world, 1, rho)), places=12)

    def test_float_inversion_and_reset_sensor(self):
        qs, ws, projected = invert_float(0.4, 0.19, 35 / 11)
        self.assertFalse(projected)
        np.testing.assert_allclose(qs, [0.2, 0.55], atol=1e-12)
        np.testing.assert_allclose(ws, [3 / 7, 4 / 7], atol=1e-12)
        qs, ws, projected = invert_float(0.4, 0.19, 1.0)
        self.assertTrue(projected)
        self.assertEqual(len(qs), 1)
        rng = np.random.default_rng(7)
        u_hat = reset_u(np.array([0.1, 0.5]), np.array([0.25, 0.75]), 200000, rng)
        self.assertAlmostEqual(u_hat, 4.0, delta=0.05)

    def test_saved_results_shape(self):
        data = json.loads(OUT.read_text(encoding="utf-8"))
        self.assertEqual(len(data["cells"]), 12)
        self.assertEqual(data["exact"]["worlds"]["K"]["release_right_on_grid"], [])
        self.assertEqual(data["exact"]["worlds"]["H"]["release_right_on_grid"], list(range(8)))


if __name__ == "__main__":
    unittest.main()
