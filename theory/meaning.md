# meaning

## What we start from

A masked language model gives, for each position $k$ of a sentence $x$, its guess at the word there when only that position is masked: a [[meaning.formal#Def D2 — single-site conditional|single-site conditional]] $f_k(\cdot\mid x_{-k})$, a distribution over the vocabulary. These guesses are the only objects we trust. They are not the conditionals of one distribution over sentences: on pairs of positions, BERT [[meaning.formal#Obs O1 — BERT-base violates the test|disagrees with itself]] by about as much as the interaction it models, so [[meaning.formal#Clm C2 — no joint|no such distribution exists]]. Words also sway each other strongly: at most positions, [[meaning.formal#Obs O2 — strong coupling at real sentences|single plausible swaps]] of the other words move the guess by more in total than the classical guarantees of fast settling and fast decay allow, so [[meaning.formal#Clm C3 — the weak-coupling guarantees do not apply|those guarantees do not apply]]. Every quantity below is built from the guesses directly, and how far meaning reaches has to be measured rather than bounded in advance. The slot under study sits at position 0; positions are counted as distances from it.

## The chord

To ask what a set $S$ of context words says about the slot, keep those words, replace every other position, the slot included, with [[meaning.formal#Def D7 — start|random tokens]], and let the model [[meaning.formal#Def D6 — chord chain|re-guess the free positions]] one at a time, pass after pass. At each pass $t$ the model's guess at the slot is [[meaning.formal#Def D8 — readout|read off]], giving a distribution $g_t$; the [[meaning.formal#Def D9 — chord distribution|chord]] is its average over a window $W$ of passes,

$$\rho_S=\frac{1}{|W|}\sum_{t\in W}g_t .$$

[[meaning.formal#Clm C5 — inputs and endpoints of the chord|It depends on the sentence only through the kept words]]: the observed word never enters, and is just one candidate among the others. With every context word kept, it is the model's ordinary full-context guess $f_0(\cdot\mid x_{-0})$.

Two assumptions make the chord usable. The chains [[meaning.formal#Asm A1 — plateau|settle]]: on some window, $g_t$ moves by at most a small $\delta$ in total variation, read on the candidate words of the section on contrasts with every other word lumped into one [[meaning.formal#Def D18 — candidate coarsening|bucket]], so which window is used changes the chord, read that way, by at most $\delta$. This is expected with up to 15 free positions, because chains [[meaning.formal#Obs O3 — chains stay in distinct fillings|fall into a coherent filling fast and leave it slowly]], and it is tested by measuring that movement directly. And the settled chains [[meaning.formal#Asm A2 — coherence|read as real sentences]]: their average pseudo-log-likelihood under the model is at least the 5% quantile of real sentences of the same length, which is tested the same way. If the guesses did come from one distribution $p$, the chord would be [[meaning.formal#Clm C7 — reading in a joint|the ordinary conditional]] $p(x_0\mid x_S)$.

## Meaning and form

What a set of words says about the slot is how far the chord moves the guess away from a [[meaning.formal#Def D10 — log-update|prior]] $\nu$, the guess when nothing about the sentence is known:

$$I_S=\log\rho_S-\log\nu,\qquad I=I_{\text{all context}} .$$

A word's form is what its immediate neighbours already settle; its meaning is what can still be told about it from further away, and it acts on the near words too. So split the context at distance $c$. With $F_c$ the positions at distance $c$ or more, [[meaning.formal#Def D11 — meaning and form at reach c|meaning at reach]] $c$ is what they say, and form is what the nearer words add:

$$m_c=I_{F_c},\qquad \mathrm{form}_c=I-m_c .$$

[[meaning.formal#Clm C6 — split and endpoints|The two add up exactly]] by construction, and at reach one everything is meaning. Meaning is the whole profile over $c$; the total-variation distance between $\rho_{F_c}$ and $\nu$, read the same way, says [[meaning.formal#Def D12 — reconstruction summary|how well the slot can be told from that far]]; lumping words together can only [[meaning.formal#Std S11 — coarsening contracts total variation|shrink]] that distance, so it is a lower bound. This is the [[meaning.formal#Lit L8 — reconstruction|reconstruction]] question of physics, and the strong coupling and slow settling we see [[meaning.formal#Clm C8 — coupling and mixing do not decide reach|do not decide it]].

There are two priors: the chord with nothing kept, $\rho_\varnothing$, and the model's full-context guess at the slot averaged over a sample $\omega$ of real sentences, the [[meaning.formal#Def D17 — corpus prior|corpus prior]] $\nu_\omega=\sum_y\omega(y)\,f_0(\cdot\mid y_{-0})$. If the guesses came from one distribution and the sentences were drawn from it, both would be the slot's [[meaning.formal#Clm C14 — the corpus prior in a joint|marginal]]. The choice never changes form, nor how meaning changes from one reach to another: it [[meaning.formal#Clm C12 — what the prior changes|shifts meaning at every reach by the same vector]],

$$m_c(\nu')=m_c(\nu)+\log\nu-\log\nu' .$$

## Which contrasts reach far

Take a class of sentences that share a set $K$ of candidates for the slot, such as every occurrence of *bank*, and read meaning as a vector over those [[meaning.formal#Def D13 — receiver class|candidates]]. Assumption [[meaning.formal#Asm A3 — fixed functions|A3]]: across the class, the far part of meaning is built from the same few contrasts $\phi_i$ between candidates, each fading with distance at its own rate $r_i$, up to a small error $e$:

$$m_c=\sum_i a_i\,\phi_i+b\,\mathbf 1+e,\qquad |a_i|\le B\,r_i(c),\qquad \max_K|e|\le\eta .$$

It is meant for [[meaning.formal#Def D14 — small-effect set|small effects]], that is far reach; it is what dependence passing through hidden structure one channel at a time produces (next section), and it is tested by checking that the far meaning vectors of different sentences in the class lie close to one common small space.

A contrast is [[meaning.formal#Def D16 — live set and live span|live]] at reach $c$ while its largest possible size $B\,r_i(c)$ is above a threshold $\varepsilon$, and a distinction is a direction in the span $V_c$ of $\mathbf 1$ and the live contrasts. [[meaning.formal#Clm C9 — meaning lives on the live functions; the rest of the update is form|Meaning at that reach lies close to the span]], within the error plus $\varepsilon$ times the dead contrasts' sizes; contrasts only drop out of it as $c$ grows; and outside it the whole update is form. Along the live contrasts near and far words both contribute, so form is not just "the fast contrasts". [[meaning.formal#Clm C10 — the live spans are nested and small|The live spans are nested and small]], $\dim V_c$ at most one more than the number of live contrasts, so meaning at every reach measured lies close to one small space, fixed by the shortest reach. Changing the prior [[meaning.formal#Clm C15 — distinctions under a change of prior|adds at most one contrast that never fades]], $\log\nu-\log\nu'$ on $K$, and none if that difference is constant there.

For *bank*: *shore* against *vault* is a slow contrast, still settled by a distant *fished*; *bank* against *banks* is fast, settled by nearby agreement and absent from meaning at reaches beyond the agreeing words. An adjacent *river* adds to the slow contrast too: that addition is form.

## Two models where A3 holds

If each word depends only on its neighbours, a [[meaning.formal#Def R1 — Markov reference model|Markov chain]] with transition eigenvalues $\lambda_i$ and eigenfunctions $\phi_i$, each contrast [[meaning.formal#Clm M1 — reach in the Markov model|fades exponentially with distance]] and [[meaning.formal#Clm M2 — the Markov model satisfies A3|A3 holds]] with $r_i(c)=|\lambda_i|^c$. If words are generated top-down from hidden ancestors with one channel per link, a [[meaning.formal#Def R2 — hidden-tree reference model|hidden tree]] with branching $q$, the contrast $\phi_i$ [[meaning.formal#Clm T1 — reach in the hidden tree|enters through the highest ancestor]] whose leaves all lie within reach, at height $h_c\approx\log_q c$, so it [[meaning.formal#Clm T2 — power-law rates|fades as a power of the distance]],

$$|\lambda_i|^{h_c}<c^{-\alpha_i}/|\lambda_i|,\qquad \alpha_i=\log_q(1/|\lambda_i|),$$

and [[meaning.formal#Clm T3 — the hidden tree satisfies A3|A3 holds]] with $r_i(c)=c^{-\alpha_i}/|\lambda_i|$. This survives [[meaning.formal#Clm T4 — random trees and emissions|random, unobserved trees and noisy emission of words]]. Hierarchical models are one known source of the [[meaning.formal#Lit L11 — hierarchical models give power laws|power-law dependence that text shows]].

## Judgements

The slowly fading contrasts of A3 are what "meaning" names. Grammatical features that reach far, such as tense, register or agreement across clauses, count as meaning.
