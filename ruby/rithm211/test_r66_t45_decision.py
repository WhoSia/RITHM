import unittest, json
from fractions import Fraction as F
import numpy as np
from r66_t45_decision import *
from certify_t45 import I,iv,validate,mesh_exact
class TestT45(unittest.TestCase):
    def test_exact_fiber_and_law(self):
        for i in range(119):
            u,v=exact_world(i,16,6)
            self.assertGreaterEqual(v,(19*u*u-80*u+100)/3)
            self.assertLessEqual(v,(-2*u*u+61*u-128)/3)
        u,v=fiber(8,4)
        for d in [0,.25,.5,1]:
            for j in [False,True]:
                p=law(d,u,v,j);self.assertTrue((p>=0).all());np.testing.assert_allclose(prob(p,outcomes(5,j)).sum(1),1,atol=1e-13)
    def test_fraction_interval(self):
        for a in [F(-2,7),F(1,13),F(19,7)]:
            for b in [F(1,7),F(10,3)]:
                for result,exact in [(iv(a)+iv(b),a+b),(iv(a)-iv(b),a-b),(iv(a)*iv(b),a*b),(iv(a)/iv(b),a/b)]:
                    self.assertLessEqual(F.from_float(float(result.l)),exact);self.assertGreaterEqual(F.from_float(float(result.h)),exact)
    def test_policy_and_certificate(self):
        pol=json.loads(Path('R66_T45_POLICIES.json').read_text());results=json.loads(Path('R66_T45_CERTIFICATES.json').read_text())
        for k,p in pol.items():
            q=np.array(p['q']);self.assertTrue((q>=0).all());self.assertTrue((q.sum(1)==DEN).all());self.assertEqual(sum(p['prior']),DEN)
        for r in results:
            self.assertLessEqual(r['lower'],r['upper']);self.assertGreaterEqual(r['upper_ceil_1e9']/1e9,r['upper'])
        r={i['key']:i for i in results}
        self.assertLess(r['1_20_1']['upper'],r['1_20_0']['lower']);self.assertLess(r['1_20_1']['upper'],r['0_0_0']['lower'])
        p=pol['1_5_1'];a=validate(1,5,True,np.array(p['q']),8,4);b,_=risk_grid(1,5,True,np.array(p['q']),8,4)
        self.assertGreaterEqual(float(a),b-1e-14)
        self.assertGreater(mesh_exact(1,20,True,800,160),0)
if __name__=='__main__':unittest.main()
