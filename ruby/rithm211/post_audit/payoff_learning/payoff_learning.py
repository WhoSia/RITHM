"""Matched-information payoff learning versus stable switch frailty."""
import sys,json,zipfile
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.optimize import minimize
from scipy.special import expit,logsumexp
from numpy.polynomial.hermite import hermgauss
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'forecast'))
from forecast import load,COST,SHA
ALPHAS=(.05,.1,.2)
NODES,W=hermgauss(11); NODES*=np.sqrt(2); LOGW=np.log(W/np.sqrt(np.pi))
MODELS=('context','stable','payoff','hybrid')

def features(r,p,inf,trt,alpha=.5):
    r,p,inf=np.asarray(r),np.asarray(p),np.asarray(inf,dtype=bool)
    if r.shape!=p.shape or r.ndim!=2 or r.shape[1]!=6 or inf.shape!=(6,) or not np.isin(r,[0,1]).all() or not np.isfinite(p).all():raise ValueError('invalid panel')
    q=np.full((6,2),6.); streak=np.zeros(6); last=np.full(6,-1); a=[];d=[];ix=np.arange(6)
    for t,(v,u) in enumerate(zip(r,p)):
        streak=np.where(v==last,streak+1,1);last=v;q[ix,v]+=(u-q[ix,v])*alpha
        if 1<=t<len(r)-1:
            g=np.where(inf,(v.sum()-4)/2,0.)
            a.append(np.stack([np.ones(6),v,inf,np.full(6,trt==2),np.full(6,trt==3),np.full(6,(t+1)/40),(u-6)/5,(u-6)/5*v,np.log(streak),g,g*v],axis=1))
            d.append((q[ix,1-v]-q[ix,v])/5)
    return np.stack(a,axis=1),np.stack(d,axis=1)

def data(path):
    raw=load(path)
    with zipfile.ZipFile(path) as z:df=pd.read_csv(z.open('data_task_all_switch_230705.csv'),usecols=['session','Group','section','trt','Period','ID','RouteA','profit','Informed'])
    df=df[(df.trt<=3)&(df.Period>=1)&(~df.session.isin([101,2]))&(df.section<=4)]
    sessions=[];base=[];dyn={a:[] for a in ALPHAS};ys=[];routes=[];trts=[]
    for k,g in df.groupby(['session','Group','section','trt'],sort=True):
        def mat(c):return g.pivot(index='Period',columns='ID',values=c).sort_index().to_numpy()
        r=mat('RouteA').astype(int);p=mat('profit');inf=mat('Informed')
        if r.shape!=(40,6) or not np.all(inf==inf[0]):raise ValueError('panel shape or information changed')
        for a in ALPHAS:
            x,z=features(r,p,inf[0],k[3],a);dyn[a].append(z)
        base.append(x);ys.append((r[2:]!=r[1:-1]).T);routes.append(r[1:-1].T);sessions.append(k[0]);trts.append(k[3])
    if len(sessions)!=144 or len(raw)!=5472:raise ValueError('source mismatch')
    return np.array(sessions),np.array(base),{a:np.array(v) for a,v in dyn.items()},np.array(ys),np.array(routes),np.array(trts)

def loss_grad(theta,x,y,stable,penalty=1.):
    n=x.shape[-1]; b=theta[:n]; eta=x@b
    z=eta[...,None]+(theta[n]*NODES if stable else np.zeros(1));w=LOGW if stable else np.zeros(1)
    ll=np.where(y[...,None],-np.logaddexp(0,-z),-np.logaddexp(0,z));lm=ll.sum(axis=1)+w;total=logsumexp(lm,axis=1);post=np.exp(lm-total[:,None]);res=(y[...,None]-expit(z))*post[:,None,:]
    grad=-np.einsum('ntd,nt->d',x,res.sum(axis=2));cost=-total.sum()+.5*penalty*np.dot(b[1:],b[1:]);grad[1:]+=penalty*b[1:]
    if stable:grad=np.r_[grad,-np.sum(res*NODES)]
    return cost,grad

def fit(x,y,stable,payoff):
    n=x.shape[-1];init=np.zeros(n+int(stable));init[0]=-1
    if stable:init[-1]=.7
    bounds=[(None,None)]*n+([(0.,3.)] if stable else [])
    if payoff:bounds[n-1]=(0.,None)
    res=minimize(loss_grad,init,args=(x,y,stable),method='L-BFGS-B',jac=True,bounds=bounds,options={'maxiter':250,'ftol':1e-9})
    if not res.success:raise RuntimeError(str(res.message))
    return res.x,float(res.fun)

def sequential(theta,x,y,stable):
    n=x.shape[-1];eta=x@theta[:n]
    if not stable:return expit(eta)
    z=eta[...,None]+theta[n]*NODES;pr=expit(z);lp=np.broadcast_to(LOGW,(len(x),len(NODES))).copy();out=[]
    for t in range(x.shape[1]):
        w=np.exp(lp-logsumexp(lp,axis=1,keepdims=True));out.append((w*pr[:,t]).sum(1));lp+=np.where(y[:,t,None],-np.logaddexp(0,-z[:,t]),-np.logaddexp(0,z[:,t]))
    return np.stack(out,axis=1)

