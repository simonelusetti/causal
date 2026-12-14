# Narrative
## Goal

There is a lot of "literature folklore" about a word's representation being mostly tied to its form (the lexical token) rather than its context. We take this as the representation being too tied to the form and not on meaning. 

In an effort to reduce this, and allow for more sophisticated counter factual analyses, we want to somehow decompose a word's representation into its form and meaning components.

The aim of this project is the division itself.

## Stance

To be precise, for encoder we mean a masked language model, BERT-like.

As such what a word is what its sentence says about it.

## Commitments

We want to make a fully statistical analysis, tying everything we measure to the only invariant (and arguably the only "true") part of an encoder: the distribution of a masked slot given the unmasked tokens.

Our hypothesis is that distinctions of form tend to lose their influence faster with distance than distinctions of meaning. Both can contribute strongly nearby. A continuous spectrum is possible. Whether these rates distinguish meaning from form is an empirical question.

# Formal

**Inputs.** [[meaning.formal#Def D2 — single-site conditional|Single-site predictions]] $F=(f_k)_{k\in P}$ only, fixed length and receiver. Declare the candidate set $K$, [[modes.formal#Def D1 — full score and reference population|context law]] $Q$, reaches and [[modes.formal#Def D4 — reach weighting and support|weights]] $w$. Default $Q=Q_*$ from the [[conditioning.formal#Def D1 — common receiver visit|stationary free receiver visit]]. Declare any finite alternative $Q_t$ explicitly. [[conditioning.formal#Clm C2 — stationary and finite populations|Compatibility]] gives $Q_*=p_J$. A corpus law is an external input.

**Target.** For $X\sim Q$ and every retained set $S$, recover [[modes.formal#Def D2 — conditional prediction of the full score|conditional means]] $U_S=\mathbb E_Q[Y\mid X_S]$ or bound the [[modes.formal#Clm C6 — error of a chain predictor|prediction error]]. $Y$ is the centred [[meaning.formal#Def D10 — log-update|full log update]] on $K$.

**Recovery.** For $Q_\eta$, [[conditioning.formal#Clm C4 — conditional readout|weight the final redraws]] of $S$. Use the [[conditioning.formal#Clm C6 — persistence bracket|population bounds]] for fixed contrasts and the [[conditioning.formal#Clm C10 — ordered mode bounds|ordered bounds]] for the spectrum. Separate [[conditioning.formal#Clm C9 — independent outer pairs|outer sampling error]] from [[conditioning.formal#Clm C8 — changing the context law|changing the visit law]].

**Output.** [[modes.formal#Clm C3 — modes ordered by persistence|Persistence spectrum]] and [[modes.formal#Clm C4 — reconstruction and identifiable subspaces|reconstruction]] $I=\bar I\mathbf1+\mu+\sum_i(Bg_i)(g_i^\top Y)$ on support. Resolve [[modes.formal#Clm C5 — decomposing a nearby contribution|nearby increments]] in the same eigenspaces. Keep [[meaning.formal#Def D11 — reach profile and local remainder|the pair]] $(m_c,I-m_c)$ as the distance comparison. A two-way split additionally requires [[modes.formal#Def D5 — selecting a persistent component|a filter]] $h$.

**Linguistic criterion.** [[modes.formal#Asm A1 — linguistic interpretation of persistence|Test]] $\delta>0$ on independently specified matched contrasts. This is an empirical hypothesis.
