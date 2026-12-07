import unittest,numpy as np
from linked_budget import block
class Tests(unittest.TestCase):
 def test_future_and_permutation(self):
  x=np.random.default_rng(3).integers(2,size=(40,6));f=lambda *k:np.array([.2,.3]);a,y=block(x,1,f,4);b,_=block(x[:,[2,0,1,3,5,4]],1,f,4);np.testing.assert_allclose(a,b,atol=1e-14);z=x.copy();z[20:]=1-z[20:];c,_=block(z,1,f,4);np.testing.assert_array_equal(a[:19],c[:19]);np.testing.assert_allclose(a.sum(2),1);self.assertTrue((a>0).all())
 def test_budget(self):
  x=np.random.default_rng(5).integers(2,size=(40,6));f=lambda *k:np.array([.2,.3]);a,_=block(x,1,f,1);b,_=block(x,1,f,8);np.testing.assert_array_equal(a[:,0],b[:,0]);np.testing.assert_array_equal(a[:2],b[:2]);self.assertGreater(np.max(abs(a[2:,1]-b[2:,1])),0)
if __name__=='__main__':unittest.main()
