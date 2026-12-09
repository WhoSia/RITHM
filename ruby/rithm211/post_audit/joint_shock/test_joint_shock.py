import unittest
import numpy as np
from joint_shock import PAT,components,fit_weights,score,pl
class TestJoint(unittest.TestCase):
    def test_marginals_and_normalization(self):
        rng=np.random.default_rng(12);p=rng.uniform(0,1,(100,6));a=rng.integers(2,size=p.shape);c=components(p,a)
        self.assertTrue((c>=0).all());np.testing.assert_allclose(c.sum(-1),1,atol=1e-14);np.testing.assert_allclose(c@PAT.astype(float),np.broadcast_to(p[:,None,:],(100,3,6)),atol=1e-14)
    def test_covariance_signs(self):
        p=np.full((1,6),.3);a=np.array([[0,1,0,1,0,1]]);c=components(p,a)[0];joint=c@(PAT[:,0]&PAT[:,1]);np.testing.assert_allclose(joint-.09,[0,.24**2,-.24**2],atol=1e-14)
    def test_independent_reference(self):
        rng=np.random.default_rng(2);p=rng.uniform(.1,.9,(20,6));a=rng.integers(2,size=p.shape);y=rng.integers(2,size=p.shape).astype(bool);s=score(components(p,a)[:,0],a,y);base=pl.scores(p[:, :,None],y[:,:,None],a[:,:,None])[:,0];np.testing.assert_allclose(s[:,1:3],base[:,1:3]);np.testing.assert_allclose(s[:,0]/6,base[:,0])
    def test_mixture_fit(self):
        c=components(np.full((1,6),.3),np.array([[0,1,0,1,0,1]]))[0];target=np.array([.3,.5,.2]);counts=np.round(10000*(target@c)).astype(int);w=fit_weights(np.repeat(c.T,counts,axis=0));np.testing.assert_allclose(w,target,atol=.025)
if __name__=='__main__':unittest.main()
