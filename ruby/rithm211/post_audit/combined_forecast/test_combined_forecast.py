import unittest,numpy as np
from combined_forecast import calibrate,tilt,S,predict_sessions
class Tests(unittest.TestCase):
 def test_calibration(self):
  p=np.tile(np.ones(7)/7,(12,1));y=np.tile([2,3,4],4);t,b=calibrate(p,y);q=tilt(p,t);self.assertLess(t,0);np.testing.assert_allclose(q@S,p@S,atol=1e-10);self.assertLess(b,0)
 def test_overlap(self):
  with self.assertRaisesRegex(ValueError,'overlap'):predict_sessions(np.empty((0,11)),{},[1,2],[2],1)
if __name__=='__main__':unittest.main()
