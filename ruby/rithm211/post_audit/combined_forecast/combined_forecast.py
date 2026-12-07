"""Nested session-fold calibration of stable frailty and mean-preserving dispersion."""
import sys,json
from pathlib import Path
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'linked_budget'))
from linked_budget import panels,predict_sessions,tilt,train_tilt,scores,summarize,S,SHA,COST
MODS=['population','population_tilt','stable','stable_tilt','stable_cost_residual']
def calibrate(p,y):
    theta=train_tilt(p,np.eye(7)[y]);bias=float(np.mean(COST[y]-p@COST));return theta,bias

def run(path):
    rows,ps=panels(path);sessions=np.unique(rows[:,0]);folds=[sessions[i::6] for i in range(6)];a=[];theta=[];maxerr=0.
    # Inner holdouts never train on outer test sessions. Cache each unordered excluded pair.
    cache={}
    for i,test in enumerate(folds):
        calibration={}
        for j,valid in enumerate(folds):
            if j==i:continue
            k=tuple(sorted((i,j)))
            if k not in cache:
                excluded=np.concatenate((test,valid));cache[k]=predict_sessions(rows,ps,sessions[~np.isin(sessions,excluded)],excluded,1)
            calibration.update({s:cache[k][s] for s in valid})
        p=np.concatenate([x[0] for x in calibration.values()]);y=np.concatenate([x[1] for x in calibration.values()]);tp,_=calibrate(p[:,0],y);ts,b=calibrate(p[:,1],y);theta.append([tp,ts]);
        held=predict_sessions(rows,ps,sessions[~np.isin(sessions,test)],test,1)
        for ss,(p,y) in held.items():
            q=tilt(p[:,0],tp);r=tilt(p[:,1],ts);maxerr=max(maxerr,float(abs((q-p[:,0])@S).max()),float(abs((r-p[:,1])@S).max()))
            z=scores(np.stack([p[:,0],q,p[:,1],r],axis=1),y);e=np.clip(p[:,1]@COST+b,min(COST),max(COST))-COST[y];z=np.vstack([z,[np.nan,np.nan,np.mean(e*e),np.mean(abs(e)),np.mean(e)]]);a.append(z)
    a=np.array(a);res=summarize(a,MODS,'stable_tilt','stable');res['population_contrast']=summarize(a,MODS,'stable_tilt','population_tilt')['contrast'];res['scores']['stable_cost_residual'].pop('logloss');res['scores']['stable_cost_residual'].pop('brier');return {'source_sha256':SHA,'sessions':len(sessions),'targets':len(rows),'fold_sizes':[len(x) for x in folds],'theta_mean':np.mean(theta,axis=0).tolist(),'max_mean_error':maxerr,**res,'scope':'Six outer session folds, five inner group folds for calibration. All fitted base and calibration outcomes exclude outer test. Inner validation predictions trained on remaining four folds. Reused exploratory data; fixed OOF score bootstrap; not external replication. Linked models additionally consume actor identities; no acquisition cost matching.'}
if __name__=='__main__':print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True,allow_nan=False))
