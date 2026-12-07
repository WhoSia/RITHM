"""Same update rounds: pooled counts versus linked actor history."""
import sys,json
from pathlib import Path
import numpy as np
from scipy.special import expit,logit,softmax
sys.path[:0]=[str(Path(__file__).resolve().parents[1]/p) for p in ('actor_forecast','forecast','moment_forecast')]
from actor_forecast import panels,population_rates,actor_law,GRID,LOGPRIOR
from forecast import score,COST,SHA
from moment_forecast import tilt,train_tilt
STRIDES=(1,2,4,8)
S=np.arange(7)

def block(x,t,predict,stride):
    ev=np.zeros((6,len(GRID))); pooled=np.zeros(len(GRID));out=[];targets=[]
    for i in range(2,40):
        prev=x[i-1]; n=int(prev.sum()); h=int(np.sign(n-x[i-2].sum())); base=predict(t,int(i>=10),n,h)[prev]
        pr=expit(logit(base)[:,None]+GRID[None,:]); stable=(softmax(LOGPRIOR+ev,axis=1)*pr).sum(1)
        w=softmax(LOGPRIOR+pooled); shared=pr@w
        laws=[actor_law(q,prev) for q in (base,stable,shared)]
        z=np.ones((len(GRID),1)); probs=np.where(prev[:,None]==0,pr,1-pr)
        for a in probs:
            v=np.zeros((len(GRID),z.shape[1]+1));v[:,:-1]=z*(1-a[:,None]);v[:,1:]+=z*a[:,None];z=v
        laws.append(w@z)
        out.append(laws);targets.append(int(x[i].sum()))
        if (i-2)%stride==0:
            ll=np.log(np.where((x[i]!=prev)[:,None],pr,1-pr));ev+=ll;pooled+=ll.sum(0)
    return np.array(out),np.array(targets)

def predict_sessions(rows,ps,train_ids,test_ids,stride):
    if set(train_ids)&set(test_ids):raise ValueError('session overlap')
    predict=population_rates(rows[np.isin(rows[:,0],train_ids)])
    out={}
    for s in test_ids:
        vals=[block(x,k[3],predict,stride) for k,x in ps.items() if k[0]==s]
        out[s]=(np.concatenate([v[0] for v in vals]),np.concatenate([v[1] for v in vals]))
    return out

def summarize(a,mods,base,ref):
    names=['logloss','brier','cost_mse','cost_mae','cost_bias'];rng=np.random.default_rng(20261208);ix=rng.integers(len(a),size=(4000,len(a)));d=a[:,mods.index(base)]-a[:,mods.index(ref)];ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0)
    return {'scores':{m:dict(zip(names,a[:,j].mean(0).tolist())) for j,m in enumerate(mods)},'contrast':{'comparison':base+' minus '+ref,'metrics':{n:{'delta':float(d[:,k].mean()),'ci':ci[:,k].tolist(),'sessions_better':int((d[:,k]<0).sum())} for k,n in enumerate(names[:4])}}}
def scores(a,y):
    return np.array([[score(p,int(yy)) for p in pp] for pp,yy in zip(a,y)]).mean(0)

def run(path):
    rows,ps=panels(path);sessions=np.unique(rows[:,0]);results={}
    for stride in STRIDES:
        by=[]
        for s in sessions:
            a,y=predict_sessions(rows,ps,sessions[sessions!=s],[s],stride)[s];by.append(scores(a,y))
        results[str(stride)]={'effective_updates_per_block':len(range(0,37,stride)),**summarize(np.array(by),['population','linked_stable','pooled_product','pooled_mixture'],'linked_stable','pooled_mixture')}
    return {'source_sha256':SHA,'sessions':len(sessions),'targets':len(rows),'stride_results':results,'scope':'Same update rounds and underlying six choices; pooled count likelihood versus persistent linked actor likelihood. Aggregate covariates always observed; not matched acquisition cost. Different latent model structures, not causal linkage identification. Reused source, fixed OOF score bootstrap.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True))
