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
- Draw setup screen titles with `UrbanFootballLayout.drawFittedTitle` (fixed and scaled screens alike). A title that fits in the preferred font keeps it, in its slot (pixel-identical). Otherwise each smaller font is checked at the rows where it is drawn, not against the preferred font's rows: centred in the preferred font's slot, then lower in the slot (never below it), where a round screen is wider. The first font that fits wins, at the highest of those rows; an XTINY title too wide at the centre also goes down to where it fits, and one that fits nowhere is drawn in XTINY, centred. If even `FONT_XTINY` does not fit, shorten that translation. On Instinct watches the ring around the subscreen hides a band of a title (about 12 px on 176 px screens, more than `getSubscreen()` reports); titles there stay as they are, see the setup-title-fit spec.
- The visible width of a line (`getVisibleLineWidth`) is the chord of the round screen at the row a quarter of the line height below its top (where capitals start; measured on fenix 7 Pro fonts, at or above the real cap line) and near its bottom. Do not widen it to the chord at the x-height: titles start with a capital whose stem or bar reaches the cap line at the left edge ("Torwart-Timer", "Timer portiere" in `FONT_MEDIUM` touch the edge of a fenix 7 Pro).
- Tap handlers must use the same layout functions as `onUpdate` (or the layout cached by the last `onUpdate`).
- Create named positioning methods (`getTitleY`, `getLayout`, etc.) instead of inline conditionals.
- A layout that is new on every screen size may compute fixed screens from the font metrics too (the
  timer layout of the match screen, see match-screen-layouts): only existing fixed layouts must stay
  pixel-identical.

## Note

Screens shorter than 240 px (Instinct, 166–176 px, monochrome) also fall in the fixed regime, which was not designed for them.
On monochrome builds the match screen's score layout therefore moves the game line up to sit just above the goalie line (`UrbanFootballMainScreenRenderer.getGameLineY`, `(:monochromeDisplay)`), and the goalie line uses the text color, because yellow comes out white there (`UrbanFootballMatchPalette.initGoalieColors`). Color builds keep their positions and colors.
