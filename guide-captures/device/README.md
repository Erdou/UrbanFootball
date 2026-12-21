# Device bodies for compositing

Copied unchanged from the Connect IQ SDK device files (`Devices/<device>/<device>.png`, SDK 9.3.0).
The display position comes from `Devices/<device>/simulator.json` (`display.location`), in pixels of the body image, origin top-left.

| File | Body image size | Display x | Display y | Display width | Display height | Shape |
|---|---|---|---|---|---|---|
| `fenix7pro.png` | 433 x 573 | 91 | 166 | 260 | 260 | round |
| `fr965.png` | 682 x 913 | 113 | 233 | 454 | 454 | round |

To composite: paste a capture of the same device (260 x 260 for fenix7pro, 454 x 454 for fr965) at (x, y),
masked to a circle of the display size, since the screen is round.
