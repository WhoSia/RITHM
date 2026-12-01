# frozen_string_literal: true
require 'json'
require_relative 'r66_t43_moment_bounds'
module R66T44
  module_function
  M=R66T43
  PROBE=Rational(121579,1000000)
  ORACLE_DOSE=Rational(633169,1000000)
  H_FLOOR=Rational(154251912,100000000)
  def certificate
    g=M.cost(PROBE,M::H,M.lower(M::H))-M.cost(ORACLE_DOSE,M::H,M.lower(M::H))
    h=M.cost(PROBE,M::L,M.lower(M::L))-M::BASE
    [ [g,h].min, [M.cost(PROBE,M::H,M.lower(M::H))-H_FLOOR,h].max ]
  end
  def sensor_law(dose,u,joint:,v:M.lower(u))
    raise ArgumentError unless (0..1).cover?(dose)
    a,c,_=M.rates(dose,u,v)
    joint ? [1-2*a+c,2*(a-c),c] : [1-a,a]
  end
  def binom(n,k)
    raise ArgumentError unless (0..n).cover?(k)
    k=[k,n-k].min
    (1..k).reduce(1){|x,j| x*(n-j+1)/j}
  end
  def sample_law(p,n)
    raise ArgumentError unless n.is_a?(Integer) && n>=0 && [2,3].include?(p.size)
    if p.size==2
      (0..n).map{|i| binom(n,i)*p[0]**(n-i)*p[1]**i}
    else
      (0..n).flat_map{|i|(0..n-i).map{|j| binom(n,i)*binom(n-i,j)*p[0]**i*p[1]**j*p[2]**(n-i-j)}}
    end
  end
  # Exact minimax weighted testing for two simple worlds and two actions.
  # Return risk and boundary randomization. Both probability laws positive here.
  def minimax(p_h,p_l,g,h)
    raise ArgumentError unless p_h.size==p_l.size && p_h.sum==1 && p_l.sum==1 && g>0 && h>0 && (p_h+p_l).all?{|p|p>0}
    missed=g; false_alarm=0
    p_h.zip(p_l).sort_by{|a,b| -a.to_r/b}.each do |a,b|
      if missed-g*a<=false_alarm+h*b
        r=(missed-false_alarm).to_r/(g*a+h*b)
        return {risk: false_alarm+r*h*b,boundary:r}
      end
      missed-=g*a; false_alarm+=h*b
    end
    raise 'no crossing'
  end
  def binary_sensor(dose,n,joint:)
    g=M::BASE-M.cost(ORACLE_DOSE,M::H,M.lower(M::H))
    h=M.cost(ORACLE_DOSE,M::L,M.lower(M::L))-M::BASE
    ph=sample_law(sensor_law(dose,M::H,joint:joint),n)
    pl=sample_law(sensor_law(dose,M::L,joint:joint),n)
    minimax(ph,pl,g,h)
  end
  def same_u_witness
    u=Rational(7,2); v0=M.lower(u); v1=M.upper(u)
    a=Rational(468518,1000000); b=Rational(357882,1000000); cut=Rational(41,100)
    g=M.cost(cut,u,v0)-M.cost(a,u,v0)
    h=M.cost(cut,u,v1)-M.cost(b,u,v1)
    {u:u,lower:v0,upper:v1,high_dose:a,low_dose:b,deterministic_floor:[g,h].min,randomized_floor:g*h/(g+h)}
  end
  def same_u_binary(dose,n,joint:)
    w=same_u_witness; u=w[:u]; v0=w[:lower]; v1=w[:upper]; a=w[:high_dose]; b=w[:low_dose]
    g=M.cost(b,u,v0)-M.cost(a,u,v0)
    h=M.cost(a,u,v1)-M.cost(b,u,v1)
    p=sample_law(sensor_law(dose,u,v:v0,joint:joint),n)
    q=sample_law(sensor_law(dose,u,v:v1,joint:joint),n)
    minimax(p,q,g,h)[:risk]
  end
  # Uniform high-probability regret certificate with feasible moment fit.
  # e is a simultaneous absolute bound for a and c; any feasible fit within e of both estimates.
  # For exact optimal fit-world policy, regret <= 4e*(5.6/d+2.4/d^2).
  def confidence_multiplier(dose)
    raise ArgumentError unless dose>0 && dose<=1
    4*(Rational(28,5)/dose+Rational(12,5)/dose**2)
  end
  def confidence_bound(dose,n,delta)
    raise ArgumentError unless n>0 && delta>0 && delta<1
    confidence_multiplier(dose).to_f*Math.sqrt(Math.log(4/delta)/(2*n))
  end
  def sufficient_n(dose,target,delta)
    raise ArgumentError unless target>0 && delta>0 && delta<1
    (Math.log(4/delta)*confidence_multiplier(dose).to_f**2/(2*target**2)).ceil
  end
  def results
    {continuous_regret_certificate:certificate.map(&:to_f),probe:PROBE.to_f,endpoint_oracle_dose:ORACLE_DOSE.to_f,
     endpoint_experiment:[Rational(1,4),Rational(1,2),1.to_r].map{|d| {dose:d.to_f,results:[0,5,10,20,30,50].map{|n| {n:n,marginal:binary_sensor(d,n,joint:false)[:risk].to_f,joint:binary_sensor(d,n,joint:true)[:risk].to_f}}}},
     same_u_witness:same_u_witness.transform_values(&:to_f),
     same_u_binary_full_probe:[0,10,50].map{|n| {n:n,marginal:same_u_binary(1.to_r,n,joint:false).to_f,joint:same_u_binary(1.to_r,n,joint:true).to_f}},
     uniform_confidence:[Rational(1,4),Rational(1,2),1.to_r].map{|d| {dose:d.to_f,multiplier:confidence_multiplier(d).to_f,sufficient_n_005:sufficient_n(d,0.05,0.05)}}}
  end
end
puts JSON.pretty_generate(R66T44.results) if $PROGRAM_NAME==__FILE__
