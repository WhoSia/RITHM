import unittest
import numpy as np
from exact_linkage import draw,link
class TestExact(unittest.TestCase):
    def test_exact_multiset_and_strata(self):
        rng=np.random.default_rng(2);w=rng.dirichlet(np.ones(len(link.pl.NODES)),size=6);theta=np.r_[np.zeros(12),.9];inf=np.array([1,1,0,0,1,0],bool);route=np.array([1,1,0,0,0,1]);zu=rng.random((100,6));noise=rng.random((100,6));z,_=draw(w,theta,inf,route,zu,noise,'linked')
        for mode in ('stratified_exact','unrestricted_exact'):
            v,idx=draw(w,theta,inf,route,zu,noise,mode);np.testing.assert_array_equal(np.sort(v,axis=1),np.sort(z,axis=1));np.testing.assert_array_equal(v,np.take_along_axis(z,idx,axis=1));self.assertTrue((idx!=np.arange(6)).any())
            if mode=='stratified_exact':
                keys=2*inf.astype(int)+route;np.testing.assert_array_equal(keys[idx],np.broadcast_to(keys,idx.shape))
    def test_old_modes_unchanged(self):
        rng=np.random.default_rng(3);w=rng.dirichlet(np.ones(len(link.pl.NODES)),size=6);theta=np.r_[np.zeros(12),.9];inf=np.ones(6,bool);route=np.zeros(6,int);u=rng.random((10,6))
        for mode in ('linked','prior'):
            for a,b in zip(draw(w,theta,inf,route,u,u,mode),link.draw_z(w,theta,inf,route,u,u,mode)):np.testing.assert_array_equal(a,b)
if __name__=='__main__':unittest.main()
