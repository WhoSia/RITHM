"""Existing authorized panel only. No individual or group rows in output."""
import sys, json, hashlib, zipfile
from pathlib import Path
import numpy as np
import pandas as pd
SHA='e6adce2da4d1c01455e912aa15144f192108394cbec0bd7f767e2732dcec9953'

def cross_cost(x):
    return .5*(np.var(x.sum(1))-np.var(x,axis=0).sum())

def split_cross(x,width):
    if len(x)%width: raise ValueError('equal windows required')
    bins=x.reshape(-1,width,x.shape[1]); within=np.mean([cross_cost(b) for b in bins]); between=cross_cost(bins.mean(1)); total=cross_cost(x)
    if not np.isclose(total,within+between,atol=1e-12): raise ValueError('decomposition failure')
    return total,within,between

def load(path):
    if hashlib.sha256(Path(path).read_bytes()).hexdigest()!=SHA: raise ValueError('source hash mismatch')
    with zipfile.ZipFile(path) as z:
        if z.testzip() is not None: raise ValueError('zip corrupt')
        d=pd.read_csv(z.open('data_task_all_switch_230705.csv'),usecols=['session','Group','section','trt','Period','ID','RouteA','Cost','NumA'])
    d=d[(d.trt<=3)&(d.Period>=1)&(~d.session.isin([101,2]))&(d.section<=4)]
    if len(d)!=34560 or d.session.nunique()!=24: raise ValueError('source filter mismatch')
    rows=[]
    rosters={}
    for key,g in d.groupby(['session','Group','section','trt']):
        x=g.pivot(index='Period',columns='ID',values='RouteA').sort_index()
        if x.shape!=(40,6) or x.index.tolist()!=list(range(1,41)) or not np.isin(x,[0,1]).all(): raise ValueError('panel shape')
        roster=tuple(x.columns)
        if key[:2] in rosters and rosters[key[:2]]!=roster: raise ValueError('actor roster changed')
        rosters[key[:2]]=roster
        x=x.to_numpy(); c=g.groupby('Period').Cost.mean().to_numpy()
        if not np.allclose(c,4+.5*(x.sum(1)-4)**2) or not np.array_equal(x.sum(1),g.groupby('Period').NumA.first()): raise ValueError('cost or occupancy')
        a=dict(zip(['session','group','section','trt'],key))
        for phase,xx,cc in [('early',x[:10],c[:10]),('late',x[10:],c[10:])]:
            cross,within,between=split_cross(xx,5)
            a.update({phase+'_cost':float(cc.mean()),phase+'_cross':cross,phase+'_within':within,phase+'_between':between})
        rows.append(a)
    b=pd.DataFrame(rows).sort_values(['session','group','section']); b['prev']=b.groupby(['session','group']).trt.shift().fillna(0).astype(int)
    seq=b.groupby(['session','group']).trt.agg(lambda v:''.join(map(str,v)))
    if len(seq)!=48 or set(seq)!=set(['123','132','213','231','312','321']): raise ValueError('sequence')
    if seq.groupby('session').nunique().max()!=1: raise ValueError('sequence assigned within session')
    b['seq']=[seq.loc[(s,g)] for s,g in zip(b.session,b.group)]; b['phase_change']=b.late_cost-b.early_cost
    return b

def regression(s,cols,carry):
    # All within-session effects removed; equal session weight (one row per section).
    X=np.column_stack([(s.trt==2),(s.trt==3),(s.section==3),(s.section==4)]+ ([(s.prev==2),(s.prev==3)] if carry else [])).astype(float)
    Y=s[cols].to_numpy(dtype=float,copy=True); X=X.reshape(-1,3,X.shape[1]);Y=Y.reshape(-1,3,len(cols));X-=X.mean(1,keepdims=True);Y-=Y.mean(1,keepdims=True)
    X=X.reshape(-1,X.shape[-1]);Y=Y.reshape(-1,Y.shape[-1]); coef,_,rank,_=np.linalg.lstsq(X,Y,rcond=None)
    if rank!=X.shape[1]: raise ValueError('rank deficient')
    return coef[1]

def run(path):
    b=load(path);cols=['early_cost','late_cost','phase_change','early_cross','early_within','early_between','late_cross','late_within','late_between'];s=b.groupby(['session','seq','section','trt','prev'],as_index=False)[cols].mean().sort_values(['session','section'])
    p=s.pivot(index=['session','seq'],columns='trt',values=cols); diff=pd.DataFrame({c:p[(c,3)]-p[(c,1)] for c in cols}); seq=diff.groupby('seq').mean(); first=s[s.section==2]; firsts=first.groupby('trt')[cols].mean(); raw=diff.mean(); standardized=seq.mean(); fe=regression(s,cols,False);carry=regression(s,cols,True)
    # Stratified session bootstrap, conditional on observed six sequence counts; not randomization inference.
    rng=np.random.default_rng(20261207); groups=[g.index.to_numpy() for _,g in s.groupby('session')]; ids=np.array([g[0] for g in groups]); strata=[np.flatnonzero(np.array([s.loc[i,'seq'] for i in ids])==q) for q in sorted(s.seq.unique())]; reps=4000; bs=[]
    # Work on a stable index; resampled session blocks remain contiguous even if repeated.
    for _ in range(reps):
        ix=np.concatenate([rng.choice(z,len(z),replace=True) for z in strata]); sample=s.loc[np.concatenate([groups[i] for i in ix])]; bs.append(regression(sample,cols,True))
    ci=np.quantile(bs,[.025,.975],axis=0)
    # First exposure is between sessions, not a paired contrast.
    aa=first[first.trt==3][cols].to_numpy(); nn=first[first.trt==1][cols].to_numpy()
    fb=aa[rng.integers(len(aa),size=(reps,len(aa)))].mean(1)-nn[rng.integers(len(nn),size=(reps,len(nn)))].mean(1)
    fci=np.quantile(fb,[.025,.975],axis=0)
    loo=np.array([regression(s[s.session!=i],cols,True) for i in s.session.unique()]);
    def pack(v):return dict(zip(cols,map(float,v)))
    return {'source_sha256':SHA,'sessions':int(s.session.nunique()),'groups':int(b.groupby(['session','group']).ngroups),'blocks':len(b),'sequence_sessions':s.drop_duplicates('session').seq.value_counts().sort_index().to_dict(),'first_section_sessions':first.trt.value_counts().sort_index().to_dict(),'raw_paired':pack(raw),'sequence_standardized':pack(standardized),'section_adjusted':pack(fe),'section_and_previous_treatment_adjusted':pack(carry),'first_section_only':pack(firsts.loc[3]-firsts.loc[1]),'sequence_contrasts':{k:pack(v) for k,v in seq.iterrows()},'first_section_bootstrap_ci':{c:fci[:,i].tolist() for i,c in enumerate(cols)},'stratified_bootstrap_ci':{c:ci[:,i].tolist() for i,c in enumerate(cols)},'leave_one_session_out_range':{c:[float(loo[:,i].min()),float(loo[:,i].max())] for i,c in enumerate(cols)},'scope':'Exploratory reused panel. Additive section and previous-treatment effects, not causal mediation or randomized inference. Five-period subwindows remove between-bin mean covariance only; no latent state identified.'}
if __name__=='__main__': print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True))
