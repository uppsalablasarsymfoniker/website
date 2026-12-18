# Inventory slice: member profiles and media

Crawled 2026-12-03 from https://www.uppsalablasarsymfoniker.se/ (all 155 URLs in
`/wp-sitemap.xml`: 131 posts, 23 pages, 1 portfolio "project"), plus the
category feed `/category/orkestermedlemmar/feed/?paged=1..5`. The REST API
(`/wp-json/`) and the `/wp-content/uploads/` directory listing return 403, so the
media library itself could not be listed; everything below is what pages and
posts actually link to.

## Summary

**Member profiles:** 50 posts in the category *Orkestermedlemmar*, published
2018-04-30 to 2018-05-22 (48 in April, 2 in May 2018), never updated since. Each
sits at the site root as `/<firstname-lastname>/`. Every post has the same Divi
layout: the member's name as `<h1>`, their instrument in grey under it, one
portrait photo (45 of 50 posts; 43 distinct files), and a "back to orchestra
members" link. Only 9 posts also have the five-question Q&A ("Hur länge har du
varit med i UBS?", "Berätta om din musikaliska bakgrund!", "Vilket är ditt bästa
minne med UBS?", "Vilken musik tycker du är roligast att spela?", "Vad gör du
annars?"); 7 posts carry the sub-category *Med personlig information*. The set
includes the conductor's and some board members' profiles. A second set of 37
round-cropped portraits (2018-05, `*-rund.png`) illustrates `/orkestermedlemmar/`
and `/styrelse/`.

**Media:** 223 distinct uploaded files are linked from content (plus ~20 theme
and footer files on every page), totalling about **124 MB**: 115 photos/posters
in JPEG/PNG/AVIF, 6 PDFs (0.7 MB), 3 huge press group photos (54 MB) and 5
conductor press photos/logo (15 MB). Uploads run 2015-03 to 2026-11. Member
portraits account for 80 files (10 MB). Video: 8 distinct YouTube videos and 1
YouTube playlist, all from the orchestra's channel
`youtube.com/user/uablasarsinfonietta`, embedded on 7 pages; no Vimeo, no
self-hosted video or audio. Two linked files are already 404.