def occupancy(p):
    p=p.transpose(0,2,1);out=np.ones(p.shape[:2]+(1,))
    for i in range(6):
        a=np.zeros(p.shape[:2]+(out.shape[-1]+1,));a[...,:-1]=out*(1-p[...,i,None]);a[...,1:]+=out*p[...,i,None];out=a
    return out

def scores(p,y,prev):
    p=np.clip(p,1e-12,1-1e-12);ll=-np.log(np.where(y,p,1-p));laws=occupancy(np.where(prev==1,1-p,p));target=np.where(y,1-prev,prev).sum(axis=1);prob=np.take_along_axis(laws,target[...,None],axis=-1)[...,0];mu=laws@COST;truth=COST[target];support=np.unique(COST);med=support[(np.cumsum(np.stack([laws[...,COST==c].sum(-1) for c in support],axis=-1),axis=-1)<.5-1e-14).sum(-1)];none=(1-p).prod(axis=1);actual=(~y).all(axis=1)
    return np.stack([ll.mean(axis=1),-np.log(prob),(mu-truth)**2,abs(med-truth),(none-actual)**2],axis=-1)

def run(path):
    sess,x,dyn,y,prev,trts=data(path);sessions=np.unique(sess);folds=[sessions[i::6] for i in range(6)];out={};chosen=[];group={}
    for i,test in enumerate(folds):
        train=~np.isin(sess,test);held=~train;cf={}
        def flat(a):return a.reshape((-1,)+a.shape[2:])
        for model in MODELS:
            stable=model in ('stable','hybrid');payoff=model in ('payoff','hybrid');best=None
            for a in (ALPHAS if payoff else (None,)):
                xx=np.concatenate([x,dyn[a][...,None]],axis=-1) if payoff else x;pars,loss=fit(flat(xx[train]),flat(y[train]),stable,payoff)
                if best is None or loss<best[0]:best=(loss,a,pars,xx)
            loss,a,pars,xx=best;pr=sequential(pars,flat(xx[held]),flat(y[held]),stable).reshape(y[held].shape);z=scores(pr,y[held],prev[held]);cf[model]={'alpha':a,'frailty_sd':float(pars[-1]) if stable else 0.,'payoff_coefficient':float(pars[xx.shape[-1]-1]) if payoff else 0.,'train_penalized_nll':loss}
            for s in test:out.setdefault(int(s),{})[model]=z[sess[held]==s].mean(axis=(0,1))
            for t in (1,2,3):
                for s in test:group.setdefault((model,t),[]).append(z[(trts[held]==t)&(sess[held]==s)].mean(axis=(0,1)))
        chosen.append(cf);print('fold',i+1,'done',file=sys.stderr,flush=True)
    arr=np.array([[out[int(s)][m] for m in MODELS] for s in sessions]);names=('individual_logloss','occupancy_logloss','cost_mse','cost_median_mae','no_switch_brier');rng=np.random.default_rng(20261208);ix=rng.integers(len(sessions),size=(4000,len(sessions)));contrasts={}
    for a,b in [('stable','context'),('payoff','context'),('hybrid','stable'),('hybrid','payoff'),('payoff','stable')]:
        delta=arr[:,MODELS.index(a)]-arr[:,MODELS.index(b)];ci=np.quantile(delta[ix].mean(1),[.025,.975],axis=0);contrasts[a+' minus '+b]={n:{'delta':float(delta[:,k].mean()),'ci':ci[:,k].tolist(),'sessions_better':int((delta[:,k]<0).sum())} for k,n in enumerate(names)}
    for j,m in enumerate(MODELS):
        if not np.allclose(arr[:,j].mean(0),np.mean([np.mean(group[m,t],axis=0) for t in (1,2,3)],axis=0),atol=1e-12):raise ValueError('condition aggregation mismatch')
    return {'source_sha256':SHA,'sessions':len(sessions),'targets':len(sess)*38,'individual_targets':int(y.size),'scores':{m:dict(zip(names,arr[:,j].mean(0).tolist())) for j,m in enumerate(MODELS)},'condition_scores':{str(t):{m:dict(zip(names,np.mean(group[m,t],axis=0).tolist())) for m in MODELS} for t in (1,2,3)},'fold_parameters':chosen,'contrasts':contrasts,'scope':'Six outer session folds; session-equal averages overall and by treatment; decay selected on training likelihood only. Narrowed grid around initial .2 lower-bound selection; exploratory. Own route/payoff, prior count only if informed; context baseline also uses last payoff and streak. Q initial 6, chosen-route EWMA, nonnegative switch gain coefficient; Gaussian actor-block random switch intercept, 11-node quadrature. Observer aggregation of private forecasts; acquisition costs not matched; reused exploratory source, fixed OOF descriptive bootstrap; not causal identification.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
