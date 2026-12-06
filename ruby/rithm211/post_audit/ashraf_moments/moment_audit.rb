require 'json'
# Ashraf et al. (2023), Tables 4 and 6, printed pp. 827–828.
# Values transcribed from visual inspection; no participant-level reconstruction.
ROWS = [
 ['Control',1,5.82,2.45,8.30,5.98,1.49,9.39],
 ['Control',2,6.02,2.20,8.69,6.12,1.99,8.96],
 ['All',3,6.08,2.11,8.82,5.86,1.96,8.90],
 ['All',4,6.04,1.96,8.97,6.24,1.84,9.15],
 ['Frequent-4',5,5.96,2.18,8.70,5.88,1.99,8.88],
 ['Frequent-4',6,6.10,2.06,8.87,5.82,2.35,8.42],
 ['Frequent-4',7,6.14,2.22,8.70,5.94,1.96,8.93],
 ['Infrequent-4',8,6.12,1.96,9.00,5.80,1.90,8.94],
 ['Infrequent-4',9,6.02,1.94,8.98,5.84,1.49,9.34],
 ['Infrequent-4',10,6.20,1.90,9.08,5.74,1.90,8.91]
].freeze
N=50
R=Rational(1,200)
def q(x); Rational(x.to_s); end
def cost(s); 756-66*s+5*s*s; end
def options(mean, sd, payoff, sample:)
  m,d,p=[mean,sd,payoff].map{|x|q(x)}
  denom=sample ? N-1 : N
  sums=(0..18*N).select{|s|(q(s)/N-m).abs<=R}
  sums.flat_map do |s|
    lo=(s*s.to_r/N+denom*(d-R)**2).ceil
    hi=(s*s.to_r/N+denom*(d+R)**2).floor
    (lo..hi).filter_map do |ss|
      next unless (ss-s).even? && ss<=18*s
      mu=s.to_r/N; var=ss.to_r/N-mu*mu
      pay=40-(756-66*mu+5*(mu*mu+var))/18
      next unless (pay-p).abs<=R
      {sum:s,sumsq:ss,pay:pay,location:-(5*(mu-Rational(33,5))**2)/18,dispersion:-5*var/18}
    end
  end
end
def avg(a); a.sum.to_r/a.length; end
def interval(a); [a.min,a.max]; end
def sub(a,b); [a[0]-b[1],a[1]-b[0]]; end
def combine(v); [avg(v.map(&:first)),avg(v.map(&:last))]; end
def compute(sample:)
  sessions=ROWS.map do |g,i,m0,d0,p0,m1,d1,p1|
    a=options(m0,d0,p0,sample:sample); b=options(m1,d1,p1,sample:sample)
    deltas=a.product(b).map{|x,y| [:pay,:location,:dispersion].to_h{|k|[k,y[k]-x[k]]}}
    {group:g,session:i,counts:[a.length,b.length],moments:[a.map{|z|[z[:sum],z[:sumsq]]},b.map{|z|[z[:sum],z[:sumsq]]}],delta: deltas.empty? ? nil : [:pay,:location,:dispersion].to_h{|k|[k,interval(deltas.map{|z|z[k]})]}}
  end
  return {sessions:sessions} if sessions.any?{|s|!s[:delta]}
  groups=sessions.group_by{|s|s[:group]}.transform_values{|v|[:pay,:location,:dispersion].to_h{|k|[k,combine(v.map{|s|s[:delta][k]})]}}
  {sessions:sessions,groups:groups,all_minus_control:[:pay,:location,:dispersion].to_h{|k|[k,sub(groups['All'][k],groups['Control'][k])]}}
end
def floats(o)
 case o; when Hash; o.transform_values{|x|floats(x)}; when Array; o.map{|x|floats(x)}; when Rational; o.to_f; else o; end
end
if $PROGRAM_NAME==__FILE__
 puts JSON.pretty_generate(floats({sample:compute(sample:true),population:compute(sample:false)}))
end
