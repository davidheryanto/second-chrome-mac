# Icon design notes

Goal: you can tell it's Chrome at a glance, and that it isn't the default Chrome.

## The icons

The default is `icons/chrome-beta-K1b.png`: the full-colour Chrome logo on a
cobalt tile (`#295edc`). The tile shape, size and edge lighting match native
macOS icons.

| File | Tile | Contrast with Chrome's red / green |
|---|---|---|
| `K1.png` | cobalt `#1d4fd0` | 1.59 / 1.94 |
| `K1a.png` | `#2356d6` | 1.45 / 1.77 |
| `chrome-beta-K1b.png` | `#295edc` (default) | 1.31 / 1.60 |
| `K1c.png` | `#2f66e2` | 1.19 / 1.45 |
| `K2.png` | deep blue `#143cb4` | 2.09 / 2.55 |
| `K3.png` | indigo `#3a32b0` | 2.3 / 2.8 |
| `P1.png`, `P2.png` | Apple's white tile tinted pale azure or sky | 3.2 / 2.6, 2.8 / 2.3 |

The azure tile we started from (`#2f7cf6`) scored 1.09 / 1.12, where 1.0 means
identical brightness, which is why the logo's edges vanished at Dock size.

Dock screenshots from the design rounds:

<img src="previews/dock-cobalt-steps.png" width="420" alt="Cobalt tile steps in the Dock">
<img src="previews/dock-legible-tiles.png" width="420" alt="Legible tiles in the Dock">

## What we learned

- Dark or dull tiles (navy, slate, Google's own dark Chrome icon) felt off. On a
  dark Dock they read as greyed out and look smaller, even though they measured
  46 px, the same as every other icon.
- Icons with bright, saturated tiles and Apple's glass edge fit naturally.
- The logo needs brightness contrast with the tile. Mid-brightness blues match
  Chrome's red and green, so the logo blurs into the tile at Dock size. Only
  pale tiles, or deep saturated ones, keep it crisp.
- A white ring around the logo restores the contrast, but makes it look like a
  sticker.
- Hand-drawn tiles never looked right. The shape, edge and size must come from
  macOS's own render (`tools/isicon.m`).
- Judge in the real Dock. Mock-ups that looked fine were rejected once applied.

## Build an icon

    cd tools
    clang -fobjc-arc -framework AppKit isicon.m -o isicon
    ./isicon "/Applications/Google Chrome.app" chrome-native-light.png 0   # native light render
    ./isicon /Applications/Claude.app claude-native-light.png 0              # lighting reference
    python3 build_vivid.py claude-native-light.png chrome-native-light.png out.png 295edc

`build_vivid.py` takes Apple's tile and edge lighting from the Claude app's
icon, fills the tile with the given colour (or a gradient, `3d8bfd-8b5cf6`),
and places Chrome's light-mode logo on top. Rebuilding with the committed
inputs gives a byte-identical `chrome-beta-K1b.png`. `isicon.m` uses the
private IconServices framework and can also render Google's dark variant
(appearance `1`) or Apple's tinted style (variant `2` plus a tint colour).

`P1.png` and `P2.png` were made by multiplying the native white tile by a pale
tint, outside the logo circle.
