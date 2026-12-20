# 0026. The favicon is the mark on a light tile

Status: Accepted · 2026-12-20

## Context

The browser-tab icon was the full-color mark on a transparent background.
In a dark browser theme it sat on near-black, where UBS Red is 2.69:1,
which the graphical profile forbids for the full-color logo. At 16px the
wide mark was also thin and hard to read.

## Decision

The favicon is the full-color mark on a Warm White tile with rounded
corners (`images/favicon.svg`, and `/favicon.ico` at 16, 32 and 48px), so
it keeps its contrast on any tab. The mark fills 84% of the tile's width,
more than the logo's usual clear space, so it stays legible at 16px; the
tile's edge is not another element the mark needs room from.

We rejected an icon that switches to the white logo in dark mode: browsers
apply `prefers-color-scheme` to favicons inconsistently, and `/favicon.ico`
can't switch at all.
