# Light rechecks after master a101fb0 (PR #18 merged)

Reference: master a101fb0, 71 targets (`ma10-sdk930`), SDK 9.3.0. Every branch below compiles 71/71 with warnings identical
target by target (see `warnings-vs-master-a101fb0.txt`). Each branch's own changes in source/, resources*, manifest.xml and
monkey.jungle are identical to its previously checked head, except #23 (one added line, announced).

- `setup-titles-fd0940b` (PR #26): French setup flow 8/8 identical to b2b623b; pause -> Settings -> Goalie timer -> duration
  6/6 identical to master; Instinct E 45 demo 16/16 identical, TT-DONE changed=0.
- `period-laps-a47759e` (PR #22): s1 5 laps (fit-laps.txt), s8b goalie frozen at 389, identity 10/10 vs master,
  s9 = goalie timer changed from Settings during half-time: no extra lap, goalie frozen at 05:00 until the second half.
- `stoppage-13b3f17` (PR #24): French stop with a goal (el frozen), stop + Settings goalie 5 min (frozen at 05:00 until restart),
  identity vs master 10/11 (one ticking second), owner build start-up.
- `full-time-screen-6e7e74c` (PR #27): s1, s3 (two UP), s13, s10 Instinct, s6 master/head 11/11, colours chosen from Settings
  -> colour bars on the summary (fe2-c2), owner build start-up.
- `pre-start-back-e9f22cc` (PR #23): C_branche, P1, P2, S2, S3 (injection), identity 9/10 vs master (one ticking digit).
