"""Finite exact check of conditioning.C12–C14. No model or sampling."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product
import check_conditioning as toy


def traces():
    # Keep order labels even when different permutations have the same prefix.
    for j, s in enumerate(toy.tail):
        h = len(s) - 1 - s[::-1].index(1)
        for start in toy.states:
            for v in product((0, 1), repeat=len(s)):
                x, p, suffix = start, toy.unif[start] / len(toy.tail), F(1)
                for k, i in enumerate(s):
                    f = toy.spot(i, x)
                    r = f if v[k] else 1 - f
                    if k == h:
                        proposal = 1 - r
                    if k > h:
                        suffix *= r
                    if i == 2:
                        weight = r
                    p *= r
                    x = toy.setv(x, i, v[k])
                key = (j, start, v[:h], v[h+1:], v[h])
                yield key, (p, x[2], 2*x[1]-1, weight, proposal, suffix)


def check(name):
    toy.model = name
    data = dict(traces())
    mass, score, local, proposal = (defaultdict(F) for _ in range(4))
    for i, (p, a, z, w, r, tail) in data.items():
        mass[a] += p
        score[a] += p*z
        proposal[a, w] += p/w
        j = i[:-1] + (1-i[-1],)
        pp, aa, zz, ww, rr, tt = data[j]
        assert a == aa and zz == -z
        rate = r*min(1, tt/tail)
        assert p*rate == pp*rr*min(1, tail/tt)
        local[i] = (j, rate)
    assert sum(mass.values()) == 1
    assert all(sum(b for (c,w),b in proposal.items() if c == a) == 1 for a in mass)
    V = 1 - sum(score.values())**2
    N = 1 - sum(score[a]**2/mass[a] for a in mass)
    R = 1-N/V
    if name == 'C11':
        assert R == F(1,16)
    for rho in [F(0), F(1,4)]:
        beta = rho*min(mass[a]/max(w for c,w in proposal if c==a) for a in mass)
        f = {i: row[2] for i,row in data.items()}
        previous = F(1)
        for k in range(1,4):
            avg = defaultdict(F)
            for i,(p,a,z,w,r,t) in data.items():
                avg[a,w] += p/w*f[i]
            out = {}
            for i,(p,a,z,w,r,t) in data.items():
                j,rate = local[i]
                jump = sum(min(1,v/w)*(avg[c,v]-b*f[i])
                           for (c,v),b in proposal.items() if c==a)
                out[i] = f[i]+(1-rho)*rate*(f[j]-f[i])+rho*jump
            f = out
            error = sum(p*(f[i]-score[a]/mass[a])**2 for i,(p,a,*_) in data.items())
            gain = 1-sum(row[0]*f[i]**2 for i,row in data.items())
            assert gain + error == N
            U = 1-gain/V
            assert R <= U <= previous and error <= N*(1-beta)**(2*k)
            previous = U
        print(name, 'refresh', rho, 'R', round(float(R),6), 'upper at lag 6', round(float(U),6))


if __name__ == '__main__':
    for name in ['C11','feedback','compatible']:
        check(name)
