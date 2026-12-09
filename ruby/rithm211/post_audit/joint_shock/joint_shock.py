"""Marginal-preserving joint switch kernels, held-out sessions."""
import sys,json
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'payoff_learning'))
import payoff_learning as pl
PAT=((np.arange(64)[:,None]>>np.arange(6))&1).astype(bool)
MODES=('independent','pooled','state')
METRICS=('pattern_logloss','occupancy_logloss','cost_mse','equilibrium_brier','joint_equilibrium_bias')

def components(p,a):
    d=.8*np.minimum(p,1-p)
    def law(q):return np.prod(np.where(PAT[None,:,:],q[:,None,:],1-q[:,None,:]),axis=-1)
    return np.stack([law(p),.5*(law(p+d)+law(p-d)),.5*(law(p+d*(1-2*a))+law(p-d*(1-2*a)))],axis=1)

def fit_weights(likelihood):
    w=np.full(3,1/3)
    for _ in range(2000):
        z=likelihood*w;v=(z/z.sum(1,keepdims=True)).sum(0)+.5;v/=v.sum()
        if np.max(abs(v-w))<1e-9:break
        w=v
    return v

def score(law,a,y):
    target=np.where(y,1-a,a).sum(1);idx=y@2**np.arange(6);n=np.where(PAT[None,:,:],1-a[:,None,:],a[:,None,:]).sum(-1)
    occ=np.stack([(law*(n==j)).sum(-1) for j in range(7)],axis=-1);eq=occ[:,4];obs=target==4;before=a.sum(1)==4
    return np.stack([-np.log(law[np.arange(len(y)),idx]),-np.log(occ[np.arange(len(y)),target]),(occ@pl.COST-pl.COST[target])**2,(eq-obs)**2,before*(eq-obs)],axis=-1)

def run(path):
    sess,x,dyn,y,prev,_=pl.data(path);ss=np.unique(sess);x=np.concatenate([x,dyn[.2][...,None]],axis=-1);flat=lambda a:a.reshape((-1,)+a.shape[2:]);records={};weights_log=[];max_error=0.
    a=prev.transpose(0,2,1).reshape(-1,6);obs=y.transpose(0,2,1).reshape(-1,6);group=np.repeat(sess,38);eq=(a.sum(1)==4).astype(int)
    for f in range(6):
        held=ss[f::6];tr=~np.isin(sess,held);theta=pl.fit(flat(x[tr]),flat(y[tr]),True,True)[0]
        p=pl.sequential(theta,flat(x),flat(y),True).reshape(y.shape).transpose(0,2,1).reshape(-1,6)
        train=~np.isin(group,held);c=components(p,a);max_error=max(max_error,float(np.max(abs(c@PAT.astype(float)-p[:,None,:]))));like=c[np.arange(len(obs)),:,obs@2**np.arange(6)];pool=fit_weights(like[train]);state=np.stack([fit_weights(like[train&(eq==i)]) for i in range(2)]);weights={'independent':np.tile([1.,0.,0.],(2,1)),'pooled':np.tile(pool,(2,1)),'state':state};weights_log.append({m:w.tolist() for m,w in weights.items()})
        for m,w in weights.items():
            law=(c*w[eq,:,None]).sum(1);z=score(law,a,obs)
            for s in held:records[int(s),m]=z[group==s].mean(0)
        print('fold',f+1,'done',file=sys.stderr,flush=True)
    arr=np.array([[records[int(s),m] for m in MODES] for s in ss]);rng=np.random.default_rng(20261209);ix=rng.integers(len(ss),size=(4000,len(ss)));out={}
    for j,m in enumerate(MODES[1:],1):
        d=arr[:,j]-arr[:,0];ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0);out[m]={n:{'delta':float(d[:,i].mean()),'ci':ci[:,i].tolist(),'negative_sessions':int((d[:,i]<0).sum())} for i,n in enumerate(METRICS)}
    return {'source_sha256':pl.SHA,'sessions':len(ss),'targets':len(obs),'max_marginal_error':max_error,'weights':weights_log,'scores':{m:dict(zip(METRICS,arr[:,i].mean(0).tolist())) for i,m in enumerate(MODES)},'minus_independent':out,'scope':'Marginal-preserving binary common shock, fixed amplitude .8 min(p,1-p); same switch direction or same destination direction, plus independence. Two-stage outer training fit on same training data; factorized prequential hybrid marginal probabilities held fixed. State weights use prior occupancy=4, observer-only information. Held-out session equal averages; fixed OOF bootstrap descriptive, same-source exploration. Not full joint filtering, causal mechanism or free-running validation.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
