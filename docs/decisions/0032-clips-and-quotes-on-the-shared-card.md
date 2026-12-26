# 0032. Clips and quotes on the shared card

Status: Accepted · 2026-12-26 · Supersedes [0031](0031-one-card-for-every-list.md)

## Context

[0031](0031-one-card-for-every-list.md) gave every list one card. It left
two exceptions. The quotes kept a card of their own. A clip's card was not a
link, because its thumbnail was the play button, so its border stayed grey
on hover while every other card turned red. Both made the cards look like
two families.

## Decision

Everything in 0031 stands, with these changes:

- **Clips.** The thumbnail's link stretches over the clip's whole card, so
  pressing anywhere on the card plays the clip, and the border and title turn
  UBS Red like any other card. The link to the clip's news item is raised
  above the stretched link, so it can still be pressed.
- **Quotes** use the shared card, with `p-4` like the rest. They are not
  links and keep the plain border. A shortened quote has a button that shows
  the rest.
- **Profile** (v1.11): the brand tile is listed as a use of the mark alone,
  with an empty `alt`. Card titles are bold. A competition card's result line
  is semibold, between the title and the details.

We rejected a red border on a clip's card only while the thumbnail is
hovered: the card would then react to part of itself and not the rest,
unlike every other card.
