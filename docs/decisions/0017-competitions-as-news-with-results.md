# 0017. Competitions are news items with results

Status: Accepted · 2026-12-03

## Context

The old site keeps competitions in three overlapping layers: pages under
`/tavlingar/`, result posts (`/sm-2019/` …) and announcement posts, often word
for word the same. The orchestra's results back to SM 2001 are part of how it
presents itself, and visitors look for them in one place.

## Decision

Each competition is one news item, dated on the competition day, so it appears
in the news feed. A news item with a `[competition]` table (event, city, and
optionally place, points and award) is also listed on a results page,
`/tavlingar/` (`/en/competitions/`), the oldest included: SM 2001, 2002 and
2004 become news items too, not only a list on the about page. The results
page is built from the news items, so a result is written once. A separate
competitions collection was rejected: it would duplicate the news text, and
the old site shows how duplicates drift apart.
