"""Outward-rounded binary64 enclosure on rational mesh plus analytic continuum allowance.
Assumes IEEE-754 binary64 basic operations rounded to nearest (no flush-to-zero).
No BLAS or transcendental operations in interval evaluation. Python exact rational prior bound.
"""
import json, math
from fractions import Fraction as F
from pathlib import Path
import numpy as np
from r66_t45_decision import DEN, outcomes, multinomial, exact_lower, exact_world

def down(a): return np.nextafter(a,-np.inf)
def up(a): return np.nextafter(a,np.inf)
class I:
    def __init__(self,l,h=None): self.l=np.asarray(l,dtype=np.float64); self.h=np.asarray(l if h is None else h,dtype=np.float64)
    def __add__(a,b):
        b=iv(b);return I(down(a.l+b.l),up(a.h+b.h))
    __radd__=__add__
    def __neg__(a): return I(-a.h,-a.l)
    def __sub__(a,b): return a+-iv(b)
    def __rsub__(a,b): return iv(b)+-a
    def __mul__(a,b):
        b=iv(b); p=[a.l*b.l,a.l*b.h,a.h*b.l,a.h*b.h];return I(down(np.minimum.reduce(p)),up(np.maximum.reduce(p)))
    __rmul__=__mul__
    def __truediv__(a,b):
        b=iv(b);assert np.all(b.l>0); return a*I(down(1/b.h),up(1/b.l))
    def __rtruediv__(a,b): return iv(b)/a
    def __pow__(a,n):
        assert isinstance(n,int) and n>=0
        r=I(1)
        for _ in range(n):r=r*a
        return r
    def __getitem__(a,k):return I(a.l[k],a.h[k])
def iv(a):
    if isinstance(a,I):return a
    if isinstance(a,F):
        x=float(a); return I(down(x),up(x))
    return I(a) # only small exact integers or binary64 exact literals

def cost(t,u,v):
    a=(1-t+t*u)/10;b=(1-t+t*F(10,3))/10
    c=((1-t)**2+2*t*(1-t)*u+t*t*v)/100
    return F(2,5)+F(7,5)*b/(a+b)+F(11,5)*b*b*(2-a-b)/((a+b)*(2*a-c+2*(1-a)*b-b*b))
def mesh_exact(d,n,joint,nx,nz):
    d=F(str(d));du=F(9,14*nx);dv=24*du+F(81,56*nz)
    da=d*du/10;dc=(2*d*(1-d)*du+d*d*dv)/100
    amin=(1-d+d*F(19,7))/10;amax=(1-d+4*d)/10
    chi=((2*da+dc)**2/(1-amax)**2+(2*da+2*dc)**2/F(18,100)+dc*dc/amin**2) if joint else da*da*(1/amin+1/(1-amax))
    r=n*chi/2; D=10**12; q=math.isqrt((r.numerator*D*D)//r.denominator)+1
    return 2*(F(3,5)*du+F(1,50)*dv)+F(3,10)*min(F(1),F(q,D))
def validate(d,n,joint,q,nx=800,nz=160):
    # exact rational grid is enclosed by outward interval division and operations
    assert np.all(q>=0) and np.all(q.sum(1)==DEN)
    ks=outcomes(n,joint); d=iv(F(str(d))); tt=I(np.arange(21,dtype=np.float64)[None,:])/20
    x,z=np.meshgrid(np.arange(nx+1),np.arange(nz+1),indexing='ij'); x=x.ravel(); z=z.ravel()
    nzrows=[[(j,F(int(w),DEN)) for j,w in enumerate(row) if w] for row in q]
    worst=0.
    for i in range(0,len(x),4096):
        u=iv(F(19,7))+iv(F(9,7))*I(x[i:i+4096,None])/nx
        zz=I(z[i:i+4096,None])/nz
        v=(19*u*u-80*u+100)/3+zz*(4-u)*(7*u-19)
        j=cost(tt,u,v); reg=np.maximum(0,up(j.h-np.min(j.l,axis=1,keepdims=True)))
        a=(1-d+d*u)/10;c=((1-d)**2+2*d*(1-d)*u+d*d*v)/100
        ps=[1-2*a+c,2*(a-c),c] if joint else [1-a,a]
        powers=[]
        for p in ps:
            assert np.all(p.l>=0) and np.all(p.h<=1)
            vals=[np.ones(len(u.l))]; ph=p.h.ravel()
            for k in range(n): vals.append(up(vals[-1]*ph))
            powers.append(vals)
        risk=np.zeros(len(u.l))
        for counts,row in zip(ks,nzrows):
            p=np.full(len(u.l),float(multinomial(counts)))
            # n<=20 => integer multinomial coefficient exactly representable
            assert multinomial(counts)<2**53
            for pw,k in zip(powers,counts):p=up(p*pw[k])
            loss=np.zeros(len(u.l))
            for j,w in row:loss=up(loss+up(reg[:,j]*iv(w).h))
            risk=up(risk+up(p*loss))
        worst=max(worst,float(risk.max()))
    return F.from_float(worst)

def main():
    cases=json.loads(Path('R66_T45_GRID_RESULTS.json').read_text());pol=json.loads(Path('R66_T45_POLICIES.json').read_text());results=[]
    for key in ['0_0_0','0.5_20_1','1_5_1','1_10_1','1_20_0','1_20_1']:
        r=next(x for x in cases if x['key']==key);d,n,j=r['dose'],r['n'],r['joint'];p=pol[key]
        q=np.array(p['q']);lo,s=exact_lower(d,n,j,p['prior']);mesh=mesh_exact(d,n,j,800,160)
        val=validate(d,n,j,q);hi=val+mesh
        out=dict(key=key,lower=float(lo),grid_upper=float(val),mesh=float(mesh),upper=float(hi),lower_floor_1e9=lo.numerator*10**9//lo.denominator,upper_ceil_1e9=-(-hi.numerator*10**9//hi.denominator),nx=800,nz=160)
        print(out,flush=True);results.append(out)
        Path('R66_T45_CERTIFICATES.json').write_text(json.dumps(results,indent=2)+'\n')
if __name__=='__main__':main()
