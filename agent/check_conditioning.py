"""Exact path enumeration for theory/conditioning.formal.md. Standard library only."""
from fractions import Fraction as F
from collections import Counter, defaultdict
from itertools import product, permutations, combinations_with_replacement
from math import factorial

states = list(product((0, 1), repeat=3))  # receiver, near, far
orders = list(permutations(range(3)))
unif = {s: F(1, 8) for s in states}
joint = {s: F(i, 36) for s, i in zip(states, [1, 3, 7, 5, 4, 8, 2, 6])}


def spot(i, s):
    if model == 'compatible':
        return joint[setv(s, i, 1)] / (joint[setv(s, i, 0)] + joint[setv(s, i, 1)])
    if i == 0:
        return F(1 + 2 * s[1], 4)
    if i == 1:
        return F(1 + 2 * s[2], 4)
    if model == 'C11':
        return F(1, 2)
    return F(1 + 3 * s[1] + s[0], 6)


def setv(s, i, v):
    return s[:i] + (v,) + s[i + 1:]


def paths(initial, schedules, retained, force=True):
    # With force=False retain the original free path probabilities and tag last draws.
    result = defaultdict(F)
    for seq in schedules:
        last = {i: len(seq) - 1 - seq[::-1].index(i) for i in retained}
        law = {(x, F(1)): p / len(schedules) for x, p in initial.items()}
        for j, i in enumerate(seq):
            new = defaultdict(F)
            for (s, w), p in law.items():
                prob = spot(i, s)
                for v, m in enumerate([1 - prob, prob]):
                    if last.get(i) == j:
                        if not force or v == retained[i]:
                            new[setv(s, i, v), w * m] += p if force else p * m
                    else:
                        new[setv(s, i, v), w] += p * m
            law = new
        for key, p in law.items():
            result[key] += p
    assert sum(result.values()) == 1
    return result


def stationary():
    # Solve pi T = pi with one equation replaced by the mass constraint.
    rows = [paths({x: F(1)}, orders, {}) for x in states]
    a = [[r[y, F(1)] - int(x == y) for x, r in zip(states, rows)] + [F(0)] for y in states]
    a[-1] = [F(1)] * 9
    for i in range(8):
        k = next((j for j in range(i, 8) if a[j][i]))
        a[i], a[k] = (a[k], a[i])
        a[i] = [x / a[i][i] for x in a[i]]
        for j in range(8):
            if j != i:
                a[j] = [x - a[j][i] * y for x, y in zip(a[j], a[i])]
    pi = {x: r[-1] for x, r in zip(states, a)}
    assert min(pi.values()) > 0 and all((sum((r[y, F(1)] * pi[x] for x, r in zip(states, rows))) == pi[y] for y in states))
    return pi
prefixes = [o[:o.index(0)] for o in orders]
tail = [o + p for o in orders for p in prefixes]


def marginal(law, weighted):
    q = defaultdict(F)
    for (x, w), p in law.items():
        q[x[1:]] += p * (w if weighted else 1)
    return dict(q)


def bags(proposal, m):
    """Enumerate iid path multisets with their exact probabilities."""
    for bag in combinations_with_replacement(proposal, m):
        mult = factorial(m)
        p = F(1)
        for k, n in Counter(bag).items():
            mult //= factorial(n)
            p *= proposal[k] ** n
        yield (bag, mult * p)


