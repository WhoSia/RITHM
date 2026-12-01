# frozen_string_literal: true
require 'matrix'
require_relative 'r66_t35_span'
module RithmT39
  module Gate
    S=RithmT35::Span
    module_function
    def stationary(p)
      S.validate(p,Array.new(p.size,0));n=p.size
      a=Array.new(n){|i|Array.new(n){|j|Rational(p[j][i])-(i==j ? 1 : 0)}}
      a[-1]=Array.new(n,1r)
      v=(Matrix.rows(a).inverse*Vector.elements(Array.new(n-1,0)+[1])).to_a
      raise ArgumentError,'not a unique stationary law' unless v.all?{|x|x>=0} && v.sum==1
      v
    rescue ExceptionForMatrix::ErrNotRegular
      raise ArgumentError,'not a unique stationary law'
    end
    def release(p,q)
      S.validate(p,Array.new(p.size,0))
      raise ArgumentError,'gate' unless q.size==p.size && q.each_with_index.all?{|x,i|x>0 && x<=1 && x>=1-p[i][i]}
      p.each_with_index.map{|row,i|row.each_with_index.map{|v,j|e=i==j ? 1 : 0;e+(v-e)/Rational(q[i])}}
    end
    def reweight(pi,q)
      raise ArgumentError,'weights' unless pi.size==q.size && pi.all?{|x|x>=0} && pi.sum==1 && q.all?{|x|x>0 && x<=1}
      w=pi.zip(q).map{|x,y|x*Rational(y)};w.map{|x|x/w.sum}
    end
    # Positive lower bounds. Every extremum of a linear-fractional mean on
    # a box is attained by a threshold in the ordered state costs.
    def bounds(pi,c,low)
      raise ArgumentError,'dimensions' unless pi.size==c.size && low.size==c.size && !c.empty? && low.all?{|x|x>0 && x<=1}
      order=c.each_index.sort_by{|i|c[i]};n=c.size
      qs=(0..n).flat_map{|k|a=low.dup;order.take(k).each{|i|a[i]=1};b=Array.new(n,1r);order.take(k).each{|i|b[i]=low[i]};[a,b]}
      qs.map{|q|S.dot(reweight(pi,q),c)}.minmax
    end
    def example
      p=[[3r/4,1r/4,0],[1r/8,3r/4,1r/8],[0,1r/4,3r/4]];c=[3,0,3];pi=stationary(p)
      worlds=[1r/4,3r/8,1r/2,5r/8,3r/4].map do |theta|
        q=[theta,1-theta,theta];k=release(p,q)
        {theta:theta.to_f,stationary_cost:S.dot(reweight(pi,q),c).to_f,costs:[2,5,20,40].map{|h|S.dot(pi,S.values(k,c,h)).to_f}}
      end
      {baseline_stationary_cost:S.dot(pi,c).to_f,horizons:[2,5,20,40],worlds:worlds}
    end
  end
end
