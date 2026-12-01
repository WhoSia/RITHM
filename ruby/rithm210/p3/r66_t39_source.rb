# frozen_string_literal: true
require_relative 'r66_t39_gate'
require_relative 'r66_t26_source_contract'
module RithmT39
  module Source
    G=Gate; S=G::S; C=(0..6).map{|i|3*(i-4)**2}.freeze
    module_function
    def counts(rows)
      h=Hash.new{|a,k|a[k]=Array.new(7){Array.new(8,0)}}
      rows.group_by{|r|r.values_at('session','Group','trt','Period')}.each do |(sid,_,_,t),rs|
        next if Integer(t)==40
        a,b,m=rs.first.values_at('NumA','NumAnext','NumSwitchWill').map{|x|Integer(x)}
        h[sid][a][b]+=1;h[sid][a][7]+=1 if m==0
      end
      h.values
    end
    def combine(cs)
      raise ArgumentError,'empty sessions' if cs.empty?
      Array.new(7){|i|Array.new(8){|j|cs.sum{|c|c[i][j]}}}
    end
    def evaluate(ct)
      # Add one per occupancy outcome, including a true no-change diagonal
      # pseudocount; off-diagonal pseudocounts necessarily imply a change.
      p=ct.map{|r|r.take(7).map{|x|Rational(x+1,r.take(7).sum+7)}}
      gross=ct.map{|r|1-Rational(r[7]+1,r.take(7).sum+7)}
      net=p.each_index.map{|i|1-p[i][i]}
      pi=G.stationary(p);base=S.dot(pi,C);a=G.bounds(pi,C,net);b=G.bounds(pi,C,gross)
      raise 'nesting' unless a[0]<=b[0] && b[0]<=base && base<=b[1] && b[1]<=a[1]
      {baseline:base,net:a,gross:b,net_width:a[1]-a[0],gross_width:b[1]-b[0],reduction:(a[1]-a[0])-(b[1]-b[0]),pi:pi,net_lower:net,gross_lower:gross}
    end
    def audit(path,reps:1000,seed:3902)
      t=RithmT26::SourceContract;rows=t.read_rows(path);check=t.summarize(rows)
      raise 'cohort mismatch' unless check.values_at(:rows,:sessions,:group_transitions)==[34560,24,5616]
      cs=counts(rows);point=evaluate(combine(cs));rng=Random.new(seed)
      keys=%i[net_width gross_width reduction];boot=Array.new(reps){r=evaluate(combine(Array.new(cs.size){cs[rng.rand(cs.size)]}));keys.to_h{|k|[k,r[k].to_f]}}
      intervals=keys.to_h{|k|a=boot.map{|r|r[k]}.sort;[k,[a[((reps-1)*0.025).floor],a[((reps-1)*0.975).ceil]]]}
      loo=cs.each_index.map{|i|evaluate(combine(cs.each_with_index.filter_map{|x,j|x if i!=j}))[:reduction].to_f}
      {source_sha256:t::SHA,aggregate_only:true,sessions:cs.size,transitions:5616,reference:'pooled Laplace-smoothed occupancy model; state gate, unchanged conditional response assumed; not causal or a population confidence set',point:point.transform_values{|v|v.is_a?(Array) ? v.map(&:to_f) : v.to_f},cluster_percentile95:intervals,positive_bootstrap_reductions:boot.count{|x|x[:reduction]>0},reps:reps,loo_reduction_range:loo.minmax}
    end
  end
end
puts JSON.pretty_generate(RithmT39::Source.audit(ARGV.fetch(0))) if $PROGRAM_NAME==__FILE__
