from fractions import Fraction
from itertools import product
from collections import defaultdict
from math import comb
# Independent direct enumeration: conditional hypergeometric transition overlap
# factorization, and integer gap formula.
for k in (1,2,3):
    counts=defaultdict(int)
    for bits in product((0,1),repeat=3*k):
        a,b,c=[bits[j*k:(j+1)*k] for j in range(3)]
        key=(sum(a),sum(b),sum(c),sum(i*j for i,j in zip(a,b)),sum(i*j for i,j in zip(b,c)))
        counts[key]+=1
    def hg(a,b,o):
        return Fraction(comb(a,o)*comb(k-a,b-o),comb(k,b))
    for (a,b,c,o1,o2),n in counts.items():
        assert Fraction(n,2**(3*k))==Fraction(comb(k,a)*comb(k,b)*comb(k,c),2**(3*k))*hg(a,b,o1)*hg(b,c,o2)
print('exact overlap factorization PASS k=1,2,3')
