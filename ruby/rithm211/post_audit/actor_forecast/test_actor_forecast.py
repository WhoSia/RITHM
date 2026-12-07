import unittest
import numpy as np
from actor_forecast import *
class Tests(unittest.TestCase):
    def test_population(self):
        rng=np.random.default_rng(1);rows=[]
        for i in range(100):
            n=int(rng.integers(7));u=int(rng.integers(7-n));v=int(rng.integers(n+1));rows.append([i%4,0,2,1,i%2,n,0,u,v,n+u-v,3])
        a=np.array(rows);pred=population_rates(a);ref=fit(a)
        for n in range(7):
            for p in (0,1):np.testing.assert_allclose(occupancy(n,product(n,*pred(1,p,n,0))),ref(1,p,n,0)['history_matched_product'],atol=1e-12)
    def test_heterogeneity(self):
        p=np.array([.1,.2,.3,.4,.5,.6]);prev=np.array([0,0,0,1,1,1]);q=actor_law(p,prev);m=matched(p,prev);self.assertAlmostEqual(q@np.arange(7),m@np.arange(7));self.assertAlmostEqual(q.sum(),1); from forecast import COST; self.assertAlmostEqual((q-m)@COST,-.5*sum(((p[prev==v]-p[prev==v].mean())**2).sum() for v in (0,1)))
    def test_no_future(self):
        rng=np.random.default_rng(4);x=rng.integers(2,size=(40,6));y=x.copy();y[20:]=1-y[20:];f=lambda *k:np.array([.2,.3]);a,b=block(x,1,f);c,d=block(y,1,f);np.testing.assert_array_equal(a[:18],c[:18]);np.testing.assert_array_equal(b[:18],d[:18]);self.assertTrue(np.isfinite(a).all())
    def test_update(self):
        base=np.full(6,.2);z=np.zeros((6,len(GRID)));a,p=step(base,np.zeros(6),z);b,_=step(base,np.zeros(6),z+np.log(p));self.assertTrue((b>a).all())
if __name__=='__main__':unittest.main()
