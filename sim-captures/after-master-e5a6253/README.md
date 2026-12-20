# Light recheck after master e5a6253 (PRs #26 and #23 merged)

- `stoppage-2ce5eaf` (PR #24, merge of e5a6253 with real conflicts against #23 in the match delegate): handleBackCommand is
  #23's (isPreStart first), the START hold functions are unchanged; branch-own changes identical to 13b3f17. Compiled 34 of
  71 targets (warnings identical to master) before the head moved to f6fe230. Scenarios: pre-start BACK then stop/restart,
  French stop with a goal, goalie set to 5 min from Settings during a stoppage (frozen until restart), #23 behaviour
  (pre-start BACK, 1 s BACK hold does nothing, reset + undo in the match) identical to master 8/8, identity vs master
  e5a6253 5/5 (one ticking second) and 6/6, owner build start-up. Superseded by `after-master-cc16787/stoppage-f6fe230`.
