"""Finite population checks for theory/modes.formal.md. Run python3 agent/check_modes.py.
NumPy float64 for the ring and tree. Exact fractions for the binary chain. No sampling or model files.
"""
from fractions import Fraction as F
from itertools import product, permutations

import numpy as np

ATOL = 1e-10


def close(x, y):
    np.testing.assert_allclose(x, y, atol=ATOL, rtol=ATOL)


def centre(x):
    return x - x.mean(axis=-1, keepdims=True)


def covariance(z, w):
    w = w.reshape(-1)
    z = z.reshape(len(w), -1)
    close(w.sum(), 1)
    y = z - w @ z
    return y.T @ (w[:, None] * y)


def spectrum(B, curves, y):
    """Equal weights on the supplied grid. Keep only the positive support."""
    vals, basis = np.linalg.eigh(B)
    keep = vals > ATOL
    assert vals.min() >= -ATOL
    if not keep.any():
        return np.empty(0), np.empty((len(B), 0))
    W = basis[:, keep] / np.sqrt(vals[keep])
    old = B
    for A in curves:
        assert np.linalg.eigvalsh(A).min() >= -ATOL
        assert np.linalg.eigvalsh(old - A).min() >= -ATOL
        old = A
    avg = np.mean(curves, axis=0)
    lam, u = np.linalg.eigh(W.T @ avg @ W)
    lam, g = lam[::-1], W @ u[:, ::-1]
    d = B @ g
    close(g.T @ d, np.eye(len(lam)))
    close(avg @ g, d * lam)
    close((y @ g) @ d.T, y)
    close(((y @ g) * lam) @ d.T + ((y @ g) * (1 - lam)) @ d.T, y)
    return lam, g


def ring():
    # chord_noise.S1. Indices of every 3-tensor here are left, right, candidate.
    n = 30
    ix = np.arange(n)
    eye = np.eye(n)
    P = .7 * (.5 * eye + .25 * (np.roll(eye, 1, 0) + np.roll(eye, -1, 0))) + .3/n
    power = lambda c: np.linalg.matrix_power(P, c)

    def bridge(c):
        Pc = power(c)
        return Pc[:, None, :] * Pc.T[None, :, :] / power(2*c)[:, :, None]

    full = bridge(1)
    mass = power(2)/n
    z = centre(np.log(n*full))
    y = z - np.einsum("lr,lrv->v", mass, z)
    B = covariance(z, mass)
    curves = []
    for c in (2, 4, 8):
        H = power(c-1)
        w = power(2*c)/n

        def predict(values):
            return np.einsum("al,lrv,rb->abv", H, values*mass[:, :, None],
                             H, optimize=True) / w[:, :, None]

        close(predict(full), bridge(c))
        U = predict(y)
        close(np.einsum("ab,abv->v", w, U), 0)
        A = covariance(U, w)
        curves.append(A)
        if c == 2:
            old = covariance(centre(np.log(n*bridge(c))), w)
            for k, expected in [(1, .58193329), (11, .02865919)]:
                g = np.cos(2*np.pi*k*ix/n)
                retained = (g @ A @ g)/(g @ B @ g)
                ratio = (g @ old @ g)/(g @ B @ g)
                assert abs(retained-expected) < 1e-7
                if k == 11:
                    assert abs(ratio-3.03561641) < 1e-7
                print(f"Ring k={k}: R2={retained:.8f}, log-chord ratio={ratio:.8f}")

    lam, g = spectrum(B, curves, y)
    assert len(lam) == n-1 and lam[1] > lam[2]+ATOL
    close(lam[0], lam[1])
    phase = 2*np.pi*ix/n
    reference = np.column_stack((np.cos(phase), np.sin(phase))) * np.sqrt(2/n)
    # Comparing projectors is invariant to arbitrary rotation of the tied pair.
    top = g[:, :2]
    d = B @ top
    close(d @ top.T, reference @ reference.T)
    rot = np.array([[.6, -.8], [.8, .6]])
    close((d @ rot) @ (top @ rot).T, d @ top.T)
    print("Ring leading pair:", lam[:2], "profile:",
          [round(float(g[:, 0] @ A @ g[:, 0]), 8) for A in curves])


