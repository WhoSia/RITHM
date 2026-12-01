# frozen_string_literal: true
require 'json'
module R66T42
  R = ->(n,d=1) { Rational(n,d) }
  S = R.call(1,10)
  Q = [R.call(1,10),R.call(3,10),R.call(1,2),R.call(7,10)].freeze
  W = [[R.call(1,4),0,R.call(3,4),0],[0,R.call(3,4),0,R.call(1,4)]].freeze
  QB = R.call(3,10)
  COST = [R.call(2,5),R.call(11,10),R.call(4)].freeze # n^2+(2-n)^2/10
  module_function
  def moment(w,k)
    Q.zip(w).sum { |q,p| p*q**k }
  end
  # Finite-difference construction: matching moments through group size m.
  def moment_twins(m)
    raise ArgumentError unless m.is_a?(Integer) && m>=1
    k=m+1
    q=(0..k).map { |j| Rational(j+1,k+2) }
    w=(0..k).map { |j| (1..j).reduce(1) { |v,i| v*(k-i+1)/i } }
    norm=2**(k-1)
    [q, [0,1].map { |parity| w.each_with_index.map { |v,j| j%2==parity ? Rational(v,norm) : 0 } }]
  end
  def categorical(q)
    [1-q,q-S,S]
  end
  # Full labelled emission: 0=inactive, 1=reconsider/no switch, 2=switch.
  # route_a is one Boolean per actor; independent conditional on fresh Q.
  def emission(route_a,w)
    [0,1,2].repeated_permutation(route_a.size).to_h do |cats|
      p=Q.zip(w).sum do |q,weight|
        weight*route_a.zip(cats).map { |a,c| categorical(a ? q : QB)[c] }.reduce(1,:*)
      end
      [cats,p]
    end
  end
  def transition(w,alpha=0)
    raise ArgumentError unless (0..1).cover?(alpha)
    (0..2).map do |n|
      row=Array.new(3,0)
      Q.zip(w).each do |q,weight|
        a=S*(q+alpha*(1-q))/q
        b=S*(QB+alpha*(1-QB))/QB
        [0,1].repeated_permutation(2).each do |switches|
          probs=[a]*n+[b]*(2-n)
          p=weight*probs.zip(switches).map { |v,x| x==1 ? v : 1-v }.reduce(1,:*)
          dest=n-switches.take(n).sum+switches.drop(n).sum
          row[dest]+=p
        end
      end
      row
    end
  end
  def stationary(p)
    # exact Gaussian elimination, last equation replaced by normalization
    n=p.size
    a=Array.new(n) { |i| Array.new(n) { |j| p[j][i]-(i==j ? 1 : 0) }+[0] }
    a[-1]=Array.new(n,1)+[1]
    n.times do |i|
      k=(i...n).find { |j| a[j][i]!=0 } or raise 'singular'
      a[i],a[k]=a[k],a[i]
      v=a[i][i]; a[i]=a[i].map { |x| Rational(x,v) }
      n.times do |j|
        next if i==j
        v=a[j][i]; a[j]=a[j].zip(a[i]).map { |x,y| x-v*y }
      end
    end
    a.map(&:last)
  end
  def cost(pi)
    pi.zip(COST).sum { |p,c| p*c }
  end
  def binomial_pi(p)
    [(1-p)**2,2*p*(1-p),p**2]
  end
  # Each actor's type independently sampled once (persistent) or redrawn per period.
  # Baseline s is constant for each type/direction; the stationary route is type-independent.
  TYPES=[R.call(1,5),R.call(4,5)].freeze
  PERSIST_QB=R.call(5,14)
  def persistent_emission(route_a)
    probs=route_a.map do |a|
      a ? (0..2).map { |c| TYPES.sum { |q| categorical(q)[c] }/2 } : categorical(PERSIST_QB)
    end
    [0,1,2].repeated_permutation(route_a.size).to_h { |cats| [cats,probs.zip(cats).map { |p,c| p[c] }.reduce(1,:*)] }
  end
  def persistent_p(alpha,refresh:)
    b=S*(PERSIST_QB+alpha*(1-PERSIST_QB))/PERSIST_QB
    a=TYPES.map { |q| S*(q+alpha*(1-q))/q }
    refresh ? b/(b+a.sum/2) : a.sum { |x| b/(b+x) }/2
  end
  def lag_cov(refresh:)
    return 0 if refresh
    # conditional on two consecutive no-switch periods on route A
    v=TYPES.map { |q| (q-S)/(1-S) }
    v.sum { |x| x*x }/2-(v.sum/2)**2
  end
  def risk(g,h)
    raise ArgumentError unless g>0 && h>0
    g*h/(g+h)
  end
  def encode(v)
    case v
    when Rational then {exact:v.to_s,decimal:v.to_f}
    when Array then v.map { |x| encode(x) }
    when Hash then v.transform_values { |x| encode(x) }
    else v
    end
  end
  def results
    base=cost(stationary(transition(W[0])))
    common=W.map { |w| cost(stationary(transition(w,1))) }
    persistent=[false,true].map { |r| cost(binomial_pi(persistent_p(1,refresh:r))) }
    encode({baseline:base,common_release:common,common_regret:risk(base-common[0],common[1]-base),common_dose:(0..10).map { |i| a=R.call(i,10); [a,*W.map { |w| cost(stationary(transition(w,a))) }] },persistent_release:persistent,persistent_regret:risk(base-persistent[1],persistent[0]-base),persistent_lag_cov:lag_cov(refresh:false),refreshed_lag_cov:lag_cov(refresh:true)})
  end
end
puts JSON.pretty_generate(R66T42.results) if $PROGRAM_NAME==__FILE__