## Table

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/<firstname-lastname>/` (50 posts; list from category feed) | Member name | 2018-04-30 – 2018-05-22 | Post, category *Orkestermedlemmar* | drop | — (301 to `/om-oss/`) | Name, instrument, photo; 9 with Q&A. Eight years stale, no recorded consent; decision 0012 makes photos and profiles opt-in and later. If the board wants "Möt våra musiker" back, collect fresh answers with consent, don't migrate these. |
| `/category/orkestermedlemmar/`, `/category/orkestermedlemmar/med-personlig-information/` | Category archives | — | Archive | drop | — (301 to `/om-oss/`) | Listing pages for the profiles above. |
| `/orkestermedlemmar/` (images only) | Orkestermedlemmar | 2022 | Page | drop images | — | 52 `*-rund.png` uses (37 distinct round crops incl. one `missing-rund.png` placeholder). The page itself belongs to the pages slice. |
| `/styrelse/` (images only) | Styrelse | 2022 | Page | drop images | — | 10 round crops reused from the member set. |
| `/press/` | Press | 2018–2019 | Page | rework | `/om-oss/` press section, or a later `/press/` page | 5 press releases (PDF) and 8 press images. Keep the group photos and logo as a press kit; conductor photos only while he is conductor (a new conductor is being recruited). Old releases are history: drop or link from news. |
| `/bilder/` | Bilder | 2018 | Page | drop | — (301 to `/om-oss/`) | One-paragraph intro and a link to the single gallery below. |
| `/project/narbilder/` | Närbilder | 2018-01-03 | Portfolio project | drop (or rework into one about-page gallery) | — (301 to `/om-oss/`) | 20 rehearsal close-ups (`2018/01/CD0A0*.jpg`, ~60 KB each, web-sized only). Identifiable musicians; ask before reuse. |
| `/project_category/konserter/` | Portfolio category | — | Archive | drop | — (301 to `/konserter/`) | Empty-ish theme leftover. |
| `/filmklipp/` | Filmklipp | 2018 | Page | rework | `/om-oss/` video section (pending #12 / decision 0014) | YotuWP gallery, 6 videos on page 1 of 4 (later pages load by AJAX); channel link. |
| `/sm-2017/`, `/vm-2017/` | SM 2017, VM 2017 | 2017 | Posts | (pages slice) | — | Embed 3 videos each: `4pxv02d7n10`, `AP4LNU-L2_E`, `rD-KA4O0yHU`. |
| `/em-2018/` | EM 2018 | 2018 | Post | (pages slice) | — | Embeds 4 videos: `gcrNgjGz3lg`, `KNF0kUxMBis`, `P5ZY_G49oSc`, `QNiYXCs8VdA`; links the "Kalabaliken i Bryssel" PDF. |
| `/tavlingar/svenska-masterskapen/` | Svenska mästerskapen | — | Page | (pages slice) | — | Embeds playlist `PLMpzIic3EMjrMeeprwnilvV1wdkBR5l_T`. |
| `/distansprojekt/` | Distansprojekt | 2020? | Post | (news slice) | — | Embeds video `Hr439A50-gQ` (lockdown remote project, by its title). |
| `/`, `/english/`, `/hem-2/`, `/hem-experiment/` | Home and leftovers | — | Pages | (pages slice) | — | Home and English embed `KNF0kUxMBis`, `P5ZY_G49oSc`, `rD-KA4O0yHU`; hem-experiment a different trio. |

### Videos (for issue #12)

| YouTube ID | Title on YouTube | Appears on |
|---|---|---|
| `KNF0kUxMBis` | Mutations – Bart Picqueur | `/`, `/english/`, `/filmklipp/`, `/em-2018/`, `/hem-2/` |
| `P5ZY_G49oSc` | Asphalt Cocktail – John Mackey | `/`, `/english/`, `/filmklipp/`, `/em-2018/`, `/hem-2/` |
| `QNiYXCs8VdA` | Wine Dark Sea, Movement 2 – John Mackey | `/filmklipp/`, `/em-2018/` |
| `gcrNgjGz3lg` | (EM 2018 recording) | `/em-2018/` |
| `rD-KA4O0yHU` | "Brudmarsch" | `/`, `/english/`, `/filmklipp/`, `/sm-2017/`, `/vm-2017/`, `/hem-2/`, `/hem-experiment/` |
| `4pxv02d7n10` | "The Unknown Journey" | `/filmklipp/`, `/sm-2017/`, `/vm-2017/`, `/hem-experiment/` |
| `AP4LNU-L2_E` | "Spartacus" | `/filmklipp/`, `/sm-2017/`, `/vm-2017/`, `/hem-experiment/` |
| `Hr439A50-gQ` | (Distansprojekt) | `/distansprojekt/` |
| playlist `PLMpzIic3EMjrMeeprwnilvV1wdkBR5l_T` | SM recordings | `/tavlingar/svenska-masterskapen/` |

Proposal: keep links to all of them; the new site embeds (or links) a short
curated set on the about page and the competition news posts. No video files to
migrate.

## Redirects

| Old path | 301 to | Why |
|---|---|---|
| `/henrik-bjorke/`, `/oskar-kaver/`, `/mats-wessling/`, `/niklas-wahlstrom/` | `/musiker/<same slug>/` | Kept as "Möt våra musiker" presentations ([0020](../decisions/0020-no-member-list.md), #38). |
| `/<firstname-lastname>/` × 46 other member profiles (regenerate the slug list from `/category/orkestermedlemmar/feed/?paged=1..5` at migration time, not from this public file) | `/om-oss/#musiker` | Dropped; there is no member list ([0020](../decisions/0020-no-member-list.md)). |
| `/category/orkestermedlemmar/` and `/category/orkestermedlemmar/med-personlig-information/` | `/om-oss/` | Dropped archives. |
| `/orkestermedlemmar/`, `/styrelse/` | `/om-oss/` | (Also in pages slice.) |
| `/press/` | `/kontakt/#press` | The press section is on the contact page. |
| `/bilder/`, `/project/narbilder/` | `/om-oss/` | Gallery dropped. |
| `/filmklipp/` | `/om-oss/` | Video section of about. |
| `/project_category/konserter/` | `/konserter/` | Theme leftover. |
| `/wp-content/uploads/2018/11/ubs_grupp_*.jpg`, `/wp-content/uploads/2018/01/UBS_4_RGB.png` | the same files at their new asset paths, or `/om-oss/` | Press photos are likely linked from newspapers and partner sites. |
| `/wp-content/uploads/*.pdf` (5 press releases) | `/om-oss/` (or `/nyheter/` posts if rewritten as news) | Old press releases may be linked externally. |

