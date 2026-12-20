# 0025. No separate photo page

Status: Accepted · 2026-12-20

## Context

The current site has a photo page ("Bilder") holding one gallery from
2018. The plan listed a `galleries` collection for later.

## Decision

Photos belong to what they show. A news item has a gallery after its text,
and a concert has its own image, so pictures from a competition or a
concert are found with its story. There is no `galleries` collection and
no "Bilder" page; the old photo page redirects to the about page.

We rejected a separate photo page because it would mostly repeat the news
items' pictures without their context, and would need its own upkeep
from editors to stay current. If the orchestra later wants an album that
belongs to no news item, a news item with a gallery serves.
