"""Mean-preserving low-dimensional occupancy forecasts; reuse pinned forecast loader."""
import sys,json
from collections import Counter
import numpy as np
from scipy.optimize import minimize_scalar
from scipy.special import softmax
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'forecast'))
from forecast import load,fit,score,COST,SHA
S=np.arange(7,dtype=float)
MODELS=('history_product','history_joint','phase_count','global_tilt','phase_tilt')

def tilt(p,theta):
    p=np.asarray(p,dtype=float)
    if p.ndim!=2 or p.shape[1]!=7 or np.any(p<=0) or not np.allclose(p.sum(1),1):raise ValueError('positive normalized laws required')
    if not np.isfinite(theta) or abs(theta)>1:raise ValueError('theta outside fixed bound')
    mu=p@S; x=S[None,:]-mu[:,None]; z=np.log(p)+theta*x*x
    lo=np.full(len(p),-64.);hi=-lo
    def law(b):return softmax(z+b[:,None]*x,axis=1)
    if np.any((law(lo)*x).sum(1)>0) or np.any((law(hi)*x).sum(1)<0):raise ValueError('mean not bracketed')
    for _ in range(48):
        mid=(lo+hi)/2; right=(law(mid)*x).sum(1)>0
        hi=np.where(right,mid,hi);lo=np.where(right,lo,mid)
    q=law((lo+hi)/2)
    if not np.allclose(q@S,mu,rtol=0,atol=1e-10):raise ValueError('mean preservation')
    return q

def train_tilt(p,counts):
    def loss(t):return -np.sum(counts*np.log(tilt(p,t)))/counts.sum()
    opt=minimize_scalar(loss,bounds=(-1,1),method='bounded',options={'xatol':1e-7})
    if not opt.success:raise RuntimeError('tilt optimization')
    return float(min([(loss(t),t) for t in (-1.,0.,1.,float(opt.x))])[1])

def forecast_fold(train,test):
    if set(train[:,0])&set(test[:,0]):raise ValueError('session overlap')
    f=fit(train,20)
    keys=sorted(set(tuple(r[3:7]) for r in np.concatenate([train,test])))
    idx={k:i for i,k in enumerate(keys)}; base=[f(*k) for k in keys]; p=np.array([a['history_matched_product'] for a in base]); phases=np.array([k[1] for k in keys]); counts=np.zeros_like(p)
    for r in train:counts[idx[tuple(r[3:7])],r[9]]+=1
    active=counts.sum(1)>0
    theta=train_tilt(p[active],counts[active]); global_q=tilt(p,theta); phase_q=p.copy(); ts=[]
    for ph in (0,1):
        mask=phases==ph; obs=mask&active; t=train_tilt(p[obs],counts[obs]); ts.append(t);phase_q[mask]=tilt(p[mask],t)
    laws=np.stack([p,np.array([a['history_joint'] for a in base]),np.array([a['phase_count'] for a in base]),global_q,phase_q],axis=1)
    # Cost-only rival: train residual average per phase, clipped to feasible cost range.
    resid=(counts*(COST[None,:]-(p@COST)[:,None])).sum(1)
    bias=[resid[phases==ph].sum()/counts[phases==ph].sum() for ph in (0,1)]
    scores=[]; corrected=[]; error=0.
    for r in test:
        i=idx[tuple(r[3:7])];y=r[9];scores.append([score(a,y) for a in laws[i]])
        c=np.clip(p[i]@COST+bias[r[4]],min(COST),max(COST));e=c-COST[y];corrected.append([e*e,abs(e),e])
        error=max(error,abs((global_q[i]-p[i])@S),abs((phase_q[i]-p[i])@S))
    a=np.array(scores);b=np.array(corrected);masks=[np.ones(len(test),dtype=bool),test[:,4]==0,test[:,4]==1]
    return np.array([a[m].mean(0) for m in masks]),np.array([b[m].mean(0) for m in masks]),[theta,*ts],error

def run(path):
    rows=load(path);out=[forecast_fold(rows[rows[:,0]!=s],rows[rows[:,0]==s]) for s in np.unique(rows[:,0])];a=np.array([x[0] for x in out]);b=np.array([x[1] for x in out]);theta=np.array([x[2] for x in out]);rng=np.random.default_rng(20261207);ix=rng.integers(len(a),size=(4000,len(a)));names=['logloss','brier','cost_mse','cost_mae','cost_bias'];phases=['all','early','late']
    scores={ph:{m:dict(zip(names,map(float,a[:,i,j].mean(0)))) for j,m in enumerate(MODELS)} for i,ph in enumerate(phases)}
    contrasts={}
    for m in ('global_tilt','phase_tilt','history_joint'):
        d=a[:,:,MODELS.index(m)]-a[:,:,0];ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0);contrasts[m]={ph:{n:{'delta':float(d[:,i,k].mean()),'ci':ci[:,i,k].tolist(),'sessions_better':int((d[:,i,k]<0).sum())} for k,n in enumerate(names[:4])} for i,ph in enumerate(phases)}
    return {'source_sha256':SHA,'sessions':len(a),'transitions':len(rows),'scores':scores,'cost_only_phase_residual':{ph:dict(zip(names[2:],map(float,b[:,i].mean(0)))) for i,ph in enumerate(phases)},'contrasts_vs_history_product':contrasts,'theta_mean':theta.mean(0).tolist(),'theta_range':np.stack([theta.min(0),theta.max(0)]).T.tolist(),'max_mean_error':max(x[3] for x in out),'scope':'Exploratory reused 24-session LOSO. Same occupancy mean, not direction means. Training-only conditional likelihood tilt; one global or two phase parameters, fixed bound [-1,1]. Bootstrap fixed OOF scores, not independent replication or refitted uncertainty. Cost-only residual model has no predicted distribution.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True))
