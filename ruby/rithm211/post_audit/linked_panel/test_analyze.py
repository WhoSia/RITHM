import itertools, unittest
import numpy as np
from analyze import decompose, cyclic

class TestDecomposition(unittest.TestCase):
    def test_exhaustive(self):
        for bits in itertools.product([0,1],repeat=8):
            x=np.array(bits).reshape(4,2)
            a,b=x[:-1],x[1:]
            def cov(u,v): return np.mean((u-u.mean())*(v-v.mean()))
            target=[np.var(a.sum(1))+np.var(b.sum(1))-np.abs(b-a).sum(1).mean(),2*(cov(a[:,0],a[:,1])+cov(b[:,0],b[:,1])),2*sum(cov(a[:,i],b[:,i]) for i in range(2)), -sum((b.mean(0)-a.mean(0))**2),np.abs(b-a).sum(1).mean()]
            np.testing.assert_allclose(decompose(x),target,atol=1e-12)
            c,o=cyclic(x)
            self.assertAlmostEqual(c+o,2*np.var(x.sum(1))-np.abs(x-np.roll(x,1,axis=0)).sum(1).mean())
    def test_phase_null_exact(self):
        x=np.array([[0,1],[1,0],[1,1],[0,0]])
        vals=[]
        for i,j in itertools.product(range(4),repeat=2):
            shifted=np.stack([np.roll(x[:,0],i),np.roll(x[:,1],j)],1)
            c,o=cyclic(shifted); vals.append(c)
            self.assertAlmostEqual(o,cyclic(x)[1])
        self.assertAlmostEqual(np.mean(vals),0)
    def test_invalid(self):
        for x in [[[0,1]],[[0,2],[1,0]]]:
            with self.assertRaises(AssertionError):decompose(x)
if __name__=='__main__':unittest.main()
