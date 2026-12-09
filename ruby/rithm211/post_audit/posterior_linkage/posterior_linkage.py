"""Actor-linked frailty versus within-group posterior permutation; aggregate outputs only."""
import sys,json,zipfile
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.special import expit,logsumexp
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'payoff_learning'))
import payoff_learning as pl
MODES=('linked','stratified','unrestricted','prior')
NAMES=('mean_cost_mse','cost_bias','equilibrium_bias','joint_equilibrium_bias','switch_bias')

def posterior(r,u,inf,trt,theta):
    x,d=pl.features(r,u,inf,trt,.2);x=np.concatenate([x,d[...,None]],axis=-1);y=(r[2:]!=r[1:-1]).T
    z=(x@theta[:-1])[...,None]+theta[-1]*pl.NODES
    lp=pl.LOGW+np.where(y[...,None],-np.logaddexp(0,-z),-np.logaddexp(0,z)).sum(axis=1)
    return np.exp(lp-logsumexp(lp,axis=-1,keepdims=True))

def permutation(keys,noise):
    ix=np.broadcast_to(np.arange(6),noise.shape).copy()
    for k in np.unique(keys):
        slots=np.flatnonzero(keys==k);ix[:,slots]=slots[np.argsort(noise[:,slots],axis=1)]
    return ix

def draw_z(w,theta,inf,route,zu,noise,mode):
    if mode=='prior':w=np.broadcast_to(np.exp(pl.LOGW),w.shape)
    if mode=='stratified':idx=permutation(2*inf.astype(int)+route,noise)
    elif mode=='unrestricted':idx=permutation(np.zeros(6,int),noise)
    elif mode in ('linked','prior'):idx=np.broadcast_to(np.arange(6),zu.shape)
    else:raise ValueError(mode)
    cdf=np.cumsum(w[idx],axis=-1);j=np.minimum((zu[...,None]>cdf).sum(-1),len(pl.NODES)-1)
    return theta[-1]*pl.NODES[j],idx

def rollout(r,u,inf,trt,theta,w,sw,values,zu,noise,mode,draw=draw_z):
    reps,h,_=sw.shape;k=len(r);q=np.full((6,2),6.);streak=np.zeros(6);last=np.full(6,-1);j=np.arange(6)
    for a,b in zip(r,u):
        streak=np.where(a==last,streak+1,1);last=a;q[j,a]+=.2*(b-q[j,a])
    q=np.broadcast_to(q,(reps,6,2)).copy();streak=np.broadcast_to(streak,(reps,6)).copy();a=np.broadcast_to(r[-1],(reps,6)).copy();b=np.broadcast_to(u[-1],(reps,6)).copy();ix=np.arange(reps)[:,None]
    z,idx=draw(w,theta,inf,r[-1],zu,noise,mode);out=[];switch=[]
    for t in range(h):
        g=np.where(inf,(a.sum(-1,keepdims=True)-4)/2,0.);one=np.ones_like(b)
        x=np.stack([one,a,one*inf,one*(trt==2),one*(trt==3),one*(k+t)/40,(b-6)/5,(b-6)/5*a,np.log(streak),g,g*a,(q[ix,j,1-a]-q[ix,j,a])/5],axis=-1)
        s=sw[:,t]<expit(x@theta[:-1]+z);a=np.where(s,1-a,a);n=a.sum(-1,keepdims=True);b=values[:,t]-np.where(a==1,n,2*(6-n));q[ix,j,a]+=.2*(b-q[ix,j,a]);streak=np.where(s,1,streak+1);out.append(n[:,0]);switch.append(s.mean(-1))
    return np.stack(out,axis=1),np.stack(switch,axis=1),idx

def score(n,s,r,k):
    t=r[k:].sum(-1);prev=r[k-1:-1].sum(-1);p=np.concatenate([np.full((len(n),1),prev[0]),n[:,:-1]],axis=1);err=pl.COST[n].mean()-pl.COST[t].mean()
    return np.array([err**2,err,(n==4).mean()-(t==4).mean(),((n==4)&(p==4)).mean()-((t==4)&(prev==4)).mean(),s.mean()-(r[k:]!=r[k-1:-1]).mean()])

