# PR #25 (goal limit) — check after #22 and #24, head d0c4167

Master: 9bbfbfc (#22 period laps + #24 clock stoppage). Simulator SDK 9.3.0, fenix 7 Pro.

- Merge 8fe5eaa: code conflicts only in UrbanFootballMatchTimer.mc and UrbanFootballActivityView.mc, resolved by keeping both sides (`git show --remerge-diff`).
- Compile: 71/71, warnings identical target by target to master 9bbfbfc (`warnings-*.txt`).
- FIT with test patch watch2 (ab4717b1cdff393a, 2 × 1:00, 1-min break), timer time and lap score:
  - f1, end in the first half: 14.1 s 2/0 · 13.0 s 2/0.
  - f2, end during the break: 60.9 s 1/0 · 11.2 s 2/0 · 8.0 s 2/0.
  - f3, end then reopen by a score correction: 14.1 s 2/0 · 51.8 s 1/0 · 14.8 s 1/0; GL REOPEN adds no lap.
  - f4, pause inside the 3-s window: 12.1 s 2/0 · 7.0 s 2/0 (pending lap closed on resume).
  - f0, limit off: 4 laps identical to master 9bbfbfc (61.0 / 60.0 / 60.0 / 16.0 s, 1/0).
- s-stoppage (French): "Arrêt : 00:50", second goal during the stoppage, "Fin du match" with no banner, goalie frozen at 06:50; Save? 2 - 0, "Jeu : 00:10" (time frozen at the stoppage), one period line; limit back to No reopens the match.
- s-stoppage-lowered: limit lowered during a stoppage and a pause: end with a pending lap, lap closed on resume, "Full time" with no banner.
- Screen identity with the limit off vs master 9bbfbfc: short path 5/5 and basic clock stoppage 5/5, pixel-identical.
- No error or exception line in any log.
