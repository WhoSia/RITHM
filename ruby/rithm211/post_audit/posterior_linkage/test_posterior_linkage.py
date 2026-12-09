import unittest
import numpy as np
from posterior_linkage import permutation,draw_z,posterior,rollout,score,pl

class TestLinkage(unittest.TestCase):
    def test_permutation_bijection_and_stratum(self):
        keys=np.array([0,0,1,1,2,3]);idx=permutation(keys,np.random.default_rng(1).random((500,6)));np.testing.assert_array_equal(np.sort(idx,axis=1),np.broadcast_to(np.arange(6),idx.shape));np.testing.assert_array_equal(keys[idx],np.broadcast_to(keys,idx.shape));self.assertTrue((idx[:,:4]!=np.arange(4)).any());np.testing.assert_array_equal(idx[:,4:],np.broadcast_to([4,5],(500,2)))
    def test_multiset_preserved(self):
        w=np.arange(6*len(pl.NODES)).reshape(6,-1);idx=permutation(np.array([0,1,0,1,0,1]),np.random.default_rng(4).random((12,6)));np.testing.assert_array_equal(np.sort(w[idx],axis=1),np.broadcast_to(np.sort(w,axis=0),(12,)+w.shape))
    def test_prior_and_linked_identity(self):
        rng=np.random.default_rng(3);w=np.broadcast_to(np.exp(pl.LOGW),(6,len(pl.NODES)));theta=np.r_[np.zeros(12),.9];inf=np.array([1,1,0,0,1,0],bool);r=np.array([1,0,1,0,1,0]);u=rng.random((32,6));noise=rng.random((32,6));z,idx=draw_z(w,theta,inf,r,u,noise,'linked');b,j=draw_z(w,theta,inf,r,u,noise,'prior');np.testing.assert_array_equal(z,b);np.testing.assert_array_equal(idx,j)
    def test_posterior_normalizes(self):
        rng=np.random.default_rng(7);r=rng.integers(2,size=(10,6));u=rng.normal(6,1,r.shape);w=posterior(r,u,np.ones(6,bool),3,np.r_[np.zeros(12),1.]);np.testing.assert_allclose(w.sum(axis=-1),1);self.assertTrue((w>0).all())
    def test_equal_posteriors_all_modes(self):
        rng=np.random.default_rng(5);r=rng.integers(2,size=(10,6));u=rng.uniform(1,10,r.shape);inf=np.ones(6,bool);theta=np.r_[np.zeros(12),.9];w=np.broadcast_to(np.exp(pl.LOGW),(6,len(pl.NODES)));sw=rng.random((16,30,6));v=rng.uniform(6,16,sw.shape);zu=rng.random((16,6));noise=rng.random((16,6));a,s,_=rollout(r,u,inf,3,theta,w,sw,v,zu,noise,'linked');b,t,_=rollout(r,u,inf,3,theta,w,sw,v,zu,noise,'stratified');np.testing.assert_array_equal(a,b);np.testing.assert_array_equal(s,t)
    def test_score_perfect(self):
        r=np.tile([1,1,1,1,0,0],(40,1));n=np.full((16,30),4);s=np.zeros((16,30));np.testing.assert_array_equal(score(n,s,r,10),np.zeros(5))
if __name__=='__main__':unittest.main()
