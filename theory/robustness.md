# Does persistence depend on the scan?

## The same model can give different answers

In the [[robustness.formal#Clm C4 — dependence and irrelevance in the same model|three-token example]], the far word is drawn fairly and its neighbour usually copies it. Redraw the neighbour first and it copies a word that is about to disappear. Redraw it last and it copies the word we actually observe. Persistence is zero in the first order, one quarter in the second and one sixteenth in random order. All three are exact stationary answers.

Now make the neighbour ignore the far word. The receiver still responds to the neighbour and the neighbour still ignores the receiver. Those predictions cannot come from a common joint, yet the two fixed orders agree on zero persistence. The question is which disagreements matter to the contrast.

## A test for dependence on the construction

Hold the contrast and visible words fixed. Compare [[robustness.formal#Def D1 — family of constructions|ways of ordering complete sweeps]] at stationarity. To see how well the spot predictions fit together, change two tokens in opposite orders and add their log odds along each route. Under a joint the sums agree. The [[robustness.formal#Clm C1 — a reference from spot odds|largest discrepancies]] bound the error in using one common reference for the scans.

We can also [[robustness.formal#Clm C2 — propagate only discrepancies visible to the score|follow a single redraw through the remaining updates]]. Starting from the same reference, compare the prediction loss with and without that redraw. A change that disappears before the receiver is read contributes nothing. This calculation must also bound how much the starting sentence still matters.

If those effects are small relative to the contrast's variance, the [[robustness.formal#Clm C3 — scan sensitivity of persistence|spread in persistence is small]]. This would justify treating the answer as stable across the tested family. A loose bound leaves the question open. A few sampled discrepancies cannot establish a worst case, and stability across scans alone cannot establish that the receiver's response measures influence sent by the focal word.
