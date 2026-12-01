"""Exact polynomial certificates for T44 deterministic continuous-dose regret.
SymPy required; no participant data. All coefficients rational.
"""
import sympy as s
from math import comb
from fractions import Fraction
R=s.Rational
x,y,z=s.symbols('x y z'); t=s.symbols('t'); L=R(19,7); H=R(4); T=R(121579,1000000); BETA=R(633169,1000000)

def nd(d,u,v):
    a=(1-d+d*u)/10; b=(1-d+d*R(10,3))/10; c=((1-d)**2+2*d*(1-d)*u+d*d*v)/100
    K=2*a-c+2*(1-a)*b-b*b
    D=(a+b)*K
    N=R(2,5)*D+R(7,5)*b*K+R(11,5)*b*b*(2-a-b)
    return s.expand(N),s.expand(D)

def bernstein(poly,vs):
    p=s.Poly(poly,*vs); ds=p.degree_list(); coeffs=p.as_dict();
    # separable transforms, rather than repeated full tensor sums
    for k,n in enumerate(ds):
        out={}
        for ex,c in coeffs.items():
            j=ex[k]
            for i in range(j,n+1):
                nx=ex[:k]+(i,)+ex[k+1:];out[nx]=out.get(nx,0)+c*R(comb(i,j),comb(n,j))
        coeffs=out
    return ds,list(coeffs.values())

def certify(label,poly,vs):
    ds,b=bernstein(poly,vs)
    print(label,ds,len(b), 'min sign',s.sign(min(b)),flush=True)
    assert len(b)==__import__('math').prod(n+1 for n in ds)
    assert min(b)>0
    return len(b)

def compare(right):
    # beta>=T: high-u endpoint dominates. beta<=T: low-u endpoint dominates.
    u=L+(H-L)*x; lo=(19*u*u-80*u+100)/3; hi=(-2*u*u+61*u-128)/3; v=lo+z*(hi-lo)
    beta=T+(1-T)*y if right else T*y
    ue=H if right else L; ve=(19*ue*ue-80*ue+100)/3
    nt,dt=nd(T,u,v); nb,db=nd(beta,u,v); et,ft=nd(T,ue,ve); eb,fb=nd(beta,ue,ve)
    # endpoint regret minus candidate regret; denominators are all positive.
    P=s.Poly(et*fb*dt*db-eb*ft*dt*db-nt*db*ft*fb+nb*dt*ft*fb,x,y,z)
    # two known zero boundaries: beta=T and u=endpoint
    divisor=s.Poly((1-x)*y if right else x*(1-y),x,y,z)
    q,r=P.div(divisor); assert r.is_zero
    return certify('endpoint comparison '+str(right),q.as_expr(),(x,y,z))

def endpoint_polys(ue):
    ve=(19*ue*ue-80*ue+100)/3;n,d=nd(t,ue,ve); return n,d

def J(ue,dose):
    n,d=endpoint_polys(ue);return (n/d).subs(t,dose)

if __name__=='__main__':
    counts=[compare(False),compare(True)]
    # L cost increasing everywhere; H cost decreasing up to T, strictly convex not needed.
    n,d=endpoint_polys(L);P=s.expand(s.diff(n,t)*d-n*s.diff(d,t));counts.append(certify('L increasing',P.subs(t,x),(x,)))
    n,d=endpoint_polys(H);P=s.expand(s.diff(n,t)*d-n*s.diff(d,t));counts.append(certify('H decreasing until T',-P.subs(t,T*x),(x,)))
    # certify H oracle in bracket and use monotonicity either side; derivative numerator second derivative sign by root isolation.
    poly=s.Poly(P,t); roots=poly.intervals(eps=R(1,10**10));print('H derivative roots',roots,flush=True)
    inside=[(a,b) for (a,b),m in roots if 0<a<=b<1];assert len(inside)==1
    a,b=inside[0];assert P.subs(t,0)<0<P.subs(t,1)
    # explicit cost floor by polynomial Bernstein, allow tiny tolerance rather than exact algebraic cost
    floor=R(154251912,100000000) # 1.54251912, below true min
    Q=s.Poly(n-floor*d,t)
    assert Q.count_roots(0,1)==0 and Q.eval(0)>0
    lower=min(J(H,T)-J(H,BETA),J(L,T)-R(33,20))
    upper=max(J(H,T)-floor,J(L,T)-R(33,20))
    print('T',T,'oracle bracket',float(a),float(b),'cert counts',counts)
    print('regret lower',float(lower),'upper',float(upper),'gap',float(upper-lower))
    print('endpoint regret',float(J(H,T)-J(H,BETA)),float(J(L,T)-R(33,20)))
    # Same-u lower and upper v: arbitrarily many marginal measurements cannot distinguish.
    u=R(7,2); lo=(19*u*u-80*u+100)/3; hi=(-2*u*u+61*u-128)/3
    cut=R(41,100); rivals=[(lo,R(468518,1000000),False),(hi,R(357882,1000000),True)]
    gaps=[]
    for v,beta,right in rivals:
        n,d=nd(t,u,v);p=s.expand(s.diff(n,t)*d-n*s.diff(d,t));
        # Verify monotonicity on the wrong-policy side of the cut.
        counts.append(certify('same-u wrong-side monotonicity '+str(right),(p if right else -p).subs(t,cut+(1-cut)*x if right else cut*x),(x,)))
        f=n/d;g=s.factor(f.subs(t,cut)-f.subs(t,beta));assert g>0;gaps.append(g)
    g,h=gaps
    print('same-u irreducible deterministic regret >=',float(min(g,h)), 'randomized >=',float(g*h/(g+h)), 'gaps',*[float(x) for x in gaps])
