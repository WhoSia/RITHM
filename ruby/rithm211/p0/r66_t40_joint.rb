# frozen_string_literal: true
require_relative 'r66_t40_individual'
require_relative '../../rithm210/p3/r66_t26_source_contract'
module RithmT40
  module Joint
    I=Individual; S=RithmT26::SourceContract
    module_function
    def records(rows)
      rows.group_by{|r|r.values_at('session','Group','trt','Period')}.filter_map do |(sid,_,t,k),rs|
        next if Integer(k)==40
        n=Integer(rs.first['NumA']);d=rs.sum{|r|Integer(r['switchAtoBWill'])};u=rs.sum{|r|Integer(r['switchBtoAWill'])}
        raise 'direction counts' unless d.between?(0,n)&&u.between?(0,6-n)
        [sid,t,n,d,u]
      end
    end
    def fit(rows)
      h=Hash.new{|a,k|a[k]=Hash.new(0)}
      rows.each{|_,t,n,d,u|h[[t,n]][[d,u]]+=1};h
    end
    def laws(ct,n,strength:12)
      raise ArgumentError,'strength' unless strength>0
      k=ct.values.sum
      a=(ct.sum{|(d,_),v|d*v}+0.5)/(n*k+1);b=(ct.sum{|(_,u),v|u*v}+0.5)/((6-n)*k+1)
      x=I.binomial(n,a.to_r).map(&:to_f);y=I.binomial(6-n,b.to_r).map(&:to_f)
      p={};x.each_with_index{|v,d|y.each_with_index{|w,u|p[[d,u]]=v*w}}
      [p,p.to_h{|key,v|[key,(ct[key]+strength*v)/(k+strength)]}]
    end
    def evaluate(rows,strength:12,reps:2000,seed:4001)
      ss=rows.map(&:first).uniq.sort;raise ArgumentError,'sessions' unless ss.size>=2
      folds=ss.map do |sid|
        h=fit(rows.reject{|r|r.first==sid});cache={};scores=[0.0,0.0];n=0
        rows.each do |s,t,i,d,u|
          next unless s==sid
          p=cache[[t,i]]||=laws(h[[t,i]],i,strength:strength)
          p.each_with_index{|v,j|scores[j]-=Math.log(v.fetch([d,u]))};n+=1
        end
        [n,*scores.map{|v|v/n}]
      end
      d=folds.map{|_,a,b|b-a};rng=Random.new(seed);bs=Array.new(reps){Array.new(ss.size){d[rng.rand(ss.size)]}.sum/ss.size}.sort
      {sessions:ss.size,targets:folds.sum(&:first),strength:strength,independent_logloss:folds.sum{|r|r[1]}/ss.size,joint_logloss:folds.sum{|r|r[2]}/ss.size,joint_minus_independent:d.sum/ss.size,joint_better_sessions:d.count(&:negative?),paired_fold_resampling95:[bs[((reps-1)*0.025).floor],bs[((reps-1)*0.975).ceil]]}
    end
    def audit(path)
      rows=S.read_rows(path);check=S.summarize(rows);raise 'cohort mismatch' unless check.values_at(:rows,:sessions,:group_transitions)==[34560,24,5616]
      rs=records(rows);{aggregate_only:true,source_sha256:S::SHA,reference:'analyst-observed old occupancy and treatment, joint direction counts; leave entire session out; fixed shrinkage strengths, overlapping train folds',results:[3,12,48].map{|v|evaluate(rs,strength:v)}}
    end
  end
end
puts JSON.pretty_generate(RithmT40::Joint.audit(ARGV.fetch(0))) if $PROGRAM_NAME==__FILE__
