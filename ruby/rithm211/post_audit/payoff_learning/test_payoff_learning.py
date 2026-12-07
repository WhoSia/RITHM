import unittest
import numpy as np
from scipy.optimize import check_grad
from payoff_learning import features,loss_grad,sequential,occupancy,scores,LOGW,NODES
class TestModel(unittest.TestCase):
    def test_future_invariance(self):
        rng=np.random.default_rng(4);r=rng.integers(2,size=(10,6));p=rng.normal(6,2,r.shape);inf=np.array([1,0,1,0,1,0]);a,d=features(r,p,inf,2);r[5:]=1-r[5:];p[5:]+=5;b,e=features(r,p,inf,2);np.testing.assert_array_equal(a[:,:4],b[:,:4]);np.testing.assert_array_equal(d[:,:4],e[:,:4])
    def test_uninformed_no_other_inputs(self):
        r=np.zeros((6,6),dtype=int);p=np.full((6,6),6.);inf=np.zeros(6,dtype=int);a,d=features(r,p,inf,1);r[:,1:]=1;p[:,1:]+=4;b,e=features(r,p,inf,1);np.testing.assert_array_equal(a[0],b[0]);np.testing.assert_array_equal(d[0],e[0])
    def test_gradient(self):
        rng=np.random.default_rng(1);x=rng.normal(size=(8,9,4));y=rng.integers(2,size=(8,9)).astype(bool);theta=np.array([-.3,.2,-.1,.5,.7]);self.assertLess(check_grad(lambda z:loss_grad(z,x,y,True)[0],lambda z:loss_grad(z,x,y,True)[1],theta),1e-5)
    def test_posterior_predict_before_observing(self):
        x=np.ones((2,6,1));y=np.array([[1]*6,[0]*6],dtype=bool);p=sequential(np.array([0.,1.]),x,y,True);self.assertAlmostEqual(p[0,0],.5);self.assertAlmostEqual(p[1,0],.5);self.assertGreater(p[0,1],.5);self.assertLess(p[1,1],.5)
        y[:,3:]=~y[:,3:];np.testing.assert_allclose(p[:,:4],sequential(np.array([0.,1.]),x,y,True)[:,:4])
    def test_likelihood_chain_identity(self):
        rng=np.random.default_rng(4);x=rng.normal(size=(3,7,2));y=rng.integers(2,size=(3,7)).astype(bool);theta=np.array([.2,-.4,.8]);p=sequential(theta,x,y,True);loss=loss_grad(theta,x,y,True,0)[0];self.assertAlmostEqual(loss,-np.log(np.where(y,p,1-p)).sum(),places=10)
    def test_occupancy(self):
        p=np.full((3,6,4),.5);q=occupancy(p);np.testing.assert_allclose(q,np.broadcast_to(np.array([1,6,15,20,15,6,1])/64,q.shape));np.testing.assert_allclose(q.sum(axis=-1),1)
if __name__=='__main__':unittest.main()
