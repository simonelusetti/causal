# meaning

*Narrative reading. Formal twin: [[meaning.formal]]. Earlier versions: the vault's git history.*

## The object we start from (@D2, @C2, @C3)

**Reading.** A masked language model is a set of local opinions: for each position, a guess at the word there given all the others, with one mask at a time (@D2; several masks are a cruder object, @L2). These opinions are all we trust. They do not add up to one probability distribution over sentences: BERT's disagreement with itself is as large as the interactions it models (@C2). And words sway each other strongly: summed over the other positions, single plausible swaps move a prediction by more than the weak-coupling bound allows at most positions (@O2), so the classical guarantees of fast settling and fast decay do not apply (@C3).

**Fit.** This is why every quantity below needs a construction of its own, and why how far meaning reaches has to be measured rather than bounded in advance.

## The chord: what a set of words says about the slot (@D9)

**Reading.** Pin some context words at their real values, scramble everything else (receiver included) to random tokens, and let the model re-guess the free positions one at a time (@D6, @D7). Averaging the receiver's prediction over the period where this average has stopped changing (@D8, @A1) gives $\rho_S$: what the pinned words say about the slot, with every way of filling the rest taken into account. Scrambling from random tokens guarantees that only the pinned words carry information about the sentence (@C5); the observed word itself never enters, and appears only as one candidate among its alternatives. In a real probability distribution the chord would be the ordinary conditional (@C7).

**Measures.** The joint message of any set of context words about the receiver, including what passes through the words between them.

**Fit.** Two things to keep in view. The chord reads the receiver's prediction, not how often the receiver takes each value during the scramble; in a real distribution they agree, here they need not. And the scramble also uses what the receiver tells the other positions, so only the full-context prediction is purely "receiving" (@C11: the two directions coincide in a real distribution, and BERT has none, @C2).

## Meaning and form (@D11, @C6)

**Reading.** Compare the chord with knowing nothing to get what the context says about the slot (@D10). Split the context at distance $c$. What the far words alone say is **meaning at reach $c$**; what the near words add on top is **form**. The split is exact; at $c=1$ everything is meaning, and once no words are that far, nothing is (@C6). Meaning is the whole profile over $c$.

**Measures.** How much of what the sentence says about a word can still be heard from distance $c$; summarised over candidates, how well the receiver can be reconstructed from that far (@D12).

**Fit.** This is the stance in the spine made precise: form is what the neighbours settle; meaning is what can still be told from further away, and acts on the near words too.

## How far meaning reaches is not decided in advance (@C8)

**Reading.** In physics this is the *reconstruction* question (@L8). Strong coupling and sticky sampling, both of which we see, settle nothing about it (@C8, @L9). Where information passes only from word to word, it fades exponentially with distance (@M1, @L10).

## Distinctions: which contrasts reach far (@C9, @C10)

**Reading.** List meaning at each reach over the candidates (@D13). A distinction is a direction in the span of the contrasts still alive at a given reach (@D16). If the far part is always built from the same few contrasts among candidates, each fading at its own rate (assumption A3), then:
- meaning at reach $c$ lives on the contrasts still alive at $c$, and the set of live contrasts only shrinks as $c$ grows (@C9 i, ii);
- everything in the sentence's message outside those live contrasts is form; along the live contrasts, near and far words can both contribute, so form is *not* "the fast contrasts" (@C9 iii);
- the spaces of live contrasts are nested across reach and have at most one more dimension than there are live contrasts, so meaning at every reach measured sits close to one small space fixed by the shortest of them (@C10). Which basis of that space a decomposition of the measured meaning vectors returns is not determined (interpretation, not a theorem).

**Example.** For *bank*: *shore* vs *vault* is a slow contrast, still settled by a distant *fished*; *bank* vs *banks* is fast, settled by nearby agreement and gone from meaning once those words are near. An adjacent *river* still adds to the slow contrast: that addition is form.

**Measures.** Which contrasts among candidates the far words settle, and up to which reach.

**Fit.** This only holds where effects are small (@D14): at short reach words sway each other too strongly (@O2) and the contrasts blend.

## Two models where it can be solved (@M2, @T3)

**Reading.** Both make A3 true. If words form a chain where each depends only on its neighbours (@R1), each contrast fades exponentially and has a range (@M1, @M2). If words are generated top-down from hidden ancestors, with one channel at every link (@R2), each contrast fades as a power of the distance and has an exponent instead (@T1, @T2, @T3); this stays true for random, unobserved trees and for noisy emission of words (@T4). Hierarchical models are one known way to get the power-law dependence that text shows (@L11).

## What it rests on

- **A1 Plateau** (@A1). *Plain:* the scrambled chains reach a stable average before they wander off. *Formal:* a window of sweeps exists on which the readout changes by at most $\delta$ in total variation. *Bridge:* chains enter a coherent filling quickly and leave it slowly (seen under an earlier rule, @O3). *Regime:* at most 15 free positions; not expected when everything is free. *Test:* the plateau gate of step 4. *If false:* the chord for that clipped set is still defined, but depends on an arbitrary choice of window.
- **A2 Coherence** (@A2). *Plain:* the settled chains look like real sentences to the model. *Formal:* their average pseudo-log-likelihood is at least the 5% quantile of real sentences of the same length. *Bridge:* the model is used where it was trained. *Test:* the coherence gate of step 4.
- **A3 Fixed functions** (@A3). *Plain:* across a class of sentences (say, all occurrences of a word), the far part is built from the same few contrasts, each fading at its own rate. *Formal:* $m_c=\sum_i a_i\phi_i+b\mathbf 1+e$ with $|a_i|\le B r_i(c)$, $|e|\le\eta$, the $\phi_i$ and $r_i$ shared by the class. *Bridge:* dependence in language passes through hidden structure with one channel per link (@M2, @T3). *Regime:* small effects (@D14), i.e. far reach. *Test:* step 4, Part B.

## Judgements and interpretations

- **J1.** The slowly fading contrasts of A3 are what "meaning" names (the stance).
- **J2.** Grammatical features that reach far (tense, register, agreement across clauses) count as meaning by reach.
- **I1.** On the plateau, the chord reads as a mixture over metastable fillings ("attractors"), weighted by how often chains enter each (Beltrán–Landim; Darroch–Seneta; Méléard–Villemonais). Attractors are not defined formally.
- **I2.** Reach that fades more slowly than exponentially needs coupling not carried by the words in between, such as shared hidden ancestors.
- **I3.** The mechanism for reach is clusters of fillings that the far words select (Dembo–Montanari's heuristic); whether the attractors are readings of the word is open.

## Fit

The chord (@D9) and the split (@D11) fit the stance directly. They are defined for any window of sweeps; A1 is what makes the choice of window immaterial. **Open:** every update is measured against the prior $\rho_\varnothing$, the chord with nothing pinned, which is exactly where A1 is not expected to hold; without a plateau there, the prior, and so every update, depends on an arbitrary choice of window. Whether the far part is a stable, nameable set of contrasts rests on A3, which is untested; whether those contrasts deserve the name "meaning" is J1. The measured facts behind the setting (@O1, @O2, @O3) come from reports, not from re-checks against the artefacts.
