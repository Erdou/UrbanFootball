---
name: Responsive Layout
description: Fixed pixel layout up to 280 px, scaled and font-aware layout on taller screens
type: standard
---

# Responsive Layout

Two regimes, decided by screen height through `UrbanFootballLayout.isScaled(height)`:

- **Fixed (height ≤ 280)**: the hand-tuned pixel layout validated on fenix 7 devices. It keeps a two-tier split at `height < 280`. Any change here must leave these screens pixel-identical unless the change is intended.
- **Scaled (height > 280)**: positions, gaps, icon sizes and stroke widths come from the 260 px reference values (the `height < 280` tier) scaled to the screen, then make room for the real font heights.

## Pattern

```monkeyc
function getTitleY(height) {
    if (UrbanFootballLayout.isScaled(height)) {
        return UrbanFootballLayout.scaleY(20, height);
    }
    if (height < 280) { return 20; }
    return 24;
}

// In onUpdate (scaled screens):
var dividerY = UrbanFootballLayout.scaleY(60, height);
var minDividerY = titleY + dc.getFontHeight(Graphics.FONT_MEDIUM) + UrbanFootballLayout.scaleY(3, height);
if (dividerY < minDividerY) { dividerY = minDividerY; }
```

## Rules

- `UrbanFootballLayout.scaleY(value, height)` for vertical positions and gaps, `scaleX(value, width, height)` for horizontal positions, icon sizes and pen widths. Both return `value` unchanged on fixed screens.
- On scaled screens, place each line below the previous one using `dc.getFontHeight` (or `Graphics.getFontHeight` when no `dc` is available, e.g. in tap handlers) so taller fonts (CJK, AMOLED devices) push lines down instead of overlapping.
- When a stack does not fit, tighten gaps first, then use a smaller font or fewer visible rows; never let lines overlap.
- Draw static single-line labels with `UrbanFootballLayout.drawFittedText` so long translations step down a font size instead of being cut by the round edge (scaled screens only).
- Draw setup screen titles with `UrbanFootballLayout.drawFittedTitle` (fixed and scaled screens alike). A title that fits in the preferred font keeps it, in its slot (pixel-identical). Otherwise each smaller font is checked at the rows where it is drawn, not against the preferred font's rows: centred in the preferred font's slot, then lower in the slot (never below it), where a round screen is wider. The first font that fits wins, at the highest of those rows. If even `FONT_XTINY` does not fit, shorten that translation.
- The visible width of a line (`getVisibleLineWidth`) is the chord of the round screen at the row a quarter of the line height below its top (where capitals start; measured on fenix 7 Pro fonts, at or above the real cap line) and near its bottom. Do not widen it to the chord at the x-height: titles start with a capital whose stem or bar reaches the cap line at the left edge ("Torwart-Timer", "Timer portiere" in `FONT_MEDIUM` touch the edge of a fenix 7 Pro).
- Titles on semi-octagonal screens (Instinct) also lose the screen's cut corners: `getTitleLineWidth` uses a circle of 9/16 of the width in radius (measured 99–101 px on 176 px simulators). A subscreen (`UrbanFootballLayout.getSubscreen()`, Instinct) over the title's rows ends the usable width at its left edge, minus 4 % of the width (as the goal timeline title): the title moves left just enough to clear it, in a smaller font if needed, and one that cannot clear it even in `FONT_XTINY` starts at the left edge of the screen, its end under the subscreen.
- Tap handlers must use the same layout functions as `onUpdate` (or the layout cached by the last `onUpdate`).
- Create named positioning methods (`getTitleY`, `getLayout`, etc.) instead of inline conditionals.

## Note

Screens shorter than 240 px (Instinct, 166–176 px, monochrome) also fall in the fixed regime, which was not designed for them; only the setup titles handle their corners and subscreen.
