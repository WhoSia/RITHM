"""Replay the fixed-policy/fixed-prior matched actor-budget certificate.
Requires Python 3, numpy, scipy; see original T45 certificate assumptions.
This verifies a synthetic decision model, not a human experiment.
"""
import json
from pathlib import Path
import numpy as np
from r66_t45_decision import exact_lower, risk_grid, DEN
from certify_t45 import validate, mesh_exact

def main():
    root=Path(__file__).resolve().parent
    r=json.loads((root/'matched_actor_40.json').read_text())
    q=np.array(r['policy'],dtype=np.int64)
    w=r['prior']
    assert q.shape==(41,21) and np.all(q>=0) and np.all(q.sum(1)==DEN)
    lower,_=exact_lower(1.,40,False,w)
    upper=validate(1.,40,False,q)+mesh_exact(1.,40,False,800,160)
    lo=lower.numerator*10**9//lower.denominator
    hi=-(-upper.numerator*10**9//upper.denominator)
    assert lo==r['lower_floor_1e9'] and hi==r['upper_ceil_1e9'],(lo,hi)
    grid,where=risk_grid(1.,40,False,q)
    assert abs(grid-r['grid'])<1e-12,(grid,r['grid'])
    print(f'PASS fixed-policy marginal n=40: [{lo/1e9:.9f}, {hi/1e9:.9f}], grid {grid:.12f}')
if __name__=='__main__':main()
