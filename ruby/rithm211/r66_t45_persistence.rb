# frozen_string_literal: true
require_relative 'r66_t42_dependent_revision'
require_relative 'r66_t43_moment_bounds'
module R66T45Persistence
  module_function
  M=R66T42; T=R66T43
  WORLDS=[[[Rational(1,10),Rational(1,4)],[Rational(1,2),Rational(3,4)]],[[Rational(7,20),Rational(12,13)],[1.to_r,Rational(1,13)]]].freeze
  def transition(world,d,rho)
    raise ArgumentError unless (0..1).cover?(d) && rho>=0 && rho<1
    states=(0..2).to_a.product((0...world.size).to_a)
    states.map do |n,z|
      q,_=world[z];a=M::S*(q+d*(1-q))/q;b=M::S*(M::QB+d*(1-M::QB))/M::QB
      row=Array.new(states.size,0)
      [0,1].repeated_permutation(2).each do |s|
        p=([a]*n+[b]*(2-n)).zip(s).map{|x,k| k==1 ? x : 1-x}.reduce(1,:*)
        nn=n-s.take(n).sum+s.drop(n).sum
        world.each_with_index{|(_,w),zz|row[world.size*nn+zz]+=p*((1-rho)*w+(z==zz ? rho : 0))}
      end
      row
    end
  end
  def cost(world,d,rho)
    pi=M.stationary(transition(world,d,rho));pi.each_slice(world.size).map(&:sum).zip(M::COST).sum{|p,c|p*c}
  end
  def reset_moments(world,d)
    a=world.map{|q,w|[M::S*(q+d*(1-q))/q,w]};[a.sum{|p,w|p*w},a.sum{|p,w|p*p*w}]
  end
  # Baseline two consecutive no-switch A decisions condition on an event independent of Q.
  def baseline_gate_lag_cov(world,rho)
    mean=world.sum{|q,w|q*w};variance=world.sum{|q,w|w*(q-mean)**2}
    rho*variance/(1-M::S)**2
  end
  def results
    WORLDS.map do |w|
      [0,Rational(1,2),Rational(9,10),Rational(99,100)].map do |rho|
        costs=(0..100).map{|i|cost(w,Rational(i,100),rho)};m=costs.min
        {rho:rho.to_f,baseline:costs[0].to_f,full:costs[-1].to_f,grid_min:m.to_f,grid_dose:costs.index(m)/100.0,baseline_gate_lag_cov:baseline_gate_lag_cov(w,rho).to_f}
      end
    end
  end
end
puts JSON.pretty_generate(R66T45Persistence.results) if $PROGRAM_NAME==__FILE__