def tree():
    # meaning.R2. Eight ordered leaves with independent children given the parent.
    P = np.array([[.84, .12, .04], [.12, .60, .28], [.04, .28, .68]])
    close(P.sum(1), 1)
    close(P, P.T)
    words = np.indices((3,)*8).reshape(8, -1).T
    f = np.eye(3)[words]
    while f.shape[1] > 1:
        f = f @ P.T
        f = f[:, ::2] * f[:, 1::2]
    joint = f[:, 0].mean(axis=-1)
    close(joint.sum(), 1)
    context = np.delete(words, 3, axis=1)
    i = context @ (3**np.arange(7))
    q = np.zeros((3**7, 3))
    q[i, words[:, 3]] = joint
    mass = q.sum(axis=1)
    z = centre(np.log(q / mass[:, None]))
    y = z - mass @ z
    B = covariance(z, mass)
    x = np.indices((3,)*7).reshape(7, -1).T
    # Match the little-endian indexing used for q.
    x = x[:, ::-1]
    offsets = np.array([-3, -2, -1, 1, 2, 3, 4])

    def prediction(mask, scores=y):
        code = x[:, mask] @ (3**np.arange(mask.sum()))
        prob = np.bincount(code, weights=mass)
        cond = np.column_stack([np.bincount(code, weights=mass * a) for a in scores.T])
        U = (cond / prob[:, None])[code]
        close((U.T * mass) @ (scores - U), 0)
        return U

    U = [prediction(abs(offsets) >= c) for c in (1, 2, 3, 4, 5)]
    close(U[0], y)
    close(U[-1], 0)
    # modes.C13: the previous prediction averages to the next one.
    for j in range(1, len(U)):
        close(prediction(abs(offsets) >= j+1, U[j-1]), U[j])
    # Deliberately perturb two steps and recover the error from the residuals.
    b = [u.copy() for u in U]
    b[1] *= 2
    b[2] *= 0.5
    defects = []
    for j in range(1, len(U)):
        kept = abs(offsets) >= j+1
        defects.append(b[j] - prediction(kept, b[j-1]))
        close(b[j] - U[j], sum(prediction(kept, d) for d in defects))
    print("Nested means and accumulated errors OK")
    curves = [covariance(u, mass) for u in U[1:-1]]
    lam, g = spectrum(B, curves, y)
    # Add just the left neighbour to F2. Both terms must reconstruct the increment.
    local = prediction((abs(offsets) >= 2) | (offsets == -1)) - U[1]
    close((local @ g) @ (B @ g).T, local)
    assert len(lam) == 2 and lam[0] > lam[1] + ATOL
    print("Tree eigenvalues:", lam, "local reconstruction OK")


def visit_law(pinned):
    # State order is (receiver, near word, far word).
    states = [s for s in product((0, 1), repeat=3) if not pinned or s[2] == 1]
    orders = list(permutations(range(2 if pinned else 3)))
    law = dict.fromkeys(states, F(1, len(states)))
    def step(law):
        seen = dict.fromkeys(states, F(0))
        end = seen.copy()
        for order in orders:
            dist = {s: p/len(orders) for s,p in law.items()}
            for i in order:
                nxt = dict.fromkeys(states, F(0))
                for s,p in dist.items():
                    if i == 0:
                        seen[s] += p
                    for v in (0,1):
                        prob = F(1,2) if i == 2 else F(3 if s[i+1] == v else 1,4)
                        nxt[s[:i]+(v,)+s[i+1:]] += p*prob
                dist = nxt
            for s,p in dist.items():
                end[s] += p
        return end,seen
    law, _ = step(law)
    law, second = step(law)
    for _ in range(3):
        law, seen = step(law)
    def contexts(dist):
        return {s[1:]: sum(p for t, p in dist.items() if t[1:] == s[1:]) for s in states}
    assert contexts(second) == contexts(seen)
    assert step(law) == (law,seen)
    assert sum(seen.values()) == 1
    return sum(p for (_,b,a),p in seen.items() if b==a==1)/sum(p for (_,b,a),p in seen.items() if a==1)


def pinning():
    q, p = visit_law(False),visit_law(True)
    assert (q, p) == (F(5, 8), F(3, 4))
    u, b = 2*q - 1, 2*p - 1
    assert u*u == F(1, 16) and b*b == F(1, 4)
    assert u*u - (b-u)**2 == 0
    print('P(near=1 | far=1), P(near=1 | pin far=1):',q,p)
    print('Persistence, pinned predictor variance ratio:',(2*q-1)**2,(2*p-1)**2)


if __name__ == "__main__":
    pinning()
    ring()
    tree()
    assert spectrum(np.zeros((2, 2)), [], np.zeros(2))[0].size == 0
    print("All population checks passed.")
