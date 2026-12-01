# frozen_string_literal: true
require_relative 'r66_t39_gate'
module RithmT39
  module Intensity
    G=Gate; S=G::S
    module_function
    def lifted(p,q,alpha)
      raise ArgumentError,'intensity' unless alpha.between?(0,1)
      k=G.release(p,q);a=Rational(alpha)
      r=q.map{|x|x+a*(1-x)}
      [k.each_with_index.map{|row,i|row.each_with_index.map{|v,j|r[i]*v+(i==j ? 1-r[i] : 0)}},q.zip(r).map{|x,y|x/y}]
    end
    def example
      p=[[19r/20,1r/20,0],[1r/20,9r/10,1r/20],[0,1r/20,19r/20]];q=[1r/10,3r/10,3r/20];c=[0,3,12];pi=G.stationary(p)
      {baseline:S.dot(pi,c).to_f,q:q.map(&:to_s),cost:c,baseline_transition:p.map{|row|row.map(&:to_s)},crossing:'9/19',points:[0r,1r/8,1r/4,3r/8,9r/19,1r/2,3r/4,1r].map do |a|
        k,w=lifted(p,q,a);j=S.dot(G.reweight(pi,w),c);{alpha:a.to_f,stationary_cost:j.to_f,gap:(j-S.dot(pi,c)).to_f}
      end}
    end
  end
end
