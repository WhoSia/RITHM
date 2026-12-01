"""Exact symbolic Bernstein certificate, not a floating-point grid proof."""
import sympy as s
u,t,x,y=s.symbols('u t x y'); R=s.Rational
lo=(19*u*u-80*u+100)/3; hi=(-2*u*u+61*u-128)/3
assert s.expand(hi-lo+(u-4)*(7*u-19))==0
A=(1-t+t*u)/10; B=(1-t+t*R(10,3))/10
for V in [lo,hi]:
    C=((1-t)**2+2*t*(1-t)*u+t*t*V)/100
    J=R(2,5)+R(7,5)*B/(A+B)+R(11,5)*B**2*(2-A-B)/((A+B)*(2*A-C+2*(1-A)*B-B**2))
    N,D=s.fraction(s.factor(-s.diff(J,u)/t))
    P=s.Poly(s.expand(N.subs({u:R(19,7)+R(9,7)*x,t:y})),x,y)
    m,n=P.degree_list()
    coef=[sum(P.coeff_monomial(x**k*y**l)*s.binomial(i,k)/s.binomial(m,k)*s.binomial(j,l)/s.binomial(n,l) for k in range(i+1) for l in range(j+1)) for i in range(m+1) for j in range(n+1)]
    assert all(c>0 for c in coef)
    # Denominator explicitly positive constant times two squared factors.
    const,factors=s.factor_list(D)
    assert const>0 and all(e%2==0 for f,e in factors)
    print(f'degree={m,n}; {len(coef)} coefficients; min={min(coef)}; max={max(coef)}')
# Worst-world cost is strictly above baseline for every positive dose.
C=((1-t)**2+2*t*(1-t)*u+t*t*lo)/100
J=R(2,5)+R(7,5)*B/(A+B)+R(11,5)*B**2*(2-A-B)/((A+B)*(2*A-C+2*(1-A)*B-B**2))
print('worst-baseline:',s.factor((J.subs(u,R(19,7))-R(33,20))/t))
expr=s.factor((J.subs(u,R(19,7))-R(33,20))/t)
assert s.factor(expr-(3457991*t*t-14118678*t-7429968)/(20*(85*t+42)*(7333*t*t-28560*t-15876)))==0
# Both quadratics negative throughout [0,1] (replace t^2 by <= t).
assert 3457991-14118678<0 and 7333-28560<0
