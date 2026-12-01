"""Synthetic full-fiber finite-action decision LP; numerical optimization and analytic mesh allowance."""
import json, math
from fractions import Fraction as F
from pathlib import Path
import numpy as np
from scipy.optimize import linprog
from scipy.sparse import csr_matrix, hstack, kron, eye
L=19/7; H=4.; ACTIONS=np.linspace(0,1,21); DEN=10**8

def fiber(nx,nz):
    x,z=np.meshgrid(np.linspace(0,1,nx+1),np.linspace(0,1,nz+1),indexing='ij')
    u=L+(H-L)*x.ravel(); z=z.ravel(); lo=(19*u*u-80*u+100)/3
    return u,lo+z*(4-u)*(7*u-19)

def cost(t,u,v):
    a=(1-t+t*u)/10; b=(1-t+t*10/3)/10
    c=((1-t)**2+2*t*(1-t)*u+t*t*v)/100
    return .4+1.4*b/(a+b)+2.2*b*b*(2-a-b)/((a+b)*(2*a-c+2*(1-a)*b-b*b))

def law(d,u,v,joint):
    a=(1-d+d*u)/10; c=((1-d)**2+2*d*(1-d)*u+d*d*v)/100
    return np.stack([1-2*a+c,2*(a-c),c],-1) if joint else np.stack([1-a,a],-1)

def outcomes(n,joint):
    return [(i,j,n-i-j) for i in range(n+1) for j in range(n-i+1)] if joint else [(i,n-i) for i in range(n+1)]

def multinomial(k):
    return math.factorial(sum(k))//math.prod(math.factorial(i) for i in k)

def prob(p,ks):
    return np.stack([multinomial(k)*np.prod(p**k,axis=1) for k in ks],axis=1)

def quantize(w):
    w=np.maximum(w,0); w=w/w.sum(axis=1,keepdims=True)
    q=np.floor(w*DEN).astype(np.int64); rem=DEN-q.sum(axis=1)
    for i,k in enumerate(rem): q[i,np.argsort(-(w[i]*DEN-q[i]))[:k]]+=1
    assert np.all(q>=0) and np.all(q.sum(axis=1)==DEN)
    return q

def solve(d,n,joint,nx=16,nz=6):
    u,v=fiber(nx,nz); ks=outcomes(n,joint); p=prob(law(d,u,v,joint),ks)
    j=cost(ACTIONS[None,:],u[:,None],v[:,None]); r=j-j.min(axis=1,keepdims=True)
    N=len(ks); A=len(ACTIONS)
    risk=(p[:,:,None]*r[:,None,:]).reshape(len(u),N*A)
    ub=csr_matrix(np.column_stack([risk,-np.ones(len(u))]))
    eq=hstack([kron(eye(N),np.ones((1,A))),csr_matrix((N,1))],format='csr')
    fit=linprog(np.r_[np.zeros(N*A),1],A_ub=ub,b_ub=np.zeros(len(u)),A_eq=eq,b_eq=np.ones(N),bounds=(0,None),method='highs')
    if not fit.success: raise RuntimeError(fit.message)
    q=quantize(fit.x[:-1].reshape(N,A)); weights=quantize(np.maximum(-fit.ineqlin.marginals,0)[None,:])[0]
    return q,weights,ks,float(fit.fun)

def risk_grid(d,n,joint,q,nx=200,nz=60):
    u,v=fiber(nx,nz); ks=outcomes(n,joint); worst=(-1,None)
    for i in range(0,len(u),2048):
        uu=u[i:i+2048];vv=v[i:i+2048]; p=prob(law(d,uu,vv,joint),ks)
        j=cost(ACTIONS[None,:],uu[:,None],vv[:,None]); r=j-j.min(axis=1,keepdims=True)
        rr=np.sum((p@(q/DEN))*r,axis=1); m=int(np.argmax(rr))
        if rr[m]>worst[0]: worst=(float(rr[m]),[float(uu[m]),float(vv[m])])
    return worst

def exact_cost(t,u,v):
    a=(1-t+t*u)/10; b=(1-t+t*F(10,3))/10
    c=((1-t)**2+2*t*(1-t)*u+t*t*v)/100
    return F(2,5)+F(7,5)*b/(a+b)+F(11,5)*b*b*(2-a-b)/((a+b)*(2*a-c+2*(1-a)*b-b*b))

def exact_world(i,nx,nz):
    x,z=divmod(i,nz+1); u=F(19,7)+F(9*x,7*nx); lo=(19*u*u-80*u+100)/3
    return u,lo+F(z,nz)*(4-u)*(7*u-19)

def exact_lower(d,n,joint,w,nx=16,nz=6):
    assert sum(w)==DEN and min(w)>=0
    support=[]; d=F(str(d)); acts=[F(i,20) for i in range(21)]
    for i,weight in enumerate(w):
        if not weight: continue
        u,v=exact_world(i,nx,nz); a=(1-d+d*u)/10;c=((1-d)**2+2*d*(1-d)*u+d*d*v)/100
        p=[1-2*a+c,2*(a-c),c] if joint else [1-a,a]
        costs=[exact_cost(t,u,v) for t in acts]; m=min(costs)
        support.append((F(int(weight),DEN),p,[j-m for j in costs]))
    total=F(0)
    for k in outcomes(n,joint):
        r=[F(0)]*21
        for weight,p,loss in support:
            z=weight*multinomial(k)*math.prod(a**b for a,b in zip(p,k))
            r=[x+z*y for x,y in zip(r,loss)]
        total+=min(r)
    return total,len(support)

def mesh_allowance(d,n,joint,nx,nz):
    # |v_u|<=24, |v_z|<=81/28; T44 Lipschitz bounds.
    du=9/(14*nx); dv=24*du+81/(56*nz)
    da=d*du/10; dc=(2*d*(1-d)*du+d*d*dv)/100
    amin=(1-d+d*L)/10; amax=(1-d+d*H)/10
    # p1>=.18 (concave in d; at d=1 min .24), p0>=(1-a)^2,p2>=a^2
    chi=((2*da+dc)**2/(1-amax)**2+(2*da+2*dc)**2/.18+dc*dc/amin**2) if joint else da*da*(1/amin+1/(1-amax))
    return 2*(.6*du+.02*dv)+.3*min(1,math.sqrt(n*chi/2))

def main():
    results=[]; policies={}
    for d,n,j in [(0.,0,False)]+[(d,n,j) for d in [.25,.5,1.] for n in [5,10,20] for j in [False,True]]:
        q,w,ks,lp=solve(d,n,j); risk,where=risk_grid(d,n,j,q); lower,support=exact_lower(d,n,j,w)
        key=f'{d:g}_{n}_{int(j)}'
        results.append(dict(key=key,dose=d,n=n,joint=j,lp=lp,exact_prior_lower=float(lower),support=support,validation_grid_max=risk,where=where,mesh_allowance=mesh_allowance(d,n,j,200,60)))
        policies[key]=dict(q=q.tolist(),prior=w.tolist(),outcomes=ks)
        print(key,lp,risk,float(lower),flush=True)
        Path('R66_T45_GRID_RESULTS.json').write_text(json.dumps(results,indent=2)+'\n')
        Path('R66_T45_POLICIES.json').write_text(json.dumps(policies,separators=(',',':'))+'\n')
if __name__=='__main__':main()
