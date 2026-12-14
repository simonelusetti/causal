# Which parts of a prediction reach far?

A nearby *river* and a distant *fished* can both favour the same reading of *bank*. If we call everything added by nearby words “form”, we count the contribution of *river* as form even when it reinforces precisely the distinction that survived at a distance. The [[meaning|chord]] still tells us what the distant words predict. To find that distinction in the full prediction, we need to follow it across sentences.

## What survives when we hide the neighbours?

Start with a genuine joint distribution over sentences. Fix the slot and the same candidate words throughout. In each sentence the [[modes.formal#Def D1 — full score and reference population|full score]] records how much the surrounding words change the log probability of every candidate. Subtract the mean over candidates in each sentence to get $Z$. Subtract the population mean of $Z$ to get $Y$. A contrast $g$ reads a difference in those scores. For example, it might compare support for *shore* and *vault*.

Now keep only words at distance $c$ or greater. Of all the full scores we might have seen with those words fixed, take their [[modes.formal#Def D2 — conditional prediction of the full score|conditional mean]]. How much of the original variation in the contrast can we still predict?

$$R_c(g)=\frac{\operatorname{Var}(\mathbb E[g^\top Z\mid X_{F_c}])}{\operatorname{Var}(g^\top Z)}.$$

This [[modes.formal#Def D3 — persistence profile|persistence]] starts at one, [[modes.formal#Clm C1 — loss from forgetting context|can only fall as we hide more words]] and reaches zero when nothing is kept. Each drop measures what the newly hidden words added beyond the words still visible. The guarantee concerns variation across the same population. In a particular sentence a score may rise or change sign. A [[modes.formal#Clm C2 — cancellation of the prior|common change of prior]] cancels in the comparison.

## Finding modes

Choose the [[modes.formal#Def D4 — reach weighting and support|reaches and their weights]]. The first mode is the contrast with the greatest average persistence. The next is the most persistent contrast whose activation is uncorrelated with the first, and so on. The [[modes.formal#Clm C3 — modes ordered by persistence|generalised eigenvalue problem]] finds these contrasts without a list of meanings or a presumed number of dimensions.

Write $B$ for the covariance of the full scores and $A_c$ for the covariance of their conditional means. With weights $w_c$ summing to one, solve on the directions with positive variance

$$\left(\sum_c w_c A_c\right)g_i=\lambda_i B g_i,\qquad g_i^\top B g_j=\delta_{ij}.$$

A mode has a whole decay curve. The eigenvalue summarises it for the chosen weights. Curves may cross. If two modes have the same eigenvalue, the data identify their joint space under this criterion. Rotating its axes gives equally good answers.

## Finding the same contrast nearby

Return to the original sentence with every word visible. Each mode has a score $g_i^\top Y$ and a direction $Bg_i$ that puts its contribution back in candidate space. These play different roles. Together they [[modes.formal#Clm C4 — reconstruction and identifiable subspaces|reconstruct the entire varying part]] of the full log update. We keep the population mean and the scalar common to all candidates separately.

$$Y=\sum_i (g_i^\top Y)\,Bg_i.$$

To isolate *river*, keep a specified background, predict the full score, then reveal *river* and predict again. Break that [[modes.formal#Clm C5 — decomposing a nearby contribution|change]] into the same modes. It can reinforce a persistent reading of *bank* and a short-lived lexical pattern at once. The result depends on the background. Two mechanisms that move the same scores in exactly the same way remain indistinguishable.

We can report the spectrum as it stands. A [[modes.formal#Def D5 — selecting a persistent component|choice of weights or cutoff]] turns it into two components. Whether [[modes.formal#Asm A1 — linguistic interpretation of persistence|sense contrasts tend to persist longer than surface contrasts]] is an empirical question. Long-range agreement and local clues to sense are useful tests of that interpretation.

## What the chain has to estimate

In a compatible joint at stationarity, averaging predictions and then taking logs gives the log probability of a candidate given the visible words. Averaging the full log scores tells us how much of the original contrast we can predict. Even in a true joint [[modes.formal#Clm C7 — the two readings of a joint|the two readings can disagree]]. We retain both. The second requires a [[modes.formal#Def D6 — readout before averaging|log readout at each receiver visit]] before any averaging.

BERT gives us full scores directly. For the model-only answer we use [[conditioning.formal#Def D1 — common receiver visit|one population of freely redrawn sentences]] and condition on the words we keep. Separate redraw chains can each look stable and still disagree with that population. On held-out sentences we can [[modes.formal#Clm C6 — error of a chain predictor|measure prediction error]] even before we know how close the chain comes to the best possible predictor.

A [[modes.formal#Clm C11 — pinning can change the stationary answer|three-token counterexample]] shows exactly how this can fail. The far word is redrawn fairly. Each of the other two words copies its more distant neighbour three times out of four. If we fix the far word, its neighbour matches it 75% of the time. If we let all three move and then look at sentences with that same far word, the match rate falls to 62.5%. Both rates are stable. Using the pinned prediction's variance as persistence would give 25% in place of 6.25%.

The two procedures only need to agree on the average scores we use. A held-out prediction score gives a lower bound for each contrast. [[modes.formal#Clm C12 — comparison of two prediction scores|Comparing two such bounds]] can reverse the ranking if one contrast is harder for the chain to estimate. We need to control that difference before interpreting a gap as linguistic evidence.

There is also a [[modes.formal#Clm C13 — consistency between successive reaches|check between successive reaches]]. Start from the full score. Each time we hide another group of words, averaging the previous prediction over those words should reproduce the new prediction. If this holds at every step under one population, all the predictions are correct for that contrast. The [[conditioning.formal#Clm C4 — conditional readout|weighted final draws]] give those averages under the free population. We can [[conditioning.formal#Clm C6 — persistence bracket|bound the persistence]] without knowing each average exactly.

A literal lookup in a small corpus has a [[modes.formal#Clm C10 — memorisation under a finite reference law|failure case]]. When each distant context occurs only once, identifying it identifies its full sentence. Every contrast with positive variance then appears perfectly persistent. Fitting on one set of sentences and scoring on others tests whether the prediction generalises.

## Two checks where the answers are known

In the [[modes.formal#Clm C8 — a Markov bridge for the full score|Markov reference model]] the two nearest kept words determine the distribution of the hidden neighbours. Summing over those neighbours on the [[modes.formal#Obs O1 — finite ring calculation|30-state ring]] recovers a leading pair of modes. It also exposes a trap. For one contrast the log of the averaged prediction has about three times the full variance at reach two, yet only 2.9% of the full score's variance is predictable there.

In the [[modes.formal#Clm C9 — checking a hidden tree|hidden tree]], we sum over near leaves as well as hidden states. In a [[modes.formal#Obs O2 — finite tree calculation|small enumerated tree]], the same two modes that describe distant prediction recover the contribution of a single adjacent leaf. These calculations check the construction. They leave the linguistic interpretation open.