def check(pi, station):
    # Derive the target by propagating the free law separately, then filtering.
    start = pi if station else {s: p for (s, w), p in paths(pi, orders, {}).items()}
    q = marginal(paths(start, prefixes, {}), False)
    if station and model == 'compatible':
        assert pi == joint
        assert q == {x: sum((p for s, p in joint.items() if s[1:] == x)) for x in q}
    for a1, a2 in product([None, 0, 1], repeat=2):
        a = {i: v for i, v in enumerate([a1, a2], 1) if v is not None}
        target = {x: p for x, p in q.items() if all((x[i - 1] == v for i, v in a.items()))}
        draws = paths(pi, tail, a)
        assert marginal(draws, True) == target
        free = paths(pi, tail, a, force=False)
        tagged = {k: p for k, p in free.items() if all((k[0][i] == v for i, v in a.items()))}
        assert tagged == {k: p * k[1] for k, p in draws.items()}
        e = sum(target.values())
        if a == {2: 1}:
            near = target[1, 1] / e
            raw = marginal(draws, False)[1, 1]
            print(model, 'stationary' if station else 'one sweep', 'correct', float(near), 'unweighted', float(raw))
            if station and model == 'C11':
                assert near == F(5, 8)
            if station and model == 'feedback':
                assert near != raw
        # Aggregate paths preserving both their terminal contexts and their weights.
        proposal = defaultdict(F)
        for (x, w), p in draws.items():
            proposal[x[1:], w] += p
        post = defaultdict(F)
        for (x, w), p in tagged.items():
            post[x[1:], w] += p / e
        assert sum(post.values()) == 1
        # Scalar test signal. For C11 and feedback this is log-odds / log(3).
        z = {k: 2 * k[0][0] - 1 for k in post}
        u = sum((post[k] * v for k, v in z.items()))
        # z is in {-1,1}. All arithmetic including the path probabilities is exact.
        # Enumerate unordered candidate sets to check the posterior-mean bounds.
        floor = min(k[1] for k in proposal)
        rate = sum(p * (k[1] * (z[k] - u)) ** 2 for k, p in proposal.items()) / floor ** 2
        prev = F(1)
        for m in [1, 2, 3, 4]:
            # One true path plus m-1 forced proposals, symmetrised.
            mass = mean = second = F(0)
            for bag, p in bags(proposal, m):
                tot = sum((k[1] for k in bag))
                h = sum((k[1] * z[k] for k in bag)) / tot
                p *= tot / (m * e)
                mass += p
                mean += p * h
                second += p * h * h
            assert mass == 1 and mean == u and (u * u <= second <= prev)
            # Verify against an independently enumerated true path in a fixed slot.
            direct = F(0)
            for k, pk in post.items():
                for bag, p in bags(proposal, m - 1):
                    full = (k,) + bag
                    h = sum((j[1] * z[j] for j in full)) / sum((j[1] for j in full))
                    direct += pk * p * h * h
            assert direct == second
            # A separate predictor using only the retained cell and fresh proposals.
            b = bb = F(0)
            for bag, p in bags(proposal, m):
                pred = sum((k[1] * z[k] for k in bag)) / sum((k[1] for k in bag))
                b += p * pred
                bb += p * pred ** 2
            low = 2 * u * b - bb
            assert low <= u * u <= second
            assert second - low == second - 2 * mean * b + bb
            assert u * u - low <= rate / m
            assert second - u * u <= rate / (m * e)
            prev = second
            if station and model == 'C11' and (a == {2: 1}):
                assert second == F(1, 16) + F(15, 16 * m)
                print('  C11, paths:', m, 'conditional second moment:', second)

    return q


def residual(q, sites):
    cells = defaultdict(F)
    scores = defaultdict(F)
    for x, p in q.items():
        a = tuple(x[i] for i in sites)
        cells[a] += p
        scores[a] += p * (2 * x[0] - 1)
    return 1 - sum(scores[a] ** 2 / p for a, p in cells.items())


def check_drift(q0, qstar):
    rows = [paths({x: F(1)}, orders, {}) for x in states]
    alpha = sum(min(r[y, F(1)] for r in rows) for y in states)
    tv = sum(abs(q0[x] - qstar[x]) for x in q0) / 2
    assert 0 < alpha <= 1 and tv <= 1 - alpha
    v, vs = residual(q0, ()), residual(qstar, ())
    assert min(v, vs) > 0 and abs(v - vs) <= 4 * tv
    for sites in [(), (0,), (1,), (0, 1)]:
        n, ns = residual(q0, sites), residual(qstar, sites)
        assert abs(n - ns) <= 4 * tv
        assert abs(n / v - ns / vs) <= min(1, 8 * tv / max(v, vs))


if __name__ == '__main__':
    for model in ['C11', 'feedback', 'compatible']:
        check_drift(check(unif, False), check(stationary(), True))
    print('54 exact cell comparisons passed, including 216 batch bounds and 12 persistence drift checks.')
