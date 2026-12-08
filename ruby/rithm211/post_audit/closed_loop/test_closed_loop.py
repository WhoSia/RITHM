import unittest
import numpy as np
from closed_loop import reward,rollout,prefix_state,crps,score
class TestClosed(unittest.TestCase):
 def test_reward(self):
  r=np.array([[1,1,1,1,1,0],[1,1,1,1,0,0]]);v=np.full_like(r,11);np.testing.assert_array_equal(reward(r,v),[[6,6,6,6,6,9],[7]*6])
 def test_rollout_switch(self):
  r=np.array([[1,1,1,1,0,0]]*2);u=np.ones((2,6))*7;inf=np.zeros(6,bool);theta=np.zeros(11);v=np.ones((2,3,6))*11;z=np.zeros((2,6));sw=np.zeros_like(v);n,s=rollout(r,u,inf,1,theta,'context',.2,sw,v,z);np.testing.assert_array_equal(n,[[2,4,2]]*2);np.testing.assert_array_equal(s,np.ones((2,3)))
 def test_feedback(self):
  r=np.array([[1,1,1,1,0,0]]*2);u=np.ones((2,6))*7;inf=np.zeros(6,bool);theta=np.zeros(11);theta[6]=4;v=np.ones((1,3,6))*16;sw=np.full_like(v,.65);z=np.zeros((1,6));a,_=rollout(r,u,inf,1,theta,'context',.2,sw,v,z);b,_=rollout(r,u,inf,1,theta,'context',.2,sw,v-10,z);self.assertEqual(a[0,0],b[0,0]);self.assertNotEqual(a[0,1],b[0,1])
 def test_posterior(self):
  r=np.tile([1,1,1,1,0,0],(4,1));u=np.full((4,6),7.);th=np.r_[np.zeros(11),1.];q,s,w=prefix_state(r,u,np.zeros(6,bool),1,th,.2,True,False);self.assertTrue(np.allclose(w.sum(-1),1));self.assertTrue(np.all(w@__import__('payoff_learning').NODES<0))
 def test_crps(self):
  x=np.array([1.,3.,4.]);self.assertAlmostEqual(crps(x,2.),np.mean(abs(x-2))-.5*np.mean(abs(x[:,None]-x)))
 def test_perfect_score(self):
  r=np.tile([1,1,1,1,0,0],(5,1));np.testing.assert_allclose(score(np.full((3,3),4),np.zeros((3,3)),r,2),0)
if __name__=='__main__':unittest.main()
