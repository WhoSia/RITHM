"""Observer-side two-state group-memory audit; no raw-row exports."""
import json, sys
from pathlib import Path
import numpy as np
from scipy.optimize import minimize
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'payoff_learning'))
import payoff_learning as pl
PAT = ((np.arange(64)[:, None] >> np.arange(6)) & 1).astype(bool)
MODES = ('independent', 'switch_iid', 'switch_markov', 'destination_iid', 'destination_markov')
METRICS = ('individual_logloss', 'pattern_logloss', 'occupancy_logloss', 'cost_mse', 'equilibrium_brier', 'joint_equilibrium_bias')

def probabilities(p, a, amp, direction):
    sign = np.ones_like(p) if direction == 'switch' else 1 - 2*a
    d = amp * np.minimum(p, 1-p) * sign
    return np.stack([p-d, p+d], axis=-2)

def observed_emission(q, y):
    return np.prod(np.where(y[..., None, :], q, 1-q), axis=-1)

def forward(emission, stay):
    """Prediction before each current observation; reset at block boundary."""
    if emission.ndim != 3 or emission.shape[-1] != 2 or not 0 <= stay <= 1:
        raise ValueError('invalid state model')
    prior = np.full((len(emission), 2), .5)
    priors, predictive = [], []
    for t in range(emission.shape[1]):
        priors.append(prior.copy())
        weighted = prior * emission[:, t]
        scale = weighted.sum(-1)
        if np.any(scale <= 0):
            raise ValueError('zero likelihood')
        predictive.append(scale)
        post = weighted / scale[:, None]
        prior = stay * post + (1-stay) * post[:, ::-1]
    return np.stack(priors, axis=1), np.stack(predictive, axis=1)

def train(p, a, y, direction, markov):
    def objective(theta):
        q = probabilities(p, a, theta[0], direction)
        return -np.log(forward(observed_emission(q, y), theta[1] if markov else .5)[1]).mean()
    starts = [[.15, .25], [.4, .5], [.6, .8], [.8, .95]] if markov else [[.1], [.6]]
    bounds = [(0., .95), (.01, .99)] if markov else [(0., .95)]
    fits = [minimize(objective, start, method='L-BFGS-B', bounds=bounds, options={'ftol': 1e-12, 'gtol': 1e-8, 'maxiter': 200}) for start in starts]
    fits = [f for f in fits if f.success and np.isfinite(f.fun)]
    if not fits:
        raise RuntimeError('all state fits failed')
    best = min(fits, key=lambda f:f.fun)
    return float(best.x[0]), float(best.x[1]) if markov else .5

def predict(p, a, y, amp, stay, direction):
    q = probabilities(p, a, amp, direction)
    prior, likelihood = forward(observed_emission(q, y), stay)
    joint = np.prod(np.where(PAT[None,None,None,:,:], q[...,None,:], 1-q[...,None,:]), axis=-1)
    law = np.sum(prior[...,None]*joint, axis=-2)
    marginal = (prior[...,None]*q).sum(-2)
    return law, marginal, prior, likelihood

def score(law, marginal, a, y):
    n = np.where(PAT[None,None,:,:], 1-a[...,None,:], a[...,None,:]).sum(-1)
    occ = np.stack([(law*(n==j)).sum(-1) for j in range(7)], axis=-1)
    target = np.where(y, 1-a, a).sum(-1)
    idx = y @ (2**np.arange(6))
    patprob = np.take_along_axis(law, idx[...,None], axis=-1)[...,0]
    occprob = np.take_along_axis(occ, target[...,None], axis=-1)[...,0]
    ll = -np.log(np.where(y, marginal, 1-marginal)).mean(-1)
    eq = occ[...,4]; truth = target==4; before = a.sum(-1)==4
    return np.stack([ll,-np.log(patprob),-np.log(occprob),(occ@pl.COST-pl.COST[target])**2,(eq-truth)**2,before*(eq-truth)],axis=-1)

def run(path):
    sess,x,dyn,y,prev,_=pl.data(path)
    ss=np.unique(sess); x=np.concatenate([x,dyn[.2][...,None]],axis=-1)
    flat=lambda z:z.reshape((-1,)+z.shape[2:])
    a=prev.transpose(0,2,1); obs=y.transpose(0,2,1)
    records={}; params=[]; err=0.; max_sum_error=0.
    for f in range(6):
        held=ss[f::6]; tr=~np.isin(sess,held); te=~tr
        theta=pl.fit(flat(x[tr]),flat(y[tr]),True,True)[0]
        p=pl.sequential(theta,flat(x),flat(y),True).reshape(y.shape).transpose(0,2,1)
        fp={}
        for mode in MODES:
            direction=mode.split('_')[0] if mode!='independent' else 'switch'
            amp,stay=(0.,.5) if mode=='independent' else train(p[tr],a[tr],obs[tr],direction,mode.endswith('markov'))
            fp[mode]={'amplitude':amp,'stay':stay}
            law,marginal,_,likelihood=predict(p[te],a[te],obs[te],amp,stay,direction)
            z=score(law,marginal,a[te],obs[te])
            max_sum_error=max(max_sum_error,float(abs(law.sum(-1)-1).max()))
            if mode.endswith('iid') or mode=='independent':err=max(err,float(abs(marginal-p[te]).max()))
            if not np.allclose(z[...,1],-np.log(likelihood),atol=1e-12):raise ValueError('filter likelihood mismatch')
            for s in held:records[int(s),mode]=z[sess[te]==s].mean((0,1))
        params.append(fp);print('fold',f+1,'done',file=sys.stderr,flush=True)
    arr=np.array([[records[int(s),m] for m in MODES] for s in ss]);rng=np.random.default_rng(20261209);ix=rng.integers(len(ss),size=(4000,len(ss)));contrasts={}
    pairs=[(m,'independent') for m in MODES[1:]]+[(d+'_markov',d+'_iid') for d in ('switch','destination')]
    for m,b in pairs:
        d=arr[:,MODES.index(m)]-arr[:,MODES.index(b)];ci=np.quantile(d[ix].mean(1),[.025,.975],axis=0)
        contrasts[m+' minus '+b]={n:{'delta':float(d[:,i].mean()),'ci':ci[:,i].tolist(),'negative_sessions':int((d[:,i]<0).sum())} for i,n in enumerate(METRICS)}
    return {'source_sha256':pl.SHA,'sessions':len(ss),'targets':len(sess)*38,'scores':{m:dict(zip(METRICS,arr[:,i].mean(0).tolist())) for i,m in enumerate(MODES)},'fold_parameters':params,'contrasts':contrasts,'max_iid_marginal_error':err,'max_normalization_error':max_sum_error,'scope':'Observer-side two-stage prequential residual group model, factorized actor posterior fixed as base; symmetric binary state, initial uniform state, transition stay fit per direction, fixed amplitude bound .95; IID amplitude separately fit. Group history updates posterior after each score. Markov conditional marginals may change. Same-source exploratory held-out sessions, fixed OOF descriptive bootstrap, no causal or closed-loop identification.'}

if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
