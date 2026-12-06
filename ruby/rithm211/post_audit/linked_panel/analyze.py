"""Restricted source replay: exports only treatment-level aggregates and test statistics."""
import hashlib, json, zipfile, sys
from pathlib import Path
import numpy as np
import pandas as pd
SHA='e6adce2da4d1c01455e912aa15144f192108394cbec0bd7f767e2732dcec9953'
KEY=['session','Group','section','trt']
METRICS=['gap','cross','own_lag','drift','switch','cost','cross_cyclic','own_cyclic','cost_location','cost_individual_var','cost_cross']

def decompose(x):
    x=np.asarray(x,dtype=np.int64)
    assert x.ndim==2 and len(x)>=2 and np.isin(x,[0,1]).all()
    a,b=x[:-1],x[1:]; n=len(a)
    def var_num(y): return n*(y*y).sum(axis=0)-y.sum(axis=0)**2
    va,vb=var_num(a.sum(1)),var_num(b.sum(1))
    individual=var_num(a).sum()+var_num(b).sum()
    cross=va+vb-individual
    own=2*(n*(a*b).sum()-(a.sum(0)*b.sum(0)).sum())
    drift=-((b.sum(0)-a.sum(0))**2).sum()
    w=np.abs(a-b).sum()
    gap=va+vb-n*w
    assert gap==cross+own+drift
    return np.array([gap,cross,own,drift,n*w],dtype=float)/n**2

def cyclic(x):
    v=x-x.mean(0)
    cross=2*(np.var(x.sum(1))-np.var(x,axis=0).sum())
    own=2*(v*np.roll(v,1,axis=0)).mean(axis=0).sum()
    assert np.isclose(cross+own,2*np.var(x.sum(1))-np.abs(x-np.roll(x,1,axis=0)).sum(1).mean())
    return cross,own

def run(path):
    assert hashlib.sha256(Path(path).read_bytes()).hexdigest()==SHA
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        d=pd.read_csv(z.open('data_task_all_switch_230705.csv'),usecols=KEY+['Period','ID','RouteA','NumA','Cost','switch','Informed'])
    d=d[(d.trt<=3)&(d.Period>=1)&(~d.session.isin([101,2]))&(d.section<=4)]
    assert len(d)==34560 and d.session.nunique()==24
    rows=[]; blocks=[]
    for key,g in d.groupby(KEY):
        x=g.pivot(index='Period',columns='ID',values='RouteA').sort_index()
        assert x.shape==(40,6) and x.index.tolist()==list(range(1,41))
        assert (g.groupby('Period').NumA.nunique()==1).all()
        assert np.array_equal(x.sum(1),g.groupby('Period').NumA.first())
        assert np.array_equal(np.abs(np.diff(x.values,axis=0)).sum(1),g[g.Period>1].groupby('Period').switch.sum())
        cost=g.groupby('Period').Cost.mean().to_numpy()
        assert np.allclose(cost,4+.5*(x.sum(1).to_numpy()-4)**2) # expected? individual cost average formula verify
        for phase,sub,cs in [('all',x.values,cost),('early',x.values[:10],cost[:10]),('late',x.values[10:],cost[10:])]:
            vals=decompose(sub); cy=cyclic(sub)
            location=.5*(sub.sum(1).mean()-4)**2
            individual=.5*np.var(sub,axis=0).sum()
            cross_cost=cy[0]/4
            assert np.isclose(cs.mean(),4+location+individual+cross_cost)
            rows.append(dict(zip(KEY,key))|{'phase':phase}|dict(zip(METRICS,[*vals,cs.mean(),*cy,location,individual,cross_cost])))
        blocks.append((key,x.values))
    r=pd.DataFrame(rows)
    assert len(blocks)==144
    # equal session weighting: all treatment groups observed in each session
    sess=r.groupby(['session','trt','phase'])[METRICS].mean()
    agg=sess.groupby(['trt','phase']).mean()
    groupweighted=r.groupby(['trt','phase'])[METRICS].mean()
    rng=np.random.default_rng(20261207); ix=rng.integers(0,24,size=(20000,24))
    comparisons={}
    for phase in ['all','early','late']:
        z=sess.xs(phase,level='phase').unstack('trt')
        for t in [2,3]:
            diff=np.stack([z[(m,t)]-z[(m,1)] for m in METRICS],axis=1)
            bs=diff[ix].mean(1)
            comparisons[f'{phase}_{t}_vs_1']={m:{'mean':float(diff[:,i].mean()),'ci':np.quantile(bs[:,i],[.025,.975]).tolist(),'positive_sessions':int((diff[:,i]>0).sum())} for i,m in enumerate(METRICS)}
    # Compare full-minus-no phase change within the same session.
    z=sess.unstack(['trt','phase'])
    diff=np.stack([(z[(m,3,'late')]-z[(m,3,'early')])-(z[(m,1,'late')]-z[(m,1,'early')]) for m in METRICS],axis=1)
    bs=diff[ix].mean(1)
    comparisons['late_minus_early_3_vs_1']={m:{'mean':float(diff[:,i].mean()),'ci':np.quantile(bs[:,i],[.025,.975]).tolist(),'positive_sessions':int((diff[:,i]>0).sum())} for i,m in enumerate(METRICS)}
    order=[]
    for (sec,t,p),g in r.groupby(['section','trt','phase']):
        h=g.groupby('session')[METRICS].mean()
        order.append({'section':int(sec),'trt':int(t),'phase':p,'blocks':len(g),'sessions':len(h),**h.mean().to_dict()})
    # Same-person cyclic trajectory shifts preserve each person's marginal and cyclic switches.
    # A relative-phase null, NOT a causal or unconditional independence test.
    rr=np.random.default_rng(121207); reps=5000; nul=np.zeros((3,reps)); obs=np.zeros(3); count=np.zeros(3)
    for key,x in blocks:
        trt=key[-1]-1; centered=x-x.mean(0); t=len(x)
        sh=rr.integers(t,size=(reps,1,6)); pos=(np.arange(t)[None,:,None]+sh)%t
        shifted=centered[pos,np.arange(6)[None,None,:]]
        cross=2*((shifted.sum(2)**2).mean(1)-(centered**2).sum()/t)
        nul[trt]+=cross;obs[trt]+=cyclic(x)[0];count[trt]+=1
    phase_null={str(t+1):{'observed':float(obs[t]/count[t]),'null_mean':float(nul[t].mean()/count[t]),'null_q025_q975':(np.quantile(nul[t],[.025,.975])/count[t]).tolist(),'tail_ge':float((1+(nul[t]>=obs[t]-1e-12).sum())/(reps+1))} for t in range(3)}
    return {'source_sha256':SHA,'choices':len(d),'blocks':len(blocks),'sessions':24,'metrics':METRICS,'equal_session':{f'{t}_{p}':row.to_dict() for (t,p),row in agg.iterrows()},'equal_block':{f'{t}_{p}':row.to_dict() for (t,p),row in groupweighted.iterrows()},'paired_session_bootstrap':comparisons,'cyclic_phase_null':phase_null,'order_strata':order,'informed_by_treatment':d.groupby('trt').Informed.mean().to_dict()}

if __name__=='__main__':
    out=run(sys.argv[1]);print(json.dumps(out,indent=2,sort_keys=True))
