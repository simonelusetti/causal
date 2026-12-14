# How much of the starting sentence survives?

## Does editing beat resampling?

Start from the very same histories as the staged pilot. Keep its prediction from the visible words and change how we estimate the upper bound. The [[edits.formal#Clm C1 — fixed lower bound and paired improvement|paired comparison]] measures how much tighter the upper bound gets without crediting the method for easier sentences.

A drop of a tenth of the persistence scale would justify checking the result on fresh histories. Even a large drop can leave too much room between the bounds. If the upper bound keeps falling while the gap remains wide, the estimate from visible words may also need attention.

## What does a flat curve mean?

One [[edits.formal#Def D1 — matched edit chains|chain]] edits only hidden neighbours. The other occasionally proposes a whole history. If those proposals change the order and lower the upper bound enough to justify their cost, retaining the original history was expensive in precision. If almost all are rejected, we have learned why this particular escape route rarely helps.

Count [[edits.formal#Def D2 — paired measurements|actual changes]] as well as acceptances. A proposal can return the same word. Even frequent changes can leave information about the original history intact. A [[edits.formal#Clm C2 — interpretation of the pilot|flat curve]] alone cannot establish that the remaining variation comes from the visible words.
