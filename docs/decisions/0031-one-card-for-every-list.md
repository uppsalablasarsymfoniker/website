# 0031. One card for every list

Status: Superseded by [0032](0032-clips-and-quotes-on-the-shared-card.md) · 2026-12-26

## Context

Concerts and quotes were shown as cards, but news, clips and competition
results were not. The news page was a plain list that left out the
items' pictures. Clips sat directly on the page, and competition results
hung off the timeline with no panel. The home page news cards and the
musician cards were each built their own way, one a link as a whole and
the other with only its title as the link.

## Decision

One card component (`view/card.gleam`) is used for concerts, news items,
clips, musicians and competition results. It is a white panel with a
Border hairline, `rounded-lg` corners and `p-4` text below an optional
picture that runs edge to edge. The text goes in a fixed order: a date
label in UBS Red, the title, then a muted details line and tags.

- **Links.** When a card leads somewhere, its title's link stretches over
  the whole card. The border and title turn UBS Red on hover and on keyboard
  focus. A clip's card is not a link: its thumbnail is the play button.
- **No picture.** A concert or news item without a picture shows the brand
  tile: the red UBS mark on Surface in the same 16:9 frame. Its text then
  lines up with the cards beside it. The tile replaces the music-note icon
  used before.
- **Pictures** in news cards are shown whole on UBS Black, like posters
  ([0010](0010-images-shown-whole.md)). Some are diplomas or graphics with
  text up to the edge, which cropping would cut.
- **News page.** All items go in one grid, newest first, without year
  headings. With one or two items a year, year headings left the page
  mostly empty.
- **Competitions** keep their timeline
  ([0017](0017-competitions-as-news-with-results.md)), with each result as a
  card beside its marker.

We rejected replacing the timeline with a card grid, since that would lose
the sense of a history. We rejected leaving out the picture area on cards
without one, since cards in a row would then have different heights.
