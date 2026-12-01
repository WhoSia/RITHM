# frozen_string_literal: true
require 'json'
module R66T43
  module_function
  L=Rational(19,7); H=4; BASE=Rational(33,20)
  def lower(u) = (19*u*u-80*u+100)/3.to_r
  def upper(u) = (-2*u*u+61*u-128)/3.to_r
  def feasible?(u,v) = (L..H).cover?(u) && (lower(u)..upper(u)).cover?(v)
  def rates(t,u,v)
    raise ArgumentError unless (0..1).cover?(t) && feasible?(u,v)
    [(1-t+t*u)/10.to_r, ((1-t)**2+2*t*(1-t)*u+t*t*v)/100.to_r, (1-t+t*Rational(10,3))/10.to_r]
  end
  def cost(t,u,v)
    a,c,b=rates(t,u,v)
    m=2*b/(a+b)
    x=b*b*(2-a-b)/((a+b)*(2*a-c+2*(1-a)*b-b*b))
    Rational(2,5)+Rational(7,10)*m+Rational(11,5)*x
  end
  # Sharp given the exact derivative certificate (certify_t43.py).
  def bounds(t) = [cost(t,H,lower(H)),cost(t,L,lower(L))]
  def recover(t,a,c)
    raise ArgumentError unless (0..1).cover?(t) && t>0
    u=(10*a-1+t)/t
    v=(100*c-(1-t)**2-2*t*(1-t)*u)/(t*t)
    raise ArgumentError unless feasible?(u,v)
    [u,v]
  end
  def binary_regret(t)
    low,high=bounds(t)
    g=[BASE-low,0].max; h=[high-BASE,0].max
    return [0,0] if g==0
    return [1,0] if h==0
    [g/(g+h),g*h/(g+h)]
  end
  def encode(x)
    case x
    when Rational then {exact:x.to_s,decimal:x.to_f}
    when Array then x.map{|v| encode(v)}
    when Hash then x.transform_values{|v| encode(v)}
    else x
    end
  end
  def results
    encode({u_range:[L,H],v_range:[lower(L),lower(H)],dose:(0..10).map{|i| t=Rational(i,10); [t,*bounds(t),*binary_regret(t)]}})
  end
end
puts JSON.pretty_generate(R66T43.results) if $PROGRAM_NAME==__FILE__