def panels(path):
    pl.load(path)
    with zipfile.ZipFile(path) as z:d=pd.read_csv(z.open('data_task_all_switch_230705.csv'))
    d=d[(d.trt<=3)&(d.Period>=1)&(~d.session.isin([101,2]))&(d.section<=4)];out=[]
    for k,g in d.groupby(['session','Group','section','trt'],sort=True):
        def mat(c):return g.pivot(index='Period',columns='ID',values=c).sort_index().to_numpy()
        r=mat('RouteA').astype(int);u=mat('profit');inf=mat('Informed').astype(bool);v=mat('Value');n=r.sum(-1,keepdims=True)
        assert r.shape==(40,6) and np.all(inf==inf[0]) and np.allclose(u,v-np.where(r==1,n,2*(6-n)))
        out.append((k,r,u,inf[0]))
    return out

def run(path,reps=128,seeds=(20261209,20261210),modes=MODES,draw=draw_z):
    pp=panels(path);sess,x,dyn,y,_,_=pl.data(path);ss=np.unique(sess);x=np.concatenate([x,dyn[.2][...,None]],axis=-1);records={};movement={};flat=lambda a:a.reshape((-1,)+a.shape[2:])
    for f in range(6):
        held=ss[f::6];tr=~np.isin(sess,held);theta=pl.fit(flat(x[tr]),flat(y[tr]),True,True)[0]
        for i,(key,r,u,inf) in enumerate(pp):
            if key[0] not in held:continue
            k=10;w=posterior(r[:k],u[:k],inf,key[3],theta)
            for seed in seeds:
                rng=np.random.default_rng(np.random.SeedSequence([seed,i,k]));sw=rng.random((reps,30,6));zu=rng.random((reps,6));v=np.round(rng.uniform(6,16,(reps,30,6)),1);noise=rng.random((reps,6))
                for mode in modes:
                    n,s,idx=rollout(r[:k],u[:k],inf,key[3],theta,w,sw,v,zu,noise,mode,draw=draw);records.setdefault((seed,int(key[0]),mode),[]).append(score(n,s,r,k));movement.setdefault((seed,int(key[0]),mode),[]).append((idx!=np.arange(6)).mean())
        print('fold',f+1,'done',file=sys.stderr,flush=True)
    output={}
    for seed in seeds:
        a=np.array([[np.mean(records[seed,int(s),m],axis=0) for m in modes] for s in ss]);rng=np.random.default_rng(seed+17);ix=rng.integers(len(ss),size=(4000,len(ss)));contrasts={}
        for j,m in enumerate(modes[1:],1):
            d=a[:,0]-a[:,j];ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0);contrasts[m]={n:{'delta':float(d[:,i].mean()),'ci':ci[:,i].tolist(),'better_sessions':int((d[:,i]<0).sum())} for i,n in enumerate(NAMES[:1])}
        output[str(seed)]={'scores':{m:dict(zip(NAMES,a[:,i].mean(0).tolist())) for i,m in enumerate(modes)},'linked_minus':contrasts,'mean_moved_actor_fraction':{m:float(np.mean([np.mean(movement[seed,int(s),m]) for s in ss])) for m in modes}}
    return {'source_sha256':pl.SHA,'sessions':len(ss),'blocks':len(pp),'reps':reps,'results':output,'scope':'Exploratory same-source held-out session folds, prefix 10, fixed alpha .2, iid rounded uniform travel values assumed, common random draws. Only frailty posterior rows shuffled per replicate, Q/streak/reward/route/information unchanged; strata informed x last route; preserves multiset of distributions, not exact realized frailty draws. Random permutation includes identity and singleton strata; unrestricted secondary. Equal session weights, fixed OOF session bootstrap descriptive; no causal measurement claim.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
