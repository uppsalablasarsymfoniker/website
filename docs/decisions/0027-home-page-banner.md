# 0027. A photo banner and full-width sections on the home page

Status: Accepted · 2026-12-20 · Supersedes [0011](0011-typographic-design.md)

## Context

The typographic home page (0011) read as plain. Its join and booking boxes
were dark, muted and set apart, and its sections ended at different widths:
the featured clip at reading width, the concert across the whole column.
The 2018 group photo by the river, in full size from the old press page,
is good enough to use until there is a newer one.

## Decision

The home page opens with a photo across the full width of the window,
editable in the CMS with a short line and a slogan ("Spelglädje och hög
ambition", from the newer draft site). The orchestra stands at the
photo's lower left and the cathedral in its middle, so from 1280px the
slogan sits at the lower right on a dark fade; on narrower screens it sits
on a dark band under the photo, which keeps the people visible.

The join and booking boxes become two buttons under the introduction: a
red one to join and an outlined one to book. Every section spans the full
column: the concert card as before, two clips side by side, the latest
news as three cards, and the quotes; only running text keeps its reading
width.

We rejected setting the slogan over the photo at every width: on phones
it covers the orchestra. We rejected narrowing every section to reading
width: it leaves the right third of a desktop screen empty.
