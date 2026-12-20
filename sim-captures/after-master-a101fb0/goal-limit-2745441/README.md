# PR #25 (goal limit), head 2745441 — short re-render

Branch head 2745441 (Settings menu layout taken from #19's getMenuLayout, generalised to N rows). Base master a101fb0; a local merge with e5a6253 was compiled and started on fenix7pro (not pushed).

- Compile: 71/71, warnings identical target by target to master a101fb0 (`logs/warnings.txt`).
- Settings menu layout (local trace): identical to #19 (fb43bf5) on every watch: fenix7pro first=48 step=57 rowH=51 SMALL; fenix7s 45/54/48 SMALL; fr965 82/100/90 SMALL; venusq2 74/91/83 TINY.
- Venu Sq 2: three rows inside the screen; lowest lit pixel row 340 of 360 (was 359, value cut, on 0307964).
- w1 (FR), w2 (FR), w5 (fr965), w6 (venusq2): as expected; traces in `logs/`.
- w8 (FR, match timer): limit reached in period 1 → Full time; back to No → the period goes on from 00:46.
- Identity with master a101fb0, limit off: id-countup fenix7pro 3/3 and the Colors screen + colour list 2/2 pixel-identical.
