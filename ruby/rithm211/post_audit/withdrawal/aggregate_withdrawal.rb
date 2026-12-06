# frozen_string_literal: true
require 'csv'
require 'json'
# Secondary public aggregate replay; no causal or independent-person inference.
module AggregateWithdrawal
  module_function
  PRE=[1,2,3,4,5,8,9,10,11,12,15,16].freeze
  DURING=[17,18].freeze
  POST=[19,22,23,24,25,26].freeze
  ARMS=%w[control treat].freeze
  def mean(xs)
    raise ArgumentError,'empty' if xs.empty?
    xs.sum.to_r/xs.size
  end
  def parse(path)
    table=CSV.read(path,headers:true)
    expected=%w[day control_mean treat_mean control_n treat_n]
    raise ArgumentError,'schema mismatch' unless table.headers==expected
    out={}
    table.each do |r|
      day=Integer(r.fetch('day'));raise ArgumentError,'duplicate day' if out.key?(day)
      out[day]=ARMS.to_h do |arm|
        n=Integer(r.fetch("#{arm}_n")); p=Rational(r.fetch("#{arm}_mean"))
        raise ArgumentError,'invalid count or proportion' unless n>0 && p.between?(0,1)
        k=(p*n).round
        raise ArgumentError,'cannot reconstruct integer numerator' if (p*n-k).abs>Rational(1,10**8)
        [arm,[k,n]]
      end
    end
    raise ArgumentError,'unexpected day set' unless out.keys.sort==(PRE+DURING+POST).sort
    out
  end
  def summarize(d)
    roster=ARMS.to_h do |a|
      ns=(PRE+POST).map{|t|d.fetch(t).fetch(a)[1]}.uniq
      raise ArgumentError,'pre/post denominator not constant' unless ns.size==1
      [a,ns.first]
    end
    rate=->(t,a){k,n=d.fetch(t).fetch(a);Rational(k,n)}
    group=->(ts,a){mean(ts.map{|t|rate.call(t,a)})}
    gap=->(ts){group.call(ts,'treat')-group.call(ts,'control')}
    pre=gap.call(PRE); post=gap.call(POST)
    did=post-pre
    # Same number of pre days in both splits, descriptive falsification diagnostic.
    placebo=gap.call(PRE.last(6))-gap.call(PRE.first(6))
    windows=[1,2,3,6].to_h{|n|[n,(gap.call(POST.first(n))-pre).to_f]}
    # Fixed baseline cohort count, worst/best case missing outcomes during strike.
    bounds=ARMS.to_h do |a|
      lo=[];hi=[];DURING.each do |t|
        k,n=d.fetch(t).fetch(a);total=roster.fetch(a)
        raise ArgumentError,'during denominator exceeds pre/post roster' if n>total
        lo<<Rational(k,total);hi<<Rational(k+total-n,total)
      end
      [a,[mean(lo).to_f,mean(hi).to_f]]
    end
    {source:'third-party derived daily aggregate; no original individual panel',outcome:'reported modal-route share',roster:roster,pre:ARMS.to_h{|a|[a,group.call(PRE,a).to_f]},post:ARMS.to_h{|a|[a,group.call(POST,a).to_f]},pre_gap:pre.to_f,post_gap:post.to_f,did:did.to_f,did_exact:did.to_s,pre_placebo:placebo.to_f,post_prefix_did:windows,during_missing_bounds:bounds,daily:(PRE+DURING+POST).map{|t|{day:t,phase:PRE.include?(t) ? 'pre' : POST.include?(t) ? 'post' : 'during',control:rate.call(t,'control').to_f,treat:rate.call(t,'treat').to_f}},inference:'descriptive take-up-defined groups; no randomization, standard error, or causal ATT claim'}
  end
end
puts JSON.pretty_generate(AggregateWithdrawal.summarize(AggregateWithdrawal.parse(ARGV.fetch(0)))) if $PROGRAM_NAME==__FILE__
