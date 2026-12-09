"""Exact permutation of realized frailty, not merely posterior distributions."""
import sys,json
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'posterior_linkage'))
import posterior_linkage as link
MODES=('linked','stratified_exact','unrestricted_exact','prior')
def draw(w,theta,inf,route,zu,noise,mode):
    if mode in ('linked','prior'):return link.draw_z(w,theta,inf,route,zu,noise,mode)
    if mode not in MODES:raise ValueError(mode)
    z,_=link.draw_z(w,theta,inf,route,zu,noise,'linked')
    keys=2*inf.astype(int)+route if mode=='stratified_exact' else np.zeros(6,int)
    idx=link.permutation(keys,noise)
    return np.take_along_axis(z,idx,axis=1),idx

def run(path):
    out=link.run(path,modes=MODES,draw=draw)
    out['scope']='Same held-out session, prefix 10, two 128-replicate seeds, fixed alpha and reward assumptions as posterior_linkage. Draw realized linked frailties first, then permute within route x information strata or unrestricted within group; exact multiset preserved per replicate. Q, history and all other initial states held fixed; same choice and value draws. Equal sessions, fixed OOF descriptive bootstrap; same-source exploration, no causal or equivalence claim.'
    return out
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
