# PR #19 big timer, head fb43bf5 (master a101fb0 merged, "Layout" row in Settings)

SDK 9.3.0, simulator. Builds: head as is; `reglages_fr` / `reglages_lit` (sub-session patches, French or Lithuanian overlay, match timer and colours forced); identity pairs id_branch / id_master (the id_branch3 / id_master3 patches: time of day, exclusions, colours 3/7, score 12-9; id_branch4 / id_master4 were not in the transcript) and id_mt_branch / id_mt_master; `cmp-*` = reglages_fr + a local trace of the chosen menu layout.

- 71/71 compiled, warnings identical target by target to master a101fb0 (ma10-sdk930, 71 targets).
- R4 fenix7pro / fr965 (taps) / fenix7s / lit fenix7s / instincte40mm: conform.
- I5 identity (score layout) fenix7pro, fr965, instincte40mm: only time values differ; I5_mt fenix7pro: clock digit only.
- P_persist: layout chosen on the watch survives an app restart.
- Venu Sq 2: swipes do not move the selection on the Layout question screen; a tap on the option selects and confirms it.
- Menu layout (trace): fenix7pro SMALL names, gap 6 ref, rows at 48/105/162 (h 51); fenix7s SMALL, 45/99/153 (h 48); fr965 SMALL, 82/182/282 (h 90); venusq2 TINY, 74/165/256 (h 83).
