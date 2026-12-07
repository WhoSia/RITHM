import unittest, numpy as np, itertools
from forecast import *
class Tests(unittest.TestCase):
    def test_same_mean(self):
        for n in range(7):
            z=np.arange(1,(7-n)*(n+1)+1,dtype=float).reshape(7-n,n+1);z/=z.sum();w=product(n,*means(n,z));a=occupancy(n,z);b=occupancy(n,w);self.assertAlmostEqual(a@np.arange(7),b@np.arange(7));self.assertAlmostEqual((a-b)@COST,.5*((a-b)@np.arange(7)**2))
    def test_occupancy(self):
        for n in range(7):
            for u,v in itertools.product(range(7-n),range(n+1)):
                z=np.zeros((7-n,n+1));z[u,v]=1;self.assertEqual(occupancy(n,z).argmax(),n+u-v)
    def test_empty_cells(self):
        p=fit(np.empty((0,11),dtype=int))
        for n in range(7):
            for a in p(1,0,n,0).values():self.assertAlmostEqual(a.sum(),1);self.assertTrue((a>0).all())
    def test_score(self):self.assertAlmostEqual(score(np.ones(7)/7,0)[0],np.log(7))
    def test_hash(self):
        import tempfile
        with tempfile.NamedTemporaryFile() as f:
            with self.assertRaisesRegex(ValueError,'hash'):load(f.name)
if __name__=='__main__':unittest.main()
