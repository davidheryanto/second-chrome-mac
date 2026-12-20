# Icon design notes

Goal: you can tell it's Chrome at a glance, and that it isn't the default Chrome.

## The icons

The default is `icons/blue.png`: the full-colour Chrome logo on a cobalt blue
tile (`#295edc`). The tile shape, size and edge lighting match native macOS
icons.

| File | Tile | Contrast with Chrome's red / green | Code |
|---|---|---|---|
| `blue-darkest.png` | cobalt `#1d4fd0` | 1.59 / 1.94 | K1 |
| `blue-dark.png` | `#2356d6` | 1.45 / 1.77 | K1a |
| `blue.png` (default) | `#295edc` | 1.31 / 1.60 | K1b |
| `blue-light.png` | `#2f66e2` | 1.19 / 1.45 | K1c |
| `deep-blue.png` | deep blue `#143cb4` | 2.09 / 2.55 | K2 |
| `indigo.png` | indigo `#3a32b0` | 2.3 / 2.8 | K3 |
| `pale-blue.png` | Apple's white tile tinted pale azure | 3.2 / 2.6 | P1 |
| `pale-sky.png` | Apple's white tile tinted sky blue | 2.8 / 2.3 | P2 |

The codes are the working names from the design rounds. They still appear in
the screenshots below and in `icon-options.html`.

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
and places Chrome's light-mode logo on top. The two input renders are not in
the repo, since they are Google's and Anthropic's app icons: `isicon` makes
them from the apps on your Mac. With Chrome and Claude at the versions used
here, the build gave a byte-identical `icons/blue.png`. `isicon.m` uses the
private IconServices framework and can also render Google's dark variant
(appearance `1`) or Apple's tinted style (variant `2` plus a tint colour).

`pale-blue.png` and `pale-sky.png` were made by multiplying the native white tile by a pale
tint, outside the logo circle.
