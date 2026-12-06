import json
from pathlib import Path
r=json.loads(Path(__file__).with_name('moment_results.json').read_text())['sample']
targets=[tuple(x[0]) for s in r['sessions'] for x in s['moments']]
M=max(s for s,q in targets); Q=max(q for s,q in targets); mask=(1<<(Q+1))-1
a=[0]*(M+1);a[0]=1
for _ in range(50):
    b=[0]*(M+1)
    for s,v in enumerate(a):
        if v:
            for x in range(min(18,M-s)+1):
                b[s+x]|=v<<(x*x)
    a=[v&mask for v in b]
assert all((a[s]>>q)&1 for s,q in targets)
print(f'Feasible integer moment pairs: {len(targets)}/{len(targets)}')
