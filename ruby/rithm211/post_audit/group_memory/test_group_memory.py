import itertools, unittest
import numpy as np
from group_memory import forward, predict, probabilities, observed_emission, train, score, PAT

class TestMemory(unittest.TestCase):
    def test_forward_exact(self):
        e=np.array([[[.2,.7],[.3,.8],[.9,.1]]]);stay=.8
        _,pr=forward(e,stay)
        exact=sum(.5*np.prod([e[0,t,k] for t,k in enumerate(path)])*np.prod([stay if x==y else 1-stay for x,y in zip(path,path[1:])]) for path in itertools.product(range(2),repeat=3))
        self.assertAlmostEqual(np.prod(pr),exact,places=14)
    def test_future_invariance(self):
        rng=np.random.default_rng(1);p=rng.uniform(.05,.9,(3,8,6));a=rng.integers(2,size=p.shape);y=rng.integers(2,size=p.shape).astype(bool);old=predict(p,a,y,.8,.9,'switch')[0];y[:,4:]=~y[:,4:];new=predict(p,a,y,.8,.9,'switch')[0];np.testing.assert_array_equal(old[:,:5],new[:,:5])
    def test_iid_marginals(self):
        rng=np.random.default_rng(2);p=rng.uniform(.01,.99,(2,8,6));a=rng.integers(2,size=p.shape);y=rng.integers(2,size=p.shape).astype(bool)
        for direction in ('switch','destination'):
            law,m,_,_=predict(p,a,y,.95,.5,direction);np.testing.assert_allclose(m,p,atol=1e-15);np.testing.assert_allclose(law@PAT,m,atol=1e-14);np.testing.assert_allclose(law.sum(-1),1,atol=1e-14)
    def test_zero_amplitude(self):
        rng=np.random.default_rng(3);p=rng.uniform(.01,.99,(2,8,6));a=rng.integers(2,size=p.shape);y=rng.integers(2,size=p.shape).astype(bool)
        np.testing.assert_allclose(predict(p,a,y,0,.9,'switch')[0],predict(p,a,y,0,.5,'destination')[0],atol=1e-14)
    def test_markov_updates(self):
        p=np.full((1,3,6),.3);a=np.zeros_like(p,dtype=int);y=np.ones_like(p,dtype=bool);_,m,prior,_=predict(p,a,y,.8,.9,'switch');self.assertGreater(prior[0,1,1],.5);self.assertGreater(m[0,1,0],.3)
    def test_synthetic_recovery(self):
        rng=np.random.default_rng(4);p=np.full((200,38,6),.35);a=np.zeros_like(p,dtype=int);z=rng.integers(2,size=200);y=[]
        for t in range(38):
            q=.35+(2*z-1)*.7*.35;y.append(rng.random((200,6))<q[:,None]);z=np.where(rng.random(200)<.85,z,1-z)
        amp,stay=train(p,a,np.stack(y,axis=1),'switch',True);self.assertAlmostEqual(amp,.7,delta=.06);self.assertAlmostEqual(stay,.85,delta=.05)
if __name__=='__main__':unittest.main()
