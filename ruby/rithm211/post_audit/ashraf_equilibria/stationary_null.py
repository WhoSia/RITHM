"""Parametric Monte Carlo of the fixed, independent mixed Nash profile null.
Not a test of all repeated-game equilibria; assumes 50 iid post-treatment actor vectors.
Use the reported 50 transitions as an upper bound on the 49 internal switches; no stationarity assumption on round 50.
"""
import json
import numpy as np
from scipy.stats import beta
N=20000
SEED=20261207
rng=np.random.default_rng(SEED)
x=json.load(open('results.json'))
thresholds=np.array([r['gap']['value'] for r in x['observed']])
# All gap values are integer multiples of 1/1250: compare integers.
thresholds_int=np.rint(thresholds*1250).astype(int)
records=[]
for profile in x['profiles']:
    k=profile['k']; p=profile['p']['value']
    # Draw occupancy of mixed actors at t=1..50; given successive counts,
    # overlap is hypergeometric because independent random subsets are uniform.
    counts=rng.binomial(k,1-p,size=(N,50))
    prev,cur=counts[:,:-1],counts[:,1:]
    overlap=rng.hypergeometric(prev,k-prev,cur)
    w=(prev+cur-2*overlap).sum(axis=1)
    summ=counts.sum(axis=1); sq=(counts**2).sum(axis=1)
    gap_int=50*sq-summ**2-25*w # 1250*(2 Var(S) - internal switches/50)
    hits=(gap_int[:,None]>=thresholds_int[None,:]).sum(axis=0)
    records.append({'m':profile['m'],'s':profile['s'],'hits':hits.tolist()})
# Simultaneous one-sided upper confidence limits for simulation error only.
alpha=.05/(len(records)*len(thresholds))
hits=np.array([r['hits'] for r in records]); upper=beta.ppf(1-alpha,hits+1,N-hits)
upper[hits==N]=1
idx=hits.argmax(axis=0)
summary=[{'session':i+1,'threshold':float(thresholds[i]),'max_mc_tail':float(hits[idx[i],i]/N),'max_mc_upper':float(upper[:,i].max()),'max_profile':[records[idx[i]]['m'],records[idx[i]]['s']]} for i in range(len(thresholds))]
print(json.dumps({'seed':SEED,'replicates_per_profile':N,'simultaneous_confidence':.95,'profiles':records,'summary':summary,'max_gap_selection_bonferroni_upper':min(1,10*summary[5]['max_mc_upper'])},indent=2))
