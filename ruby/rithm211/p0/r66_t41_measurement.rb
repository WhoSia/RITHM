# frozen_string_literal: true
require_relative 'r66_t40_individual'
module RithmT41
  module Measurement
    I=RithmT40::Individual; G=I::G; S=I::S
    module_function
    # Joint law of total opportunities G and directional switches D,U.
    def law(n,qa,qb,k)
      sa,sb=I.rates(n,k);raise ArgumentError,'infeasible gate' unless n.between?(0,6)&&sa.between?(0,qa)&&sb.between?(0,qb)&&qa<=1&&qb<=1
      h={[0,0,0]=>1r}
      [[n,qa,sa,1],[6-n,qb,sb,2]].each do |m,q,s,dir|
        m.times do
          a=Hash.new(0r);h.each do |key,w|
            a[key]+=w*(1-q);g=key.dup;g[0]+=1;a[g]+=w*(q-s);z=g.dup;z[dir]+=1;a[z]+=w*s
          end;h=a
        end
      end;h
    end
    def marginal(h,i)
      (0..6).map{|j|h.sum{|key,w|key[i]==j ? w : 0}}
    end
    def cov(h,i,j)
      h.sum{|key,w|key[i]*key[j]*w}-h.sum{|key,w|key[i]*w}*h.sum{|key,w|key[j]*w}
    end
    def risk(pa,pb,a,b,n)
      x=a;y=0r;aa=I.binomial(n,pa);bb=I.binomial(n,pb)
      aa.each_index.select{|i|aa[i]+bb[i]>0}.sort_by{|i|bb[i]==0 ? [0,0] : [1,-aa[i]/bb[i]]}.each do |i|
        u=a*aa[i];v=b*bb[i];f=[1r,(x-y)/(u+v)].min;x-=f*u;y+=f*v;break if x==y
      end;[x,y].max
    end
    def audit
      k=1r/100;p=I.kernel(1r/2,k,0);pi=G.stationary(p);base=S.dot(pi,I::C);ts=[7r/10,3r/10]
      laws=ts.map{|t|(0..6).map{|n|law(n,t,1-t,k)}}
      paired=laws.map{|hs|hs.each_with_index.sum{|h,n|pi[n]*h.sum{|key,w|(n-3)*(key[0]-3)>0 ? w : 0}}}
      localized=ts.map{|t|r=I.kernel(1r/2,k,1);r[3]=I.kernel(t,k,1)[3];r}
      loc=ts.map{|t|law(3,t,1-t,k)}
      # One-bit likelihood comparison, specified two worlds, not globally optimal quantizer.
      keys=loc[0].keys.select{|key|loc[0][key]>loc[1][key]}
      linked=loc.map{|h|keys.sum{|key|h[key]}}
      make=lambda do |kernels,events|
        j=kernels.map{|r|S.dot(G.stationary(r),I::C)};a=base-j[0];b=j[1]-base;raise 'sign' unless a>0&&b>0
        {costs:j.map(&:to_f),losses:[a.to_f,b.to_f],sensors:events.transform_values{|ps|{probabilities:ps.map(&:to_f),risks:[0,1,5,10,25,50,100].to_h{|n|[n,risk(*ps,a,b,n).to_f]}}}}
      end
      {synthetic_only:true,baseline:base.to_f,global:make.call(ts.map{|t|I.kernel(t,k,1)},{pooled:[1r/2,1r/2],paired:paired}),localized:make.call(localized,{paired_gate_count:[1r/2,1r/2],linked_switch_counts:linked,one_A_gate:ts}),local_gate_law_equal:marginal(loc[0],0)==marginal(loc[1],0),local_covariance_G_D:loc.map{|h|cov(h,0,1).to_f},local_covariance_G_U:loc.map{|h|cov(h,0,2).to_f}}
    end
  end
end
puts JSON.pretty_generate(RithmT41::Measurement.audit) if $PROGRAM_NAME==__FILE__