## Assets

All URLs are under `https://www.uppsalablasarsymfoniker.se/wp-content/uploads/`.
Sizes from `Content-Length` (HEAD), originals only (WordPress also serves
`-WxH` thumbnails of most).

### Keep

| File | Size | Belongs to | Note |
|---|---|---|---|
| `2018/11/ubs_grupp_akant_6692x4780.jpg` | 20.0 MB | Press kit | Group photo, landscape, 32 MP. Keep the original outside the repo (or in R2); commit a web-sized copy. |
| `2018/11/ubs_grupp_akant_bw_6692x4780.jpg` | 15.0 MB | Press kit | Same, black and white. |
| `2018/11/ubs_grupp_pil_4612x6918.jpg` | 19.3 MB | Press kit | Group photo, portrait. Ask the board whether a newer group photo exists (2018 line-up). |
| `2018/01/UBS_4_RGB.png` | 0.02 MB | Press kit | Logo; compare with `docs/ubs-profile.html` / `assets/images/ubs-logo.png` and keep only the current logo. |
| `2025/02/UBS-vertical.png` | 3.3 MB | Jubileumskonsert 2025 | Already in repo as `assets/images/concerts/2025-05-17-jubileumskonsert.webp`. |
| `2024/11/januarikalaset_960_540.avif` | small | Januarikalaset 2025 | Already in repo (`2025-02-01-januarikalaset.avif`). |
| `2026/04/564212574_…_n.jpg` | 0.8 MB | Januarikalaset 2026 | Already in repo (`2026-01-31-januarikalaset.webp`). |
| `2026/04/b56b09d7a707067c698a4c31ff1e91c280abc5.avif` | small | Vårkonsert med Allmänna Sången 2026 (sidebar) | Already in repo (`2026-05-09-varkonsert-allmanna-sangen.avif`). |
| `2026/04/Soul-Music-Party-…-13-Juni-2026.jpg` | small | Soul Music Party 2026 | Already in repo. |
| `2026/07/UBS-Banda-La-Valenciana-1920x1080-v06-flyttad-konsert.jpg` | 1.6 MB | Banda La Valenciana 2026 | Already in repo. |
| `2026/10/Repetition-ECWO-1920x1080-v01.jpg` | 1.1 MB | Öppen repetition 2026 | Already in repo. |
| `2026/11/Januarikalaset-2027-1200x800-1.png` | 1.2 MB | Januarikalaset 2027 | Already in repo. |
| `2026/05/UBS-rekrytering-dirigent-1920x780-1.jpg` | small | News: vi söker ny dirigent | Already in repo. |
| Concert posters and photos, 2015–2024 (≈40 files, e.g. `2015/03/camina-burana.jpg`, `2016/06/nationaldagsfirande.jpg`, `2016/10/annamia.jpg`, `2017/02/peterochvargen.jpg`, `2017/05/departure.jpg`, `2017/08/sensommarkonsert.jpg`, `2017/11/rigmor-gustafsson.jpg`, `2017/12/blasarfest.jpg`, `2017/12/passion.png`, `2017/12/some-other-time.jpg`, `2018/02/varkonsert-2018.jpg` (2.9 MB), `2018/05/UBS-Genrep-bakgrund-blur.jpg`, `2018/05/c-Jerome-Latteur-1.jpg`, `2018/05/Uppsala_Loves_Hiphop_450px_webb.jpg`, `2018/05/sm_2018.jpg`, `2018/08/MG_5868.jpg` (2.2 MB), `2018/08/MG_9073.jpg` (2.3 MB), `2018/08/domkyrkanute-1.jpg`, `2018/08/hiphop_pr_officiell_1100x771.jpg`, `2018/08/varkonsert_2019_2.png`, `2019/01/Paviljong822.jpg`, `2019/03/hostkonsert_2019.jpg`, `2022/02/od-rund-1300.jpg`, `2022/04/hmvk-uppsala.jpeg`, `2022/09/ubs-21-maj-2023.png`, `2022/10/Three_Mute_Tenors_Tickster.jpg` (5.2 MB), `2023/09/oslo_konserthus.jpeg`, `2024/03/mot_oslo.jpeg`) | ≈ 30 MB | The matching concert post | Keep only with concerts the concerts slice keeps; convert to WebP/AVIF ≤ 200 KB each. Some are venue or stock photos (`2022/09/2048px-0_Amiens_…Cathédrale_1.jpeg` from Wikimedia, `2022/09/Hugo_Alfvén_Kungsträdgården_1937.jpeg`, `2018/08/glyph-logo_May2016.png`): check licences before reuse. |
| Competition photos and diplomas: `2018/01/SM-diplom.jpg`, `2018/01/guld-leif-karlsson-dirigent.jpg`, `2018/05/leif_diploma_em_2018.jpg`, `2018/05/result_em_2018_small.png`, `2018/05/ubs_stage_em_2018.jpg`, `2018/09/IMG_5113.jpg`, `2018/09/41799622_…_o.jpg`, `2019/09/diplom_sm_2019.jpg`, `2019/09/svenska_mastare_2019.jpg`, one 2019 SM portrait (`2019/09/*_sm_2019.jpg`), `2019/10/sm-diplom01.jpg`, `2019/10/sm-diplom04.jpg`, `2019/10/ubs010526_{1,2,3}.jpg` (SM 2001), `2019/10/ubs020601_{3,8,9,18}.jpg` (SM 2002), `2023/09/diplom_sm_2023-e1695064626417.jpeg`, `2023/09/ubs_sm_2023.jpeg` | ≈ 5 MB | SM/VM/EM pages and news | The orchestra's history; keep with whichever competition news posts survive (the 2023 SM news is already migrated). |
| `2018/05/ubs-nanna-2018.jpg`, `2018/06/ubs-as-audience-2018.jpg` (1.3 MB) | ≈ 2 MB | Used as generic concert images | Candidates for about/home imagery if the board has nothing newer. |
| Sponsor logos: `2018/02/kulturens_logo.png`, `2018/02/sof-logo.png`, `2018/02/uk_logo2_colour.png`, `2023/06/uppsala_kommun_logo_50px.png`, `2018/01/ruddocc-logo.png` (footer), `2022/02/varldsklass_uppsala_1208x126.png` | < 0.2 MB | `/sponsorer/`, footer, concerts | Keep only for current sponsors; get fresh vector logos from them. |

