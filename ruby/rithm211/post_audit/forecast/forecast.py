"""Session-held-out observer forecast; no restricted rows exported."""
import hashlib,json,zipfile,sys,math
from pathlib import Path
from collections import defaultdict
import numpy as np
import pandas as pd
SHA='e6adce2da4d1c01455e912aa15144f192108394cbec0bd7f767e2732dcec9953'
COST=4+.5*(np.arange(7)-4)**2
MODELS=('phase_count','count_markov','direction_product','joint','matched_product','history_joint','history_matched_product')
def load(path):
    if hashlib.sha256(Path(path).read_bytes()).hexdigest()!=SHA: raise ValueError('source hash mismatch')
    with zipfile.ZipFile(path) as z:
        if z.testzip() is not None: raise ValueError('corrupt zip')
        d=pd.read_csv(z.open('data_task_all_switch_230705.csv'),usecols=['session','Group','section','trt','Period','ID','RouteA','Cost','NumA'])
    d=d[(d.trt<=3)&(d.Period>=1)&(~d.session.isin([101,2]))&(d.section<=4)]
    if len(d)!=34560 or d.session.nunique()!=24: raise ValueError('filter')
    rows=[]; rosters={}
    for key,g in d.groupby(['session','Group','section','trt']):
        s,group,sec,trt=key
        a=g.pivot(index='Period',columns='ID',values='RouteA').sort_index()
        if a.shape!=(40,6) or list(a.index)!=list(range(1,41)) or not np.isin(a,[0,1]).all(): raise ValueError('panel')
        if key[:2] in rosters and rosters[key[:2]]!=tuple(a.columns):raise ValueError('roster')
        rosters[key[:2]]=tuple(a.columns); x=a.to_numpy(dtype=int); n=x.sum(1)
        if not np.allclose(g.groupby('Period').Cost.mean().to_numpy(),COST[n]):raise ValueError('cost')
        if not np.array_equal(g.groupby('Period').NumA.first(),n):raise ValueError('occupancy')
        for i in range(2,40):
            u=int(((x[i-1]==0)&(x[i]==1)).sum());v=int(((x[i-1]==1)&(x[i]==0)).sum())
            rows.append((s,group,sec,trt,int(i>=10),int(n[i-1]),int(np.sign(n[i-1]-n[i-2])),u,v,int(n[i]),i+1))
    a=np.array(rows,dtype=int)
    if a.shape!=(5472,11):raise ValueError('transition count')
    return a

def binom(n,p):return np.array([math.comb(n,i)*p**i*(1-p)**(n-i) for i in range(n+1)])
def product(n,p,q):return np.outer(binom(6-n,p),binom(n,q))
def occupancy(n,z):
    a=np.zeros(7)
    for u,v in np.ndindex(z.shape):a[n+u-v]+=z[u,v]
    return a

def means(n,z):
    u,v=np.indices(z.shape);return (float((u*z).sum())/(6-n) if n<6 else .5,float((v*z).sum())/n if n else .5)

def fit(rows,alpha=20):
    phase=defaultdict(lambda:np.ones(7)); cells=defaultdict(lambda:np.zeros((7,7))); broad=defaultdict(lambda:np.zeros((7,7))); hist=defaultdict(lambda:np.zeros((7,7)))
    for _,_,_,t,p,n,h,u,v,y,_ in rows:
        phase[t,p][y]+=1; cells[t,p,n][u,v]+=1; broad[t,n][u,v]+=1; hist[t,p,n,h][u,v]+=1
    def predict(t,p,n,h):
        a=phase[t,p];a=a/a.sum(); c=cells[t,p,n][:7-n,:n+1]; b=broad[t,n][:7-n,:n+1]; d=hist[t,p,n,h][:7-n,:n+1]
        uu,vv=np.indices(c.shape)
        pb=((b*uu).sum()+1)/((6-n)*b.sum()+2); qb=((b*vv).sum()+1)/(n*b.sum()+2)
        pp=((c*uu).sum()+alpha*pb)/((6-n)*c.sum()+alpha); qq=((c*vv).sum()+alpha*qb)/(n*c.sum()+alpha)
        independent=product(n,pp,qq); j=(c+alpha*independent)/(c.sum()+alpha)
        matched=product(n,*means(n,j)); hj=(d+alpha*j)/(d.sum()+alpha); hm=product(n,*means(n,hj))
        count=(occupancy(n,c)+alpha*a)/(c.sum()+alpha)
        return dict(zip(MODELS,[a,count,occupancy(n,independent),occupancy(n,j),occupancy(n,matched),occupancy(n,hj),occupancy(n,hm)]))
    return predict

def score(p,y):
    if not np.isclose(p.sum(),1) or np.min(p)<=0:raise ValueError('probability')
    target=np.eye(7)[y]; mu=p@COST
    return np.array([-np.log(p[y]),np.sum((p-target)**2),(mu-COST[y])**2,abs(mu-COST[y]),mu-COST[y]])

def evaluate(rows,alpha=20):
    sessions=np.unique(rows[:,0]); by=[]
    for s in sessions:
        train=rows[rows[:,0]!=s]; test=rows[rows[:,0]==s]; predict=fit(train,alpha); cache={}; scores=[]
        for _,_,_,t,p,n,h,_,_,y,_ in test:
            k=t,p,n,h
            if k not in cache:cache[k]=predict(*k)
            scores.append([score(cache[k][m],y) for m in MODELS])
        z=np.array(scores); by.append([z.mean(0),z[test[:,4]==0].mean(0),z[test[:,4]==1].mean(0)])
    return np.array(by)

def run(path):
    rows=load(path); z=evaluate(rows); rng=np.random.default_rng(20261207); ix=rng.integers(len(z),size=(4000,len(z))); names=['logloss','brier','cost_mse','cost_mae','cost_bias']; phases=['all','early','late']
    def pack(a):return {ph:{m:dict(zip(names,map(float,a[i,j]))) for j,m in enumerate(MODELS)} for i,ph in enumerate(phases)}
    pairs=[('count_markov','phase_count'),('direction_product','count_markov'),('joint','matched_product'),('history_joint','joint'),('history_joint','history_matched_product')]
    contrasts={}
    for a,b in pairs:
        d=z[:,:,MODELS.index(a)]-z[:,:,MODELS.index(b)]; ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0)
        contrasts[a+' minus '+b]={ph:{n:{'delta':float(d.mean(0)[i,k]),'ci':ci[:,i,k].tolist(),'sessions_better':int((d[:,i,k]<0).sum())} for k,n in enumerate(names[:4])} for i,ph in enumerate(phases)}
    sens={str(k):pack(evaluate(rows,k).mean(0)) for k in (5,50)}
    return {'source_sha256':SHA,'sessions':len(z),'transitions':len(rows),'alpha':20,'scores':pack(z.mean(0)),'contrasts':contrasts,'sensitivity':sens,'scope':'Exploratory leave-one-session-out observer forecast, prior two occupancies observed, no within-test fitting, not prospective or policy/cause identification. Equal session means. Bootstrap of fixed out-of-fold scores, not refit sampling inference; dependence across training folds remains.'}
if __name__=='__main__': print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True))
