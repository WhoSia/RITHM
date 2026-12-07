import unittest, itertools, numpy as np, pandas as pd
from order_audit import split_cross, regression, load
class Tests(unittest.TestCase):
    def test_exact_binary_panels(self):
        for bits in itertools.product((0,1),repeat=8):
            x=np.array(bits).reshape(4,2)
            total,within,between=split_cross(x,2)
            cov=lambda a:np.mean(a[:,0]*a[:,1])-a[:,0].mean()*a[:,1].mean()
            self.assertAlmostEqual(total,cov(x));self.assertAlmostEqual(within,(cov(x[:2])+cov(x[2:]))/2);self.assertAlmostEqual(between,cov(x.reshape(2,2,2).mean(1)))
    def test_common_mean_change(self):
        x=np.array([[0,0],[0,0],[1,1],[1,1]])
        self.assertEqual(split_cross(x,2),(.25,0,.25))
    def test_regression(self):
        rows=[]
        for i,seq in enumerate(itertools.permutations([1,2,3])):
            prev=0
            for sec,t in enumerate(seq,2):
                rows.append(dict(session=i,section=sec,trt=t,prev=prev,y=10*i+2*(t==2)+3*(t==3)+4*(sec==3)-5*(sec==4)+7*(prev==2)-6*(prev==3)))
                prev=t
        self.assertAlmostEqual(regression(pd.DataFrame(rows),['y'],True)[0],3)
        with self.assertRaises(ValueError):regression(pd.DataFrame(rows[:3]),['y'],True)
    def test_unequal_windows(self):
        with self.assertRaises(ValueError):split_cross(np.zeros((4,2)),3)
    def test_hash_rejection(self):
        import tempfile
        with tempfile.NamedTemporaryFile() as f:
            with self.assertRaisesRegex(ValueError,'source hash mismatch'):load(f.name)
if __name__=='__main__':unittest.main()