### Rework or ask

| File | Size | Belongs to | Note |
|---|---|---|---|
| `2018/01/170325_0354.jpg`, `2018/01/close-up-ansikte.jpg`, `2018/01/close-up-med-pinnen-1.jpg`, `2019/07/leif_karlsson_5_2336x3500_fotograf_*.jpg` | 15 MB | `/press/` conductor photos | Keep while he is conductor; the 2019 file names the photographer, so keep the credit. |
| `2018/01/dirigent.jpg`, `2018/05/leif.jpg`, `2017/12/leif-karlsson.jpg`, and 4 portraits in `2018/04/<firstname>.jpg` used by five conductor/soloist bio posts | small | Home, conductor and soloist bio posts | Same question: current people only. |
| `2017/12/*.png` testimonial portraits (10: adjudicators, composers, conductors), `2019/08/jan_van_der_roost_small-1.jpg` | small | Home "Sagt om oss", English | Keep only if the quotes are kept; these are third parties' photos, so check rights. |
| PDFs: `2018/01/Moderna-klassiker-4.2.2018.pdf`, `2018/04/Vägen-till-Europa-22.4.2018.pdf`, `2018/05/På-väg-21.5.2018.pdf`, `2018/05/Kalabaliken-i-Bryssel-28.5.2018.pdf`, `2019/09/Svenska-mästare-sep-2019.pdf`, `2017/12/Carmina-Burana-och-Carl-Orff.pdf` | 0.7 MB total | `/press/` (5), Carmina Burana concert (1, programme note) | Rework the 2019 SM release into a news post if the board wants it; otherwise drop. |

