# Inventory of the current site

What the WordPress site at uppsalablasarsymfoniker.se holds, and what happens
to each part in the move (issue #6). Crawled 2026-12-03 from the site's
sitemap: 131 posts, 23 pages, 1 gallery, and about 220 linked files. The
REST API and the uploads folder listing are closed, so media is what pages and
posts link to.

The detail is in four files, one row per page or post, each with its old URL,
a proposal, the new home, the redirect, and the images that belong to it:

| File | Covers |
|---|---|
| [pages.md](pages.md) | The 23 pages, menus, home page sections, footer, sponsors, press, English page |
| [concerts.md](concerts.md) | 62 concert posts and ticket notices, 2015–2027 |
| [competitions-news.md](competitions-news.md) | SM, VM and EM pages and results, news posts, press releases |
| [members-media.md](members-media.md) | The 2018 member profiles (as a group), all media, videos |

Proposals are ours, not yet the board's: the open questions below decide the
uncertain ones.

## Decisions by group

| Group | Size | Proposal | New home |
|---|---|---|---|
| Fixed pages (home, about, join, booking, contact, English) | 7 | rework, mostly done | `content/pages/` already holds the rewritten text |
| Concerts 2025–2027 | 8 | keep, done | `content/concerts/` |
| Concerts 2015–2024 | 27 concerts | keep all; thin ones as short entries; done (#7) | `content/concerts/<date>-<slug>.sv.md`, by year at `/konserter/<year>/` |
| Concert notices, duplicates, placeholders | 14 posts | drop, fold dates and ticket links into their concerts | redirect to the concert or `/konserter/` |
| Competition results (SM 2001 – EM 2024) | 11 competitions, ~20 posts and pages | rework: one news item per competition, dated on competition day, with a `[competition]` result, merging its result post, announcement and duplicates | `content/news/`, listed on `/tavlingar/` ([0017](../decisions/0017-competitions-as-news-with-results.md)); SM 2023 is done |
| `/tavlingar/` pages | 4 pages | drop; the results page replaces them at the same address | `/tavlingar/` |
| General news | 16 posts | keep 1 (Distansprojekt 2020), drop the rest (one-liners, ticket notices) | `content/news/` |
| "Sagt om oss" quotes | 13 | keep all, with portraits: a few on the home page, all in a scrolling list on the about page | home and `/om-oss/` |
| Press page | 5 PDFs, 8 photos | rework: the 2018 group photos and a logo kit in several formats; drop the conductor photos and the PDFs; info@ is the press contact | Press section on `/kontakt/`; full-size files in the "Pressmaterial" Drive folder; `/press/` redirects to `/kontakt/#press` |
| Sponsors | 4 | keep the same sponsors, with higher-resolution logos | footer strip or `/om-oss/` |
| Member list (2022) | 1 page | drop: stale, no consent | none: there is no member list ([0020](../decisions/0020-no-member-list.md)) |
| Board list | 1 page | rework: current board, names and roles | `/om-oss/` ([0018](../decisions/0018-names-in-archive-and-board.md)) |
| Member presentations (2018), current members | 4 posts with text | keep, with photos: Henrik Björke, Oskar Kåver, Mats Wessling, Niklas Wahlström | "Möt våra musiker" ([0020](../decisions/0020-no-member-list.md)), done in #38 |
| Other member profiles (2018) | 46 posts, ~75 images | drop: former members, or no text | redirect to `/om-oss/` |
| Photo gallery (2018) | 1 page, 20 photos | drop the page; maybe reuse a few photos with consent | — |
| Videos | 8 YouTube videos, 1 playlist, all on the orchestra's channel | kept: 19 clips from the newer site, in `content/videos/` ([0022](../decisions/0022-youtube-thumbnails-at-build.md)) | `/filmklipp/` and the competition news items |
| Leftovers (membership plugin, `test`, home drafts, repertoire) | 10 pages | drop | redirect to `/` or let them 404 |

The concert and competitions files were written before decision 0017 and
suggest a `competitions` collection, or a results list on the about page.
Decision 0017 replaces both: every competition, SM 2001 included, is a news
item with a result, and `/tavlingar/` lists them all. The draft results table
in competitions-news.md has the data for each item's `[competition]`.

## Redirects

Every file lists its own. In short: dropped pages go to their nearest parent
(`/om-oss/`, `/konserter/`, `/nyheter/`), merged posts go to the item they were
merged into, and `/english/` goes to `/en/`. The 50 member profile URLs contain
names, so they aren't listed here; regenerate them at migration time from
`/category/orkestermedlemmar/feed/?paged=1..5`. Issue #14 builds the redirects
from these tables.

## Media

About 124 MB in 220 linked files. To keep: concert posters and photos for the
kept concerts (~30 MB), competition photos and diplomas (~5 MB), and the press
kit. The three 2018 group photos are 54 MB at full size: commit web-sized
copies only and keep the originals outside git. Everything is converted to
WebP at web size on the way in (see #29). Drop: the member portraits, the 2018
gallery, theme graphics, and two files that are already 404.

Several images are third-party photos (venues, Wikimedia, other ensembles'
press photos); check their licences before reuse.

## Open questions for the board

1. **Concert archive:** keep everything from 2015 with a real description
   (about 30 concerts), or only 2018 onward?
> Keep all but make sure some sort of pagination is in place on the concert page
2. **Thin concerts:** can someone supply a time and a sentence for Carmina
   Burana 2015 (current text belongs to another concert), the 2018 Slottskyrkan
   service, Regementsparken Gävle 2019 and the 2022 Linköping gala, or drop
   them?
> Create empty or thin entries for now
3. **Members named in old texts** (soloists, presenters, a composer, the chair
   quoted in a press text): may their names stay in the public archive, under
   decision 0012?
> Yes they may stay
4. **Results:** what were the results of SM 2025 and EM 2026 (Stuttgart)? The
   old site has neither. How many SM wins is it now? The old home page says
   both 4 and 5.
> EM 2026 can be found on ECWOs website. We'll add 2025 result later
5. **"Guld vid EM 2023 och 2024":** the about page says gold, the old result
   pages say 7th (91.08 p) and 6th (91.00 p). Was a gold rating awarded?
> gold rating is usually over a set amount of points so yes
6. **"Sagt om oss" quotes:** keep them? Which ones, and where? May we use the
   portraits?
> Keep all. Have some on the front page and the rest on about us in some scrolling vertical list. Use portraits.
7. **Press:** a press section with downloadable photos? Is there a group photo
   newer than 2018, who holds the photo rights, and which address is the press
   contact (a role address, not a personal phone)?
> We don't have a better photo yet but need to add later. Use existing but remove leif ones. info address is press contact. dont know photo rights. '/Users/m4reko/Downloads/UBS Styrelse' should contain more logos of different variants. suggest a set of logos with different file formats to include. 
8. **Sponsors:** who are the current sponsors and funders, and can we get
   their current logos?
> its the same ones. Can you find more high resolution logos on the internet?
9. **Board list:** list the board on the site (roles only, or names with
   consent)?
> list the board with names on about
10. **Videos and photos:** is there anything newer than 2017–2018 to feature?
    (See #12.)
> Not sure. look for it online
11. **Two-venue concerts** (Orphei Drängar 2022, Stockholm and Uppsala): two
    concert files, or one with several venues?
> one with several dates and venues
12. **Old name:** show the early results under the name Uppsala
    Blåsarsinfonietta?
> Yes

## Next

- #7 migrates what is kept, using these tables.
- #14 builds the redirects from the *Redirects* sections.
- Videos are shown as decided in [0022](../decisions/0022-youtube-thumbnails-at-build.md).
