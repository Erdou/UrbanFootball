# PR #19 (big timer layout) — render after #24 and #25, head 3ab9278

Master: e48ec4f (#24 clock stoppage + #25 goal limit). Simulator SDK 9.3.0. Patches and scenarios from the sub-session's request of 21/12 09:29 UTC.

- Compile: 71/71, warnings identical target by target to master e48ec4f (`warnings-*.txt`).
- Settings menu, four rows (R5_*): three rows visible plus the pause-menu arrow on fenix 7 Pro (French), fenix 7S, Forerunner 965 and Venu Sq 2; scrolling to Goal limit (arrow gone), wrap-around both ways, every row opened and returned to; touches on fr965 and Venu Sq 2 all landed (arrow = select only, middle row = open). Instinct E 40 unchanged (Settings opens the goalie timer).
- Clock stoppage in the big timer (A_*): orange "Arrêt" band behind the small label, big time in its colour and frozen; Score Adjust removes the band, BACK brings it back without a goalie reset; restart. fenix 7 Pro, fenix 7S, Instinct E 40 (black band), always-on fr965 ("Arrêt" red, time grey).
- Goal-limit end in the big timer (L_*): "Fin du match" in place of the time, then back after a correction, without (fenix 7 Pro) and with the match timer (fr965).
- Identity in the score layout vs master e48ec4f (I6_*): 5/5, 5/5, 5/5, 4/4; only ticking clock or goalie digits differ.
- `b9-planche`: French captures for the owner sheet; `b9-own-start`: owner build (head as is) start-up.
- No error or exception line in any log. Real Always-On luminance not measured.