### Drop

| Files | Count / size | Belongs to | Why |
|---|---|---|---|
| `2018/04/*.jpg` member portraits | 43 files, 9.9 MB | Member profile posts | Personal data from 2018 without recorded consent (decision 0012). |
| `2018/05/*-rund.png` round crops | 37 files, 0.3 MB | `/orkestermedlemmar/`, `/styrelse/` | Same. |
| `2018/01/CD0A0*.jpg` gallery | 20 files, 1.2 MB | `/project/narbilder/` | One 2018 gallery, web-sized only; identifiable musicians. |
| `2017/12/{1,2,3}.jpg`, sponsor logos and 5 soloist portraits in `2017/12/` linked only from that post, `2017/12/camina-burana-full.jpg` | ~13 files | Carmina Burana post, old home slider | Old sponsor and soloist art of a 2015 concert; drop unless that concert is kept. |
| `2018/05/1280px-Flag_of_the_United_Kingdom.svg_.png`, `2017/12/ubs-logo-white.png`, `2019/03/ubs_logo_top_new.png`, `2017/12/favicon.png`, `2022/02/{fb,insta,youtube}-small*.png`, `2018/02/*_micro_foot.png`, `2018/05/flogo_rgb_hex-brc-site-250.png`, `2019/03/header-large_w2400.jpg` | — | Theme chrome | The new site has its own logo, icons (decision 0015) and header. |
| `2023/09/Screenshot-2023-09-18-at-21.05.58.png` | 2.9 MB | SM 2023 post | A screenshot of results; the text belongs in the news post. |
| `sb-instagram-feed-images/` | — | `/hem-2/`, `/hem-experiment/` | Instagram plugin cache. |
| `2018/01/header-large.jpg`, `2022/02/Lennart-Blak-Jensen-foto.jpg` | — | `/english/`, `/` | Already 404 on the current site. |

**Estimated volume to migrate:** about 35–40 MB of originals if every "keep"
row is taken, dominated by the three press group photos (54 MB) which should
stay out of git (web copies only, originals linked or in R2). Converted to
WebP/AVIF at web size, the kept set is a few MB.

## Open questions

1. Does the board want member profiles ("Möt våra musiker") back at all? If yes,
   start fresh with consent and current answers; the 2018 posts are not migrated.
2. Is there a newer group photo than November 2018, and who holds the rights
   (photographer, licence) to the 2018 group photos and the conductor photos?
3. Should press photos of the current conductor stay up during the conductor
   search, and what replaces them afterwards?
4. Is a separate press page wanted (press kit, logo download), or is a section on
   the about page enough?
5. Which videos represent the orchestra best today? All recordings are from
   2017–2018 (plus one remote project); is there anything newer on the channel?
6. Does the board have the original files for the 2001/2002 SM photos and the
   old concert posters, or only these web copies?
7. Are the "Sagt om oss" quotes still to be used, and may we use the third-party
   portraits that go with them?
