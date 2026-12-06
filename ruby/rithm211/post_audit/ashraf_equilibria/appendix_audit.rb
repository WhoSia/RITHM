require 'json'
module AppendixAudit
  module_function
  N=18
  def payoff(s) = 720-(756-66*s+5*s*s)
  def profiles
    (0..11).flat_map do |m|
      (0..5).map do |s|
        k=N-m-s
        p=(Rational(58,5)-m)/(k-1)
        mean=s+k*(1-p)
        var=k*p*(1-p)
        {m:m,s:s,k:k,p:p,mean_s:mean,var_s:var,iid_switch:2*var,conditional_switch:(12-m)*(1-p)+(6-s)*p,mean_pay:(-36+66*mean-5*(mean*mean+var))/N}
      end
    end
  end
  def observed(source)
    # Table 5, rounds 51–100: 50 transitions (including 50→51).
    switches=%w[3.64 6.70 5.16 6.50 5.46 5.80 5.12 5.60 3.42 4.54]
    source.fetch('sample').fetch('sessions').map.with_index do |row,i|
      sum,sq=row.fetch('moments')[1].fetch(0)
      mean=Rational(sum,50); var=Rational(sq,50)-mean*mean
      w=Rational(switches[i]); gap=2*var-w
      # cyclic wraparound replaces just one transition; exact deterministic bound
      lo=gap-Rational(18,50); hi=gap+Rational(18,50)
      {session:i+1,group:row.fetch('group'),mean_s:mean,var_s:var,observed_switch:w,gap:gap,cyclic_gap_lo:lo,cyclic_gap_hi:hi,sign:lo>0 ? 'positive' : hi<0 ? 'negative' : 'unresolved'}
    end
  end
  def serialize(x)
    case x
    when Rational then {exact:x.to_s,value:x.to_f}
    when Array then x.map{|v|serialize(v)}
    when Hash then x.transform_values{|v|serialize(v)}
    else x
    end
  end
end
if __FILE__==$0
  rows=AppendixAudit.profiles; obs=AppendixAudit.observed(JSON.parse(File.read(ARGV.fetch(0))))
  keys=%i[mean_s var_s iid_switch conditional_switch mean_pay]
  extrema=keys.to_h{|key| [key,{min:rows.min_by{|r|r[key]},max:rows.max_by{|r|r[key]}}]}
  puts JSON.pretty_generate(AppendixAudit.serialize({profiles:rows,extrema:extrema,observed:obs}))
end
