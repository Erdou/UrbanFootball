# PR #25 goal limit, head 0307964 (master a101fb0 merged, "Goal limit" row in Settings)

SDK 9.3.0, simulator. Builds: base = head as is; watch / watchlp = sub-session patches; watchfr = watch + French overlay (resources-fre); `cmp-*` = watchfr + a local trace of the menu layout.

- 71/71 compiled, warnings identical target by target to master a101fb0 (ma10-sdk930).
- w1 FR/EN, w2 FR, w3 fenix7pro: conform (traces GL SET/CONFIG/RETURN/END/REOPEN as expected).
- w4 fr965 low power: 8.2 % lit pixels, mean luminance 3.3-3.4 % (pixel count from the capture).
- w5 fr965, w7 instincte45mm (Settings opens the goalie question directly): conform.
- w6 Venu Sq 2: the third row overflows the bottom edge; its value line is cut (text from y 354 to the edge at 359). Trace: first row 74, step 106, row height 98, last row ends at 384 on a 360 px screen.
- Identity with goal limit off vs master a101fb0: id-countup fenix7pro, fr965, instincte45mm, venusq2 3/3 identical; inst-halves on three Instinct identical; Colours screen and colour list identical.
- Menu layout (trace): MEDIUM names, gap 6 ref, first row clamped under the title: fenix7pro 45/107/169 (h 56), fenix7s 45/104/163 (h 53), fr965 81/189/297 (h 98), venusq2 74/180/286 (h 98).
