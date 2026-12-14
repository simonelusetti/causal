# Conditioning the free chain

## Which sentences count?

To ask what a distant word tells us about a nearby one, we need to see the sentences in which the distant word occurs. Holding it in place while the rest of the sentence changes can create a different population. In the [[modes.formal#Clm C11 — pinning can change the stationary answer|three-token example]] the neighbour agrees 75% of the time under pinning and only 62.5% of the time when we look back at freely drawn sentences.

Our [[conditioning.formal#Def D1 — common receiver visit|model-only population]] consists of the contexts seen just before the receiver is redrawn. Let all words move in a fresh random order each sweep. The [[conditioning.formal#Clm C1 — free sweeps|free sweep]] has a [[conditioning.formal#Clm C2 — stationary and finite populations|unique stationary law]]. We use that law by default. When the predictions come from a positive joint, this gives its context marginal. Otherwise the scan and the moment we look are part of the choice. Other scans and real sentences can give different answers.

We can also start uniformly and choose a particular visit in advance, from the second sweep onwards. This gives a population we can sample exactly. Use the same visit rule across all reaches, including both sides of a nearby increment. Agreement with the stationary answer is a separate question.

## Seeing a word at the end

Keep the last complete sweep and the part of the next one before the receiver. Suppose the far word appears twice in this history. Its first value may have affected its neighbour and then disappeared. Forcing both values would erase precisely those histories in which the word changed.

Draw the starting sentence and both orders as usual. For each visible site, [[conditioning.formal#Def D2 — final redraw proposal|force only its final draw]] to the observed token. At that instant record the probability the model gave the token. Use the actual updated sentence at every later draw. Multiply the recorded probabilities to get a weight $W$.

The weight restores the [[conditioning.formal#Clm C3 — path factorisation|probability of that history]] under free redraws. For example, when the neighbour affects the far word in return, some histories make the observed far word much likelier than others. In an [[conditioning.formal#Obs O1 — exact binary traces|exact binary example]], giving all forced histories equal weight predicts a 62.5% match. Weighting them recovers the free answer of 76.04%.

Read the candidate-centred log score $Z$ at the endpoint. The [[conditioning.formal#Clm C4 — conditional readout|conditional score]] for the retained words $a$ is
$$U_S(a)=\frac{\mathbb E_{R_a}[WZ]}{\mathbb E_{R_a}W}-\mathbb E_Q Z.$$
Here $R_a$ is the forced procedure. Averaging this answer over words we subsequently hide gives the answer for the smaller set. The same rule works when we [[modes.formal#Clm C5 — decomposing a nearby contribution|add one nearby word]]. The identity concerns expectations. A ratio computed from finitely many paths can be biased.

## How much persistence could we be missing?

A predictor that sees only the retained words gives a [[modes.formal#Clm C6 — error of a chain predictor|lower bound]] on predictable variation. For an upper bound we can let a second predictor see a little more. Take a genuine free history, read its visible words, then generate $m-1$ forced histories for those words. Hide which history was free. Each history's chance of being the free one is [[conditioning.formal#Clm C5 — shuffled batch moments|proportional to its weight]]. Their weighted mean therefore predicts the free score using all the information in the batch.

For a fixed contrast, let $z$ be its full score and $d$ that weighted mean. Make the first prediction $b$ separately, using only the visible words and fresh randomness. Sharing the free history with this predictor would invalidate the comparison. A supplied sentence alone also lacks the free history required by the upper bound.

The [[conditioning.formal#Clm C6 — persistence bracket|predictable variance]] lies between $\operatorname{Var}(z)-\mathbb E(z-b)^2$ and $\operatorname{Var}(d)$. The distance between these bounds is simply $\mathbb E(d-b)^2$. Divide by the full variance when positive. Using the same vector predictions for every contrast also bounds the [[conditioning.formal#Clm C10 — ordered mode bounds|ordered mode strengths]].

With one history the upper bound is the full variance. In the first example it falls to $1/16+15/(16m)$ of that variance. For a separate predictor made from $m$ forced histories, the general [[conditioning.formal#Clm C7 — finite batch error|width bound]] decreases as $1/m$ for fixed inputs. When many words are visible, their joint weight can be tiny. The bound can then be too loose to distinguish two modes.

## When one history takes almost all the weight

The original batch waits until the end to compare histories. A path that already makes the first visible word unlikely still gets as much computation as every other path. For several visible words, [[conditioning.formal#Def D4 — resampling at retained draws|resample after each marked draw]]. Give likely histories more descendants and let each descendant draw its own continuation. Keep the final-draw rule. Forcing a word at every visit would remove histories in which it changed.

For the upper bound keep the genuine free history alive through every stage. Its descendants can compete alongside the others. For the lower bound start a second batch from scratch using only the visible words. Earlier probabilities have already affected which histories continued, so only the last probability enters the final average.

The [[conditioning.formal#Clm C11 — persistence after resampling|same persistence bounds hold]]. A batch can still descend from one early history. Check the number of distinct ancestors alongside the disagreement between predictors. The original independent-batch rate and the claim that more histories narrow the bounds do not automatically carry over.

## Measuring what changes

We already have one history with exactly the right distribution. Generate freely, then read the visible words. Among histories that ended with those words, our history is a genuine draw. This works even for a finite visit.

Try changing the last draw of a hidden neighbour. The proposed replacement may make words drawn later much less likely. [[conditioning.formal#Def D5 — edits of an observed history|Replay those later predictions]] with their tokens held fixed. The likelihood ratio tells us how often to accept the change. Rejections count. This [[conditioning.formal#Clm C12 — conditional invariance|preserves the conditional law]] from the first edit.

After an even number of edits, half the mean squared change in score measures part of the variation the visible words leave unexplained. Subtracting that fraction of total variance from one gives an [[conditioning.formal#Clm C13 — persistence from local score changes|upper bound on persistence]]. It requires neither a fitted predictor nor a separate batch per visible sentence.

The two scores can still share details of the original history. Even infinitely many local edits can [[conditioning.formal#Clm C14 — fixed orders can retain unwanted information|leave the draw order visible]]. Occasionally proposing a whole new history removes this obstruction in the limit. It helped in [[conditioning.formal#Obs O2 — exact trace edits|three binary checks]]. Whole-history proposals may be rejected almost every time on longer sentences. The remaining question is how much of the original score survives at an affordable number of edits.

## What remains uncertain?

For the original independent proposals the width bound tends to zero as the batch grows. More independent sentences improve our estimate of its endpoints. For a contrast chosen ahead of time, [[conditioning.formal#Clm C9 — independent outer pairs|independent pairs]] give a conservative interval if the score range is known. A variance indistinguishable from zero leaves the entire interval $[0,1]$ open.

Neither increase changes which population we sampled. A finite visit can give a different answer even when a compatible joint exists. A [[conditioning.formal#Clm C8 — changing the context law|bound on the change in persistence]] follows from the distance between the two laws, although the available mixing bound can be loose. It gives no comparable guarantee for a particular rare sentence. Whether persistent contrasts distinguish meaning from form remains [[modes.formal#Asm A1 — linguistic interpretation of persistence|an empirical question]].
