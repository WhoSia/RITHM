"""Sequential observer forecast: stable switching frailty vs recency weighting."""
import sys,json,zipfile
from collections import defaultdict
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.special import expit,logit,softmax
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'forecast'))
from forecast import load,fit,product,occupancy,means,score,SHA
GRID=np.linspace(-3,3,31); LOGPRIOR=-.5*GRID**2
MODELS=('population','static_prior','stable_frailty','recency_frailty','stable_mean_matched','recency_mean_matched')

def panels(path):
    rows=load(path)
    with zipfile.ZipFile(path) as z:d=pd.read_csv(z.open('data_task_all_switch_230705.csv'),usecols=['session','Group','section','trt','Period','ID','RouteA'])
    d=d[(d.trt<=3)&(d.Period>=1)&(~d.session.isin([101,2]))&(d.section<=4)]
    out={k:g.pivot(index='Period',columns='ID',values='RouteA').sort_index().to_numpy(dtype=int) for k,g in d.groupby(['session','Group','section','trt'])}
    if len(out)!=144:raise ValueError('block count')
    for r in rows:
        x=out[tuple(r[:4])];i=r[-1]-1
        if x[i].sum()!=r[9] or ((x[i-1]==0)&(x[i]==1)).sum()!=r[7] or ((x[i-1]==1)&(x[i]==0)).sum()!=r[8]:raise ValueError('alignment')
    return rows,out

def population_rates(rows,alpha=20):
    broad=defaultdict(lambda:np.zeros(3));cell=defaultdict(lambda:np.zeros(3));hist=defaultdict(lambda:np.zeros(3))
    for _,_,_,t,p,n,h,u,v,_,_ in rows:
        a=np.array([1,u,v]);broad[t,n]+=a;cell[t,p,n]+=a;hist[t,p,n,h]+=a
    def predict(t,p,n,h):
        if n not in range(7):raise ValueError('occupancy')
        d,b,c=hist[t,p,n,h],broad[t,n],cell[t,p,n];size=np.array([6-n,n]);bprob=(b[1:]+1)/(size*b[0]+2);cprob=(c[1:]+alpha*bprob)/(size*c[0]+alpha)
        # Means of the same shrunk history-joint law as forecast.py, no full table needed.
        cm=(c[1:]+alpha*size*cprob)/(c[0]+alpha);hm=(d[1:]+alpha*cm)/(d[0]+alpha)
        return np.divide(hm,size,out=np.full(2,.5),where=size>0)
    return predict

def actor_law(p,prev):
    a=np.array([1.]);
    for v in np.where(prev==0,p,1-p):a=np.convolve(a,[1-v,v])
    return a

def matched(p,prev):
    n=int(prev.sum());r=[p[prev==v].mean() if (prev==v).any() else .5 for v in (0,1)];return occupancy(n,product(n,*r))

def step(base,prev,log_evidence):
    pr=expit(logit(base)[:,None]+GRID[None,:]);return (softmax(LOGPRIOR+log_evidence,axis=1)*pr).sum(1),pr

def block(x,t,predict):
    evidence=np.zeros((2,6,len(GRID)));scores=[];individual=[]
    for i in range(2,40):
        prev=x[i-1];n=int(prev.sum());h=int(np.sign(n-x[i-2].sum()));base=predict(t,int(i>=10),n,h)[prev]
        stable,pr=step(base,prev,evidence[0]);recent,_=step(base,prev,evidence[1]);static,_=step(base,prev,np.zeros_like(evidence[0]));law=[actor_law(q,prev) for q in (base,static,stable,recent)]+[matched(q,prev) for q in (stable,recent)]
        switch=(x[i]!=prev);scores.append([score(a,int(x[i].sum())) for a in law]);individual.append([[-np.mean(np.log(np.where(switch,q,1-q))),np.mean((q-switch)**2)] for q in (base,static,stable,recent)])
        # Update only after current target is scored. Recency discounts past evidence; same observations.
        ll=np.log(np.where(switch[:,None],pr,1-pr));evidence[0]+=ll;evidence[1]=.8*evidence[1]+ll
    return np.array(scores),np.array(individual)

def run(path):
    rows,ps=panels(path);out=[];ind=[];err=0.
    for s in np.unique(rows[:,0]):
        train=rows[rows[:,0]!=s];predict=population_rates(train);ref=fit(train)
        for k in set(tuple(r[3:7]) for r in rows[rows[:,0]==s]):
            t,p,n,h=k;err=max(err,float(np.max(abs(occupancy(n,product(n,*predict(*k)))-ref(*k)['history_matched_product']))))
        if err>1e-12:raise ValueError('population baseline drift')
        vals=[block(x,k[3],predict) for k,x in ps.items() if k[0]==s];a=np.concatenate([v[0] for v in vals]);b=np.concatenate([v[1] for v in vals]);out.append(a.mean(0));ind.append(b.mean(0))
    a=np.array(out);b=np.array(ind);names=['logloss','brier','cost_mse','cost_mae','cost_bias'];rng=np.random.default_rng(20261207);ix=rng.integers(len(a),size=(4000,len(a)));contrasts={}
    for j,k0 in [(j,0) for j in range(1,len(MODELS))]+[(2,3),(2,1)]:
        d=a[:,j]-a[:,k0];ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0);contrasts[MODELS[j]+' minus '+MODELS[k0]]={n:{'delta':float(d[:,k].mean()),'ci':ci[:,k].tolist(),'sessions_better':int((d[:,k]<0).sum())} for k,n in enumerate(names[:4])}
    return {'source_sha256':SHA,'sessions':len(a),'targets':len(rows),'population_replay_max_error':err,'scores':{m:dict(zip(names,map(float,a[:,j].mean(0)))) for j,m in enumerate(MODELS)},'individual_switch_scores':{m:dict(zip(['logloss','brier'],map(float,b[:,j].mean(0)))) for j,m in enumerate(MODELS[:4])},'contrasts':contrasts,'scope':'LOSO population estimation, same observer targets; extra labeled past choices within block available to adaptive models, not equal-information to aggregate baseline. Fixed N(0,1) discrete frailty grid -3..3; recency discount .8; no future choices, no fit of grid/discount on held outcomes. Reused dataset; bootstrap fixed OOF scores, no causal state identification.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True))
