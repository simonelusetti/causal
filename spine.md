# Narrative
## Goal

There is a lot of "literature folklore" about a word's representation being mostly tied to its form (the lexical token) rather than its context. We take this as the representation being too tied to the form and not on meaning. 

In an effort to reduce this, and allow for more sophisticated counter factual analyses, we want to somehow decompose a word's representation into its form and meaning components.

The aim of this project is the division itself.
## Stance

We want to make a fully statistical analysis, tying everything we measure to the only invariant (and arguably the only "true") part of an encoder: the distribution of a masked slot given the unmasked tokens.

To be precise, for encoder we mean a masked language model, BERT-like. 

As such what a word is what its sentence says about it. 
# Formal
- Allowed objects: the [[meaning.formal#Def D2 — single-site conditional|single-site masked conditionals]] of a masked language model.
- Target: for each sentence $x$ and receiver slot, a pair of functions on the candidates, meaning and form, determined by the allowed objects and $x$ alone, that sum to the receiver's [[meaning.formal#Def D10 — log-update|total update]] $I$.
