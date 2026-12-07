import unittest
import numpy as np
from decision_functional import cost_quantile,COST,SUPPORT
class TestCostQuantile(unittest.TestCase):
    def test_nonmonotone_pushforward(self):
        p=np.array([[0,0,.3,0,.4,0,.3]])
        self.assertEqual(cost_quantile(p)[0],6.)
        self.assertNotEqual(cost_quantile(p)[0],COST[4])
    def test_tie_lower_median(self):
        p=np.array([[0,0,0,.25,.5,.25,0]])
        self.assertEqual(cost_quantile(p)[0],4.)
    def test_bayes_absolute_loss(self):
        rng=np.random.default_rng(1);p=rng.dirichlet(np.ones(7),size=1000);m=cost_quantile(p)
        losses=p@abs(COST[:,None]-SUPPORT[None,:]);self.assertTrue(np.allclose((p*abs(COST-m[:,None])).sum(1),losses.min(1)))
        self.assertTrue(np.all((p*abs(COST-m[:,None])).sum(1)<=(p*abs(COST-(p@COST)[:,None])).sum(1)+1e-12))
    def test_invalid(self):
        with self.assertRaises(ValueError):cost_quantile(np.zeros((1,7)))
        with self.assertRaises(ValueError):cost_quantile(np.ones((1,7))/7,1.)
if __name__=='__main__':unittest.main()
