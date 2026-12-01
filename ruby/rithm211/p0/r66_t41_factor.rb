# frozen_string_literal: true
require_relative 'r66_t41_measurement'
module RithmT41
  module Factor
    module_function
    # Coefficients of affine factors in (z,z*x,z*y), indexed by (G,D,U).
    def law(a,b)
      h={[0,0,0]=>1r}
      [[a,1],[b,2]].each do |actors,dir|
        actors.each do |q,s|
          raise ArgumentError,'gate/switch' unless s.between?(0,q)&&q.between?(0,1)
          t=Hash.new(0r);h.each do |key,w|
            t[key]+=w*(1-q);g=key.dup;g[0]+=1;t[g]+=w*(q-s);v=g.dup;v[dir]+=1;t[v]+=w*s
          end;h=t.reject{|_,w|w==0}
        end
      end;h
    end
    def released(a,b,alpha)
      raise ArgumentError,'intensity' unless alpha.between?(0,1)
      [a,b].map{|actors|actors.map{|q,s|raise ArgumentError,'positive gate' unless q>0&&s.between?(0,q)&&q<=1;r=q+alpha*(1-q);[r,s*r/q]}}
    end
    def audit
      types=[1r/4,1r/2,3r/4].product([1r/8,1r/4]);pairs=types.repeated_combination(2).to_a
      joint={};g_only={};switch_only={}
      pairs.product(pairs).each do |a,b|
        h=law(a,b);joint[h]=true
        g=Measurement.marginal(h,0);g_only[g]=true
        s=Hash.new(0r);h.each{|(_,d,u),w|s[[d,u]]+=w};switch_only[s]=true
      end
      {synthetic_only:true,role_multiset_worlds:pairs.size**2,joint_laws:joint.size,gate_count_laws:g_only.size,switch_count_laws:switch_only.size}
    end
  end
end
puts JSON.pretty_generate(RithmT41::Factor.audit) if $PROGRAM_NAME==__FILE__
