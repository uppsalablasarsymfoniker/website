# Inventory: competitions, news and press

Crawled 2026-12-03 from `/wp-sitemap.xml`, the category listings (`/category/nyhetsarkiv/` pages 1–3,
`/category/svenska-masterskapen/`, `/europamasterskapen/`, `/varldsmasterskapen/`, `/uncategorized-sv/`)
and their RSS feeds (for publish dates, since the pages carry none).

## Summary

The current site holds competition material in three overlapping layers: four static pages under
`/tavlingar/` (written 2018–2019, stale: they still say EM 2020 is upcoming and list only SM ×6, VM ×1,
EM ×1); eleven result posts (`/sm-2001/` … `/em-2024/`, the URLs the plan wants to keep) with programme,
score table, photos, press links and some YouTube embeds; and six competition "concert" posts announcing
each SM/EM performance in advance. Several of these duplicate each other word for word (VM 2017 appears
three times, SM 2017 three times). The `Nyhetsarkiv` category has 16 short news posts (Dec 2017 – Sep 2024):
three are SM wins that duplicate the result posts, four are ticket notices, the rest are one-liners
(conductor's new job, cancelled festival, changed concert time). The press page lists 5 PDF press releases
(Jan 2018 – Sep 2019) and 8 press photos. Competition coverage stops at EM 2024: there is **no page for
SM 2025** (which the new about page says UBS won) **nor for EM 2026 in Stuttgart**.

Already migrated: `content/news/2023-09-16-svenska-mastare-2023.sv.md` (from `/svenska-mastare-2023/`).
The about page (`content/pages/about.sv.md`) has a short "Tävlingar" paragraph.

**Proposal in one line:** each competition with a result post becomes one news item dated on the
competition day (merging the duplicate result post, news post and announcement post); the three early
SM results (2001, 2002, 2004) and the `/tavlingar/` pages become a short competitions history list on the
about page; the one-line news posts, ticket notices and press-release PDFs are dropped.

## Items

Dates are publish dates from the RSS feeds; competition dates are given in the note where they differ.

### Competition pages and result posts

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/tavlingar/` | Tävlingar | page, mod. 2019-09-19 | page (nav item) | rework | `/om-oss/` (Tävlingar section) | "Vi tävlar för att utvecklas": counts and "EM 2020 upcoming" are stale. The conductor's quotes on why to compete could enrich the about page. Image `flojtnot-EM.jpg`. |
| `/tavlingar/svenska-masterskapen/` | Svenska mästerskapen | page, mod. 2018-01-18 | page | drop | → news SM 2017 | Copy of `/sm-2017/` (plus SM 2017 YouTube playlist). |
| `/tavlingar/varldsmasterskapen/` | Världsmästerskapen | page, mod. 2018-01-18 | page | drop | → news VM 2017 | Copy of `/vm-2017/`. |
| `/tavlingar/europamasterskapen/` | Europamästerskapen | page, mod. 2018-05-23 | page | drop | → news EM 2018 | Pre-EM 2018 text ("tävlingen går i Bryssel den 26/5"), competitor list, Spotify playlist; superseded by `/em-2018/`. |
| `/sm-2001/` | SM 2001 | 2019-10-19 (comp. 2001-05-26) | result post | merge into about | `/om-oss/` history list | 4th place (as Uppsala Blåsarsinfonietta, Jönköping). Programme + result table. 3 photos + diploma. Names a former chair and host: don't carry over. |
| `/sm-2002/` | SM 2002 | 2019-10-19 (comp. 2002-06-01) | result post | merge into about | `/om-oss/` history list | First SM gold, 90 p. 4 photos. Could alternatively be a dated news item `2002-06-01-svenska-mastare-2002` if the board wants every SM title as an item. |
| `/sm-2004/` | SM 2004 | 2019-10-19 (comp. 2004-05-30) | result post | merge into about | `/om-oss/` history list | 2nd place, 90 p. Diploma image. |
| `/vm-2017/` | VM 2017 | 2018-08-24 (comp. 2017-07-23) | result post | keep | `content/news/2017-07-23-guld-i-vm-2017.sv.md` | WMC Kerkrade, gold in division 1, 88.5 p, 14th of 23. Programme, top-3 table, 5 press links (SR, SVT ×2, UNT, WMC). Merge `/ubs-gravde-guld-i-wmc-2017/` into it. |
| `/ubs-gravde-guld-i-wmc-2017/` | UBS grävde guld i WMC 2017! | 2017-12-20 | news post | drop (merge) | → VM 2017 news | Same text as `/vm-2017/` minus programme/results. |
| `/sm-2017/` | SM 2017 | 2018-08-24 (comp. 2017-09-17) | result post | keep | `content/news/2017-09-17-svenska-mastare-2017.sv.md` | 95 p, full result table, jury quote, conductor quotes, SVT/UNT links, 3 YouTube videos. Merge `/svenska-mastare-2017/`. |
| `/svenska-mastare-2017/` | Svenska mästare 2017! | 2017-12-26 | news post | drop (merge) | → SM 2017 news | Same text; adds a now-irrelevant "next concert 26 November" line. |
| `/em-2018/` | EM 2018 | 2018-08-24 (comp. 2018-05-26) | result post | keep | `content/news/2018-05-26-em-2018-bryssel.sv.md` | Brussels (Bozar), 88.33 p, 7th of 9. Full result table, programme, radio links (SR P4 Uppland, P2), the "lost bus" anecdote (links PDF press release + SVT), 4 YouTube videos, 3 images. |
| `/sm-2018/` | SM 2018 | 2018-09-28 (comp. 2018-09-15) | result post | keep | `content/news/2018-09-15-svenska-mastare-2018.sv.md` | 97 p (record), gold; division table, SR + UNT links, 2 photos. |
| `/sm-2019/` | SM 2019 | 2019-09-17 (comp. 2019-09-14) | result post | keep | `content/news/2019-09-14-svenska-mastare-2019.sv.md` | 96 p, third year running; ticket to EM 2020 Amiens (later cancelled). Division table, SR link, 3 photos. Merge `/svenska-mastare-2019/`. |
| `/svenska-mastare-2019/` | Svenska mästare 2019 | 2019-09-15 | news post | drop (merge) | → SM 2019 news | Short version linking to `/sm-2019/`. |
| `/em-2023/` | EM 2023 | 2023-05-23 (comp. 2023-05-06) | result post | keep | `content/news/2023-05-06-em-2023-amiens.sv.md` | 91.08 p, 7th. Result list, programme. **Text error:** says "tävlade vi i EM i Bryssel" — it was Amiens. No images. |
| `/sm-2023/` | SM 2023 | 2023-09-18 (comp. 2023-09-16) | result post | keep (merge) | `content/news/2023-09-16-svenska-mastare-2023.sv.md` (exists) | Already migrated as a summary. Enrich the existing item with programme (White Dragon Overture, Lindberg Concerto), the guest conductor note and the UNT link; 2 photos (diploma, orchestra). Says "fjärde gången i rad" while the news says "femte gången" — both true (5th title, 4th SM in a row). |
| `/svenska-mastare-2023/` | Svenska mästare 2023 | 2023-09-18 | news post | keep (done) | `content/news/2023-09-16-svenska-mastare-2023.sv.md` | Already migrated. |
| `/em-2024/` | EM 2024 | 2024-11-09 (comp. 2024-05-25) | result post | keep | `content/news/2024-05-25-em-2024-oslo.sv.md` | Oslo Konserthus, 91.00 p, 6th of 7. Result list, programme. No images. |

### Competition announcement posts (concert-style)

These use the concert template (date, venue, ticket button, programme). The concerts slice may also list
them; proposal here is to fold their programme into the news item, not to make them concerts.

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/european-championships-for-wind-orchestras/` | European Championships for Wind Orchestras, 26:e maj 2018 kl 13:45, Bozar, Bryssel | 2018-04-22 | concert post (draft-like) | drop | → EM 2018 news | Half-filled duplicate: one piece in the programme, no text. |
| `/european-championships-for-wind-orchestras-26e-maj-2018-kl-1345-i-bozar-bryssel/` | European Championships for Wind Orchestras, 26:e maj 2018, kl. 14:45 i Bozar, Bryssel | 2018 | concert post | drop (merge) | → EM 2018 news | Programme matches `/em-2018/`. Hero image credited to a Bozar photographer. |
| `/sm-i-blasmusik-15e-september-2018-crusellhallen-linkoping/` | SM i blåsmusik, 15:e september 2018, kl. 10:15, Crusellhallen, Linköping | 2018 | concert post | drop (merge) | → SM 2018 news | Free entry; programme matches `/sm-2018/`. |
| `/sm-i-blasmusik-september-2019-crusellhallen-linkoping/` | SM i blåsmusik, 14:e september 2019, Crusellhallen, Linköping | 2019 | concert post | drop (merge) | → SM 2019 news | Time "TBA", ticket link to Ticketmaster. |
| `/ecwo-em-i-blasmusik-6-7e-maj-2023-megacite-amiens-frankrike/` | EM i blåsmusik (ECWO), 6-7:e maj 2023, Mégacité Amiens, Frankrike | 2023 | concert post | drop (merge) | → EM 2023 news | "Programme announced after the competition" — never updated. Hero image is a Wikimedia photo of Amiens cathedral. |
| `/sm-i-blasmusik-16e-september-2023-kl-1400-crusellhallen-linkoping/` | SM i blåsmusik, 16:e september 2023 kl. 14:00, Crusellhallen, Linköping | 2023 | concert post | drop (merge) | → SM 2023 news | Programme and guest conductor match `/sm-2023/`. |
| `/em-i-blasmusik-ecwo-25e-maj-2024-oslo-konserthus-oslo-norge/` | EM i blåsmusik (ECWO), 25:e maj 2024, Oslo Konserthus, Norge | 2024 | concert post | drop (merge) | → EM 2024 news | "Programme announced after the competition" — never updated. Hero image from the venue's website. |

The pre-competition concerts ("The road to the Europeans" 2018-04-22, the 2018-05-21 public dress
rehearsal, "På väg till Europamästerskapet i Oslo" 2024, the 2026-11-12 open rehearsal) are real public
concerts and belong to the concerts slice.

### General news (`Nyhetsarkiv`, `Uncategorized`)

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/musikinspektor-leif-karlsson/` | Leif Karlsson blir musikinspektör | 2019-06-26 | news one-liner | drop | — | Congratulates the conductor on a new job; the about page already says he works at Försvarsmusiken. |
| `/massingskvintett-medverkar-vid-kulturveckan-i-rasbo/` | Mässingskvintett medverkar vid Rasbo kulturvecka | 2019-06-26 | news one-liner | drop | — | Event announcement, 2019-08-10; the matching concert post is in the concerts slice. |
| `/fina-ord-fran-jan-van-der-roost/` | Fina ord från Jan van Der Roost | 2019-06-26 | testimonial | rework | "Sagt om oss" quotes (home / about / English page) | Composer's statement after guest-conducting the 2019-05-19 concert. Worth keeping as a quote (English original), not as a news item. Overlaps the testimonials on `/english/`. |
| `/datum-och-tid-for-hostkonserten/` | Datum och tid för höstkonserten | 2019-10-19 | notice | drop | — | Time change for the Nov 2019 concert. |
| `/uppsala-blasmusikfestival-stalls-in/` | Uppsala Blåsmusikfestival ställs in | 2020-03-12 | notice | drop | — | Festival (4 Apr 2020, UKK) cancelled for Covid. The concerts slice can note it on the festival page if that is kept. |
| `/distansprojekt/` | Distansprojekt | 2020-05-07 | news + video | keep | `content/news/2020-05-07-distansprojekt.sv.md` | Covid-era remote recording of "Bruremarsj" (Jan Magne Førde), YouTube `Hr439A50-gQ`. Only item that documents 2020–21. Needs #12 (video) for the embed; a link works meanwhile. |
| `/biljetter-till-varkonserterna-med-orphei-drangar/` | Biljetter till vårkonserter med Orphei Drängar | 2022-03-10 | ticket notice | drop | → the concert pages of 9 and 10 Apr 2022 | Links to Berwaldhallen/UKK ticket pages (dead). |
| `/biljetter-till-years-of-sound/` | Biljetter till Years Of Sound | 2022-11-26 | ticket notice | drop | → concert page 2023-05-21 | Tickster link. |
| `/biljetter-till-konserten-pa-vag-till-europamasterskapet-i-oslo/` | Biljetter till konserten "På väg till Europamästerskapet i Oslo" | 2024-03-04 | ticket notice | drop | → concert page 2024-03-23 | Tickster link. |
| `/jam-and-juice-dance-festival-2024/` | Jam and Juice Dance festival 2024 | 2024-09-24 | notice | drop | → concert page Hiphop Symphony 2024-10-19 | Points to the concert post. |
| `/information-om-nasta-konsert-kommer-inom-kort/` | Information om nästa konsert kommer inom kort | 2018-04-28 | placeholder | drop | — | "A new event is coming, check back soon." |
| `/nyheter/` | Nyheter | page, 2018 | empty page | drop | `/nyheter/` (new listing replaces it) | Shows "No Results Found". Same path as the new news listing, so no redirect needed. |
| `/803-2/` | Monica Zetterlund 80 år, 26 november 2017 | 2018 | concert post | (concerts slice) | — | Odd slug; it is a concert, listed here only because the slug hides it. |
| `/symphony-no-8-the-mountains-of-mallorca-sats-6-mont-ferrutx-derek-bourgeois/`, `/mutations-bart-picqueur/` | Repertoire entries (EM 2018 pieces) | 2018 | repertoire posts | drop | — | Tagged `tävlingsstycke`; title/composer only. Likely covered by the repertoire slice. |

### Press

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/press/` | Press | page, mod. 2019-09-16 | page (nav item) | rework | `/kontakt/` (press section) or `/om-oss/` | Two parts: 5 press releases (PDF) and 8 press photos. Releases are dropped; press photos and logo worth keeping as a small "Press" block with downloadable images, once the board picks current photos. |
| `/wp-content/uploads/2018/01/Moderna-klassiker-4.2.2018.pdf` | Pressmeddelande: Moderna klassiker | 2018-01-31 | press release PDF | drop | → concert page 2018-02-04 | **Contains a personal mobile number.** Do not copy into the repo. |
| `/wp-content/uploads/2018/04/Vägen-till-Europa-22.4.2018.pdf` | Pressmeddelande: På väg till Europa | 2018-04-19 | press release PDF | drop | → concert page 2018-04-22 | Two personal mobile numbers. |
| `/wp-content/uploads/2018/05/På-väg-21.5.2018.pdf` (NFD-encoded filename) | Pressmeddelande: Offentligt genrep – Bryssel nästa! | 2018-05-18 | press release PDF | drop | → concert page 2018-05-21 | Two personal mobile numbers. |
| `/wp-content/uploads/2018/05/Kalabaliken-i-Bryssel-28.5.2018.pdf` | Pressmeddelande: Kalabaliken i Bryssel – Buss på villovägar | 2018-05-28 | press release PDF | rework | text into EM 2018 news | The lost-van anecdote is a good story for the EM 2018 item. **Contains a personal phone number and personal email.** Paraphrase; don't link the PDF. |
| `/wp-content/uploads/2019/09/Svenska-mästare-sep-2019.pdf` | Pressmeddelande: Ännu en gång: UBS svenska mästare! | 2019-09-15 | press release PDF | rework | quotes into SM 2019 news | Has a chair's quote not on `/sm-2019/`. Two personal mobile numbers. |

## Proposed competitions history list (about page)

The about page's "Tävlingar" paragraph could gain a compact list, built from the pages above, linking each
entry that has a news item:

| Year | Competition | Place | Result |
|---|---|---|---|
| 2001 | SM, Jönköping | 4th | 83 p |
| 2002 | SM, Jönköping | 1st — Swedish champions | 90 p |
| 2004 | SM, Jönköping | 2nd | 90 p |
| 2017 | WMC (VM), Kerkrade | gold, division 1 (14th of 23) | 88.5 p |
| 2017 | SM, Linköping | 1st | 95 p |
| 2018 | ECWO (EM), Brussels | 7th of 9 | 88.33 p |
| 2018 | SM, Linköping | 1st | 97 p |
| 2019 | SM, Linköping | 1st | 96 p |
| 2020 | ECWO, Amiens | cancelled (Covid) | — |
| 2023 | ECWO (EM), Amiens | 7th | 91.08 p |
| 2023 | SM, Linköping | 1st | 97 p |
| 2024 | ECWO (EM), Oslo | 6th of 7 | 91.00 p |
| 2025 | SM | 1st (per about page) | ? — no source on old site |
| 2026 | ECWO (EM), Stuttgart | ? | ? — no source on old site |

## Redirects

All 301. Targets assume the news slugs proposed above.

| Old path | New path |
|---|---|
| `/tavlingar/` | `/om-oss/` (`#tavlingar` if headings get ids) |
| `/tavlingar/svenska-masterskapen/` | `/nyheter/2017-09-17-svenska-mastare-2017/` (or `/om-oss/`) |
| `/tavlingar/varldsmasterskapen/` | `/nyheter/2017-07-23-guld-i-vm-2017/` |
| `/tavlingar/europamasterskapen/` | `/nyheter/2018-05-26-em-2018-bryssel/` |
| `/sm-2001/`, `/sm-2002/`, `/sm-2004/` | `/om-oss/` |
| `/vm-2017/`, `/ubs-gravde-guld-i-wmc-2017/` | `/nyheter/2017-07-23-guld-i-vm-2017/` |
| `/sm-2017/`, `/svenska-mastare-2017/` | `/nyheter/2017-09-17-svenska-mastare-2017/` |
| `/em-2018/`, `/european-championships-for-wind-orchestras/`, `/european-championships-for-wind-orchestras-26e-maj-2018-kl-1345-i-bozar-bryssel/` | `/nyheter/2018-05-26-em-2018-bryssel/` |
| `/sm-2018/`, `/sm-i-blasmusik-15e-september-2018-crusellhallen-linkoping/` | `/nyheter/2018-09-15-svenska-mastare-2018/` |
| `/sm-2019/`, `/svenska-mastare-2019/`, `/sm-i-blasmusik-september-2019-crusellhallen-linkoping/` | `/nyheter/2019-09-14-svenska-mastare-2019/` |
| `/em-2023/`, `/ecwo-em-i-blasmusik-6-7e-maj-2023-megacite-amiens-frankrike/` | `/nyheter/2023-05-06-em-2023-amiens/` |
| `/sm-2023/`, `/svenska-mastare-2023/`, `/sm-i-blasmusik-16e-september-2023-kl-1400-crusellhallen-linkoping/` | `/nyheter/2023-09-16-svenska-mastare-2023/` |
| `/em-2024/`, `/em-i-blasmusik-ecwo-25e-maj-2024-oslo-konserthus-oslo-norge/` | `/nyheter/2024-05-25-em-2024-oslo/` |
| `/distansprojekt/` | `/nyheter/2020-05-07-distansprojekt/` |
| `/fina-ord-fran-jan-van-der-roost/` | `/om-oss/` (or wherever the quotes land) |
| `/musikinspektor-leif-karlsson/` | `/om-oss/` |
| `/massingskvintett-medverkar-vid-kulturveckan-i-rasbo/`, `/datum-och-tid-for-hostkonserten/`, `/uppsala-blasmusikfestival-stalls-in/`, `/information-om-nasta-konsert-kommer-inom-kort/` | `/nyheter/` (or the matching concert page, if the concerts slice keeps it) |
| `/biljetter-till-varkonserterna-med-orphei-drangar/`, `/biljetter-till-years-of-sound/`, `/biljetter-till-konserten-pa-vag-till-europamasterskapet-i-oslo/`, `/jam-and-juice-dance-festival-2024/` | the matching concert page if kept, else `/konserter/` |
| `/press/` | `/kontakt/` (or wherever press photos land) |
| `/category/nyhetsarkiv/` (+ `/page/N/`) | `/nyheter/` |
| `/category/svenska-masterskapen/`, `/category/europamasterskapen/`, `/category/varldsmasterskapen/` | `/om-oss/` |
| `/category/uncategorized-sv/` | `/nyheter/` |
| the 5 press-release PDFs under `/wp-content/uploads/` | `/nyheter/` (or 410) |

Slug check: the news URL pattern is `/nyheter/<slug>/`; if the slug drops the date prefix, adjust the
targets above.

## Assets

All under `https://www.uppsalablasarsymfoniker.se`. Full-size versions listed; WordPress also has
`-NNNxNNN` thumbnails.

| Asset | Belongs to | Keep? | Note |
|---|---|---|---|
| `/wp-content/uploads/2019/10/ubs010526_1.jpg`, `_2.jpg`, `_3.jpg` | SM 2001 | maybe | Historic orchestra photos for the history list. |
| `/wp-content/uploads/2019/10/sm-diplom01.jpg` | SM 2001 | maybe | Diploma scan. |
| `/wp-content/uploads/2019/10/ubs020601_3.jpg`, `_8.jpg`, `_9.jpg`, `_18.jpg` | SM 2002 | maybe | Historic photos (first title). |
| `/wp-content/uploads/2019/10/sm-diplom04.jpg` | SM 2004 | maybe | Diploma scan. |
| `/wp-content/uploads/2018/01/guld-leif-karlsson-dirigent.jpg` | VM 2017 | yes | Conductor with gold medal; news image. |
| `/wp-content/uploads/2018/01/SM-diplom.jpg` | SM 2017 | yes | Diploma; news image. |
| `/wp-content/uploads/2018/05/ubs_stage_em_2018.jpg` | EM 2018 | yes | Orchestra on stage at Bozar; best EM 2018 image. |
| `/wp-content/uploads/2018/05/leif_diploma_em_2018.jpg` | EM 2018 | maybe | |
| `/wp-content/uploads/2018/05/result_em_2018_small.png` | EM 2018 | no | Screenshot of results; the table is text already. |
| `/wp-content/uploads/2018/05/c-Jerome-Latteur-1-1080x675.jpg` | EM 2018 announcement | ask | Third-party photo (credited photographer); rights unclear. |
| `/wp-content/uploads/2018/05/sm_2018-1080x675.jpg` | SM 2018/2019/2023 announcements (hero) | maybe | Reused hero image. |
| `/wp-content/uploads/2018/09/IMG_5113.jpg` | SM 2018 | yes | |
| `/wp-content/uploads/2018/09/41799622_10156598742220295_2411785528690081792_o.jpg` | SM 2018 | ask | Taken from Facebook; source unclear. |
| `/wp-content/uploads/2019/09/svenska_mastare_2019.jpg` | SM 2019 | yes | Banner-shaped group photo. |
| `/wp-content/uploads/2019/09/diplom_sm_2019.jpg` | SM 2019 | maybe | Diploma. |
| third SM 2019 image (`/wp-content/uploads/2019/09/<name>_sm_2019.jpg`, see `/sm-2019/` source) | SM 2019 | ask | Filename names an individual; check consent before use. |
| `/wp-content/uploads/2023/09/ubs_sm_2023.jpeg` | SM 2023 | yes | For the existing SM 2023 news item (it has no image yet). |
| `/wp-content/uploads/2023/09/diplom_sm_2023-e1695064626417.jpeg` | SM 2023 | maybe | Diploma. |
| `/wp-content/uploads/2023/09/Screenshot-2023-09-18-at-21.05.58.png` | SM 2023 | no | Screenshot of a UNT article; newspaper's copyright. Link the article instead. |
| `/wp-content/uploads/2022/09/2048px-0_Amiens_-_Place_du_Don_-_Cathédrale_1-1080x675.jpeg` | EM 2023 announcement | no | Wikimedia stock photo of the city. |
| `/wp-content/uploads/2023/09/oslo_konserthus-1080x675.jpeg` | EM 2024 announcement | no | Venue's own photo. |
| `/wp-content/uploads/2018/01/flojtnot-EM.jpg` | `/tavlingar/` | maybe | Flute part / EM motif. |
| `/wp-content/uploads/2018/01/ecwo_logo_small.jpg` | `/tavlingar/europamasterskapen/` | no | Third-party logo. |
| `/wp-content/uploads/2018/11/ubs_grupp_pil_4612x6918.jpg` | Press | yes (if current) | Group press photo, 2018, portrait. |
| `/wp-content/uploads/2018/11/ubs_grupp_akant_6692x4780.jpg` | Press | yes (if current) | Group press photo, 2018, landscape. |
| `/wp-content/uploads/2018/11/ubs_grupp_akant_bw_6692x4780.jpg` | Press | yes (if current) | Same, black and white. |
| `/wp-content/uploads/2018/01/170325_0354.jpg`, `/wp-content/uploads/2018/01/close-up-ansikte.jpg`, `/wp-content/uploads/2018/01/close-up-med-pinnen-1.jpg` | Press | maybe | Conductor portraits (outgoing conductor; useful for archive items, less so for a press kit after spring 2027). |
| `/wp-content/uploads/2019/07/leif_karlsson_5_2336x3500_fotograf_marcus_boman.jpg` | Press | maybe | Conductor portrait; photographer credit in filename — keep the credit. |
| `/wp-content/uploads/2018/01/UBS_4_RGB.png` | Press | no | Old logo file; `docs/ubs-profile.html` is the logo source of truth. |
| 5 press-release PDFs (see Press table) | Press | no | Contain personal phone numbers / email. |

**Videos** (record only; embedding is issue #12):

- SM 2017 (`/sm-2017/`): YouTube `4pxv02d7n10`, `AP4LNU-L2_E`, `rD-KA4O0yHU`; playlist
  `PLMpzIic3EMjrMeeprwnilvV1wdkBR5l_T` (on `/tavlingar/svenska-masterskapen/`). Also the VM 2017 programme.
- EM 2018 (`/em-2018/`): YouTube `KNF0kUxMBis`, `P5ZY_G49oSc`, `QNiYXCs8VdA`, `gcrNgjGz3lg`.
- Distansprojekt (`/distansprojekt/`): YouTube `Hr439A50-gQ` ("Bruremarsj").
- External audio: Spotify playlist of the EM 2018 pieces (other artists) on `/tavlingar/europamasterskapen/` — drop.

**External press links worth keeping in the news items** (many may be dead; check at migration):
SVT Uppsala (SM 2017, VM 2017 ×2, EM 2018 bus), UNT (SM 2017, VM 2017, SM 2018, SM 2023),
Sveriges Radio (VM 2017, EM 2018 ×2, SM 2018, SM 2019), wmc.nl results, ecwo.eu.

## Open questions for the board

1. **SM 2025 and EM 2026 (Stuttgart):** the old site has no result page for either. Should there be news
   items, and what were the results (points, placing, programme)?
2. **"Guld vid EM 2023 och 2024":** the about page says gold at ECWO 2023 and 2024, but the old result
   pages only give 91.08 p / 7th and 91.00 p / 6th. Was a gold rating awarded (e.g. a ≥90 p band)? The
   wording on the about page and in the news items should agree.
3. **Competition history:** one list on the about page (proposed), or one news item per competition back
   to 2001? And should the early results under the old name Uppsala Blåsarsinfonietta be shown?
4. **Press page:** keep a press section with downloadable photos? If so, which group photo is current
   (the 2018 ones predate many current members), and who is the press contact (a role address, not a
   personal phone number)?
5. **Testimonials:** the Jan Van der Roost statement (2019) — add to the "Sagt om oss" quotes?
6. **Image rights:** the Facebook-sourced SM 2018 photo, the credited Bozar photo (EM 2018), and the SM 2019
   photo whose filename names an individual — OK to reuse?
7. **English:** should competition news items get English versions, or stay Swedish-only with the
   history list translated on `/en/about/`?
