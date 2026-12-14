# How precise is a fixed budget?

## Can we resolve a tenth of the persistence scale?

Fix a single [[precision.formal#Def D1 — pilot population|contrast and reach]]. How much of BERT’s preference for “is” over “are” survives when we hide the two neighbours? This pilot asks how precisely we can answer that question. A [[precision.formal#Clm C1 — precision for one finite visit|95% interval at most 0.10 wide]] would resolve a tenth of the scale at that visit. This is a working precision target. One success says little about other contrasts, the stationary population or the linguistic split.

## Which computation would help?

Two predictors see the same visible words. One also sees the original history hidden among alternatives. The [[precision.formal#Def D2 — independent readings|squared difference between their answers]] measures how much room remains between our population bounds. If it is large relative to score variance, try more histories per sentence. If it is small but the interval stays wide, inspect uncertainty across independent pairs and how conservative the score range is.

These are [[precision.formal#Clm C2 — source of uncertainty|different bottlenecks]]. A wide interval can leave a good estimator uncertified. More preliminary sweeps also change the population itself. A more precise answer at a later visit need not be closer to stationarity.
