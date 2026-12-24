# 1. Print by rasterizing the in-app widgets

## Context

Puzzles must print the way the app draws them: textures, area edges, SVG objects and skins, in the active color scheme. Redrawing all of that with the `pdf` package would need a second rendering path.

## Decision

- Render `PuzzleSheet` off-screen with the app's own widgets and put the resulting image, at about 300 dpi, on one A4 PDF page. `printing` opens the print dialog.
- Rasterize with the internal `rasterizeWidget` instead of `printing`'s `WidgetWrapper.fromWidget`. `fromWidget` sizes the page to the app window and never unmounts its widget tree, so decoded pictures are never freed. `rasterizeWidget` uses tight constraints, draws extra frames while builds are scheduled and unmounts the tree afterwards.
- Pre-load every object SVG before each print. They load asynchronously and would otherwise come out blank.
- Take the theme from a function called on every print, so a color scheme change applies to the next print.

## Consequences

- One rendering path: print and screen cannot drift apart.
- Printed text is raster, not vector. It stays crisp at 300 dpi but cannot be selected or searched in the PDF.
- Reading a page of about 2500 × 3500 pixels back from the GPU is slow on web, so only one page is rendered at a time.
