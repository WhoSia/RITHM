import unittest
import numpy as np
from moment_forecast import *
class Tests(unittest.TestCase):
    def test_zero_and_mean(self):
        rng=np.random.default_rng(3);p=rng.dirichlet(np.ones(7),size=100)
        np.testing.assert_allclose(tilt(p,0),p,atol=1e-12)
        for t in (-1,-.2,.2,1):
            q=tilt(p,t);np.testing.assert_allclose(q@S,p@S,atol=1e-10);np.testing.assert_allclose(q.sum(1),1);self.assertTrue(np.all(q>0));np.testing.assert_allclose((q-p)@COST,.5*((q-p)@S**2),atol=1e-10)
    def test_variance_monotonicity(self):
        p=np.array([[.02,.04,.08,.16,.25,.30,.15]]);v=[float((tilt(p,t)@S**2)[0]) for t in (-1,-.5,0,.5,1)];self.assertTrue(np.all(np.diff(v)>0))
    def test_fit_recovery(self):
        p=np.array([[.05,.1,.15,.4,.15,.1,.05],[.03,.05,.1,.2,.3,.2,.12]]);target=tilt(p,-.19);self.assertAlmostEqual(train_tilt(p,100*target),-.19,places=5)
    def test_invalid(self):
        with self.assertRaises(ValueError):tilt(np.zeros((1,7)),0)
        with self.assertRaises(ValueError):tilt(np.ones((1,7))/7,2)
        with self.assertRaisesRegex(ValueError,'overlap'):forecast_fold(np.zeros((1,11),dtype=int),np.zeros((1,11),dtype=int))
if __name__=='__main__':unittest.main()
