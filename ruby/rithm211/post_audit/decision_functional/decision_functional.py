"""Decision-specific cost forecast audit on the previous nested session folds."""
import json,sys
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'linked_budget'))
from linked_budget import panels,predict_sessions,tilt,train_tilt,COST,SHA
SUPPORT=np.unique(COST)
NAMES=('population','population_tilt','stable','stable_tilt')

def cost_quantile(p,q=.5):
    p=np.asarray(p)
    if p.ndim!=2 or p.shape[1]!=len(COST) or not np.all(np.isfinite(p)) or np.any(p<0) or not np.allclose(p.sum(axis=1),1) or not 0<q<1:
        raise ValueError('invalid cost law or quantile')
    mass=np.stack([p[:,COST==v].sum(1) for v in SUPPORT],axis=1)
    return SUPPORT[(np.cumsum(mass,axis=1)<q-1e-14).sum(1)]

def calibrated(p,y):
    truth=COST[y]; mu=p@COST; med=cost_quantile(p)
    return train_tilt(p,np.eye(7)[y]),float(np.mean(truth-mu)),float(np.median(truth-med))

def run(path):
    rows,ps=panels(path); sessions=np.unique(rows[:,0]); folds=[sessions[i::6] for i in range(6)]; cache={}; by=[]; chosen=[]
    for i,test in enumerate(folds):
        cal={}
        for j,valid in enumerate(folds):
            if i==j:continue
            k=tuple(sorted((i,j)))
            if k not in cache:
                ex=np.concatenate((test,valid));cache[k]=predict_sessions(rows,ps,sessions[~np.isin(sessions,ex)],ex,1)
            cal.update({s:cache[k][s] for s in valid})
        if set(cal)&set(test):raise ValueError('outer test in calibration')
        p=np.concatenate([x[0] for x in cal.values()]); y=np.concatenate([x[1] for x in cal.values()]); tp,bp,mp=calibrated(p[:,0],y); ts,bs,ms=calibrated(p[:,1],y)
        chosen.append([tp,ts,bp,bs,mp,ms])
        held=predict_sessions(rows,ps,sessions[~np.isin(sessions,test)],test,1)
        for ss,(p,y) in held.items():
            truth=COST[y]; laws=[p[:,0],tilt(p[:,0],tp),p[:,1],tilt(p[:,1],ts)]; predictions={}
            for name,law in zip(NAMES,laws):
                predictions[name+'_mean']=law@COST;predictions[name+'_median']=cost_quantile(law)
            for name,law,b,m in [('population',laws[0],bp,mp),('stable',laws[2],bs,ms)]:
                predictions[name+'_mean_residual']=np.clip(law@COST+b,SUPPORT[0],SUPPORT[-1]);predictions[name+'_median_residual']=np.clip(cost_quantile(law)+m,SUPPORT[0],SUPPORT[-1])
            by.append({name:np.array([np.mean((a-truth)**2),np.mean(abs(a-truth)),np.mean(a-truth)]) for name,a in predictions.items()})
    names=list(by[0]); a=np.array([[r[n] for n in names] for r in by]);rng=np.random.default_rng(20261208); ix=rng.integers(len(a),size=(4000,len(a)));metrics=['mse','mae','bias']; contrasts={}
    for x,y in [(n+'_median',n+'_mean') for n in NAMES]+[('stable_median','population_tilt_median'),('stable_tilt_median','stable_median'),('stable_median_residual','stable_median'),('stable_median','stable_mean_residual')]:
        d=a[:,names.index(x)]-a[:,names.index(y)]; ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0);contrasts[x+' minus '+y]={m:{'delta':float(d[:,k].mean()),'ci':ci[:,k].tolist(),'sessions_better':int((d[:,k]<0).sum())} for k,m in enumerate(metrics[:2])}
    return {'source_sha256':SHA,'sessions':len(sessions),'targets':len(rows),'scores':{n:dict(zip(metrics,a[:,j].mean(0).tolist())) for j,n in enumerate(names)},'contrasts':contrasts,'calibration_means':np.mean(chosen,axis=0).tolist(),'scope':'Same nested 6 outer / 5 inner session folds as combined_forecast. Cost median uses pushed-forward cost law, not cost at occupancy median. Fixed OOF score bootstrap; exploratory reused source, no independent cohort or causal policy claim; observer inputs.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
