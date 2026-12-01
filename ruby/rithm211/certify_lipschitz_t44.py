"""Uniform derivative bounds over a rectangle containing the T43 moment fiber."""
import sympy as s
from certify_t44 import nd,bernstein,R,L,H,x,y,z
u,v,t=s.symbols('u v t'); n,d=nd(t,u,v)
sub={u:L+(H-L)*x,v:R(373,49)+(28-R(373,49))*z,t:y}
for var,cap in [(u,R(3,5)),(v,R(1,50))]:
    p=s.expand(s.diff(n,var)*d-n*s.diff(d,var))
    for sign in [-1,1]:
        poly=s.Poly((cap*d*d+sign*p).subs(sub),x,y,z)
        ds,b=bernstein(poly.as_expr(),(x,y,z))
        print(var,sign,ds,len(b),float(min(b)),flush=True)
        assert min(b)>0
