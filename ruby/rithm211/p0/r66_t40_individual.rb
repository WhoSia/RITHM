# frozen_string_literal: true
require 'json'
require_relative '../../rithm210/p3/r66_t39_gate'
module RithmT40
  module Individual
    G=RithmT39::Gate; S=G::S; N=6; C=(0..N).map{|n|3*(n-4)**2}.freeze
    module_function
    def binomial(n,p)
      raise ArgumentError,'probability' unless p.between?(0,1)
      p=Rational(p);b=1
      (0..n).map{|k|v=b*p**k*(1-p)**(n-k);b=b*(n-k)/(k+1);v}
    end
    def rates(n,k)
      [1r/10+k*(n-3),1r/10-k*(n-3)]
    end
    # Given old occupancy, each actor's gate and conditional response are independent.
    def kernel(theta,k,alpha)
      raise ArgumentError,'gate/intensity' unless theta>0 && theta<1 && alpha.between?(0,1)
      q=[theta,1-theta]
      (0..N).map do |n|
        s=rates(n,k);raise ArgumentError,'infeasible baseline' unless s.zip(q).all?{|x,y|x.between?(0,y)}
        a,b=s.zip(q).map{|x,y|x*(y+alpha*(1-y))/y}
        row=Array.new(N+1,0r)
        binomial(n,a).each_with_index{|d,u|binomial(N-n,b).each_with_index{|v,j|row[n-u+j]+=d*v}}
        row
      end
    end
    def pooled_gate_count(pi,theta)
      z=Array.new(N+1,0r)
      pi.each_with_index do |w,n|
        binomial(n,theta).each_with_index{|a,i|binomial(N-n,1-theta).each_with_index{|b,j|z[i+j]+=w*a*b}}
      end;z
    end
    # Gate count and current occupancy must be paired, not separately pooled.
    def gate_covariance(pi,theta)
      mean=pi.each_with_index.sum{|w,n|w*n}
      eg=pi.each_with_index.sum{|w,n|w*(n*theta+(N-n)*(1-theta))}
      pi.each_with_index.sum{|w,n|w*(n-mean)*(n*theta+(N-n)*(1-theta)-eg)}
    end
    # Poisson bias equation, with stationary mean zero; perturbation bound span(h)*TV.
    def bias(p,c)
      pi=G.stationary(p);j=S.dot(pi,c);n=c.size
      a=Array.new(n){|i|Array.new(n){|k|(i==k ? 1 : 0)-p[i][k]+pi[k]}}
      (Matrix.rows(a).inverse*Vector.elements(c.map{|v|v-j})).to_a
    end
    def audit
      [0r,1r/100,1r/50].map do |k|
        p=kernel(1r/2,k,0);pi=G.stationary(p);j=S.dot(pi,C)
        worlds=[3r/10,1r/2,7r/10].map do |t|
          r=kernel(t,k,1);v=G.stationary(r);gap=S.dot(v,C)-j;h=bias(r,C);span=h.max-h.min
          {theta:t.to_f,gate_occupancy_covariance:gate_covariance(pi,t).to_f,stationary_cost:S.dot(v,C).to_f,gap:gap.to_f,h40:S.dot(pi,S.values(r,C,40)).to_f,bias_span:span.to_f,
           sufficient_response_error_radius:(gap.abs/(N*span)).to_f}
        end
        {feedback:k.to_f,baseline_cost:j.to_f,baseline_h40:(40*j).to_f,pooled_gate_law_equal:pooled_gate_count(pi,3r/10)==pooled_gate_count(pi,7r/10),worlds:worlds}
      end
    end
  end
end
puts JSON.pretty_generate(RithmT40::Individual.audit) if $PROGRAM_NAME==__FILE__
