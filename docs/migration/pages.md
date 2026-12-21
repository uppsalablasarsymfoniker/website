# Inventory: WordPress pages and site structure

Crawled 2026-12-03 from https://www.uppsalablasarsymfoniker.se/ (Divi theme).
Sources: `/wp-sitemap.xml` and its sub-sitemaps, every page in
`wp-sitemap-posts-page-1.xml`, the one item in `wp-sitemap-posts-project-1.xml`,
and the navigation and footer as rendered on `/`. Posts are inventoried in
other slices.

## Summary

The sitemap lists **23 WordPress pages** (plus one Divi "project", the photo
gallery `/project/narbilder/`), alongside 131 posts. Dates below are each
page's last-modified date from the sitemap, 2018-01 to 2026-11. Only three
pages are kept up to date: the home page (2026-11, the conductor search and
the next concert), `/english/` (2026-02) and `/styrelse/` (edited 2024 but
still headed "2022"). Most of the rest dates from the 2018 relaunch and has
gone stale. Eight pages are leftovers that should go: five Simple Membership
plugin stubs (2018, unfilled shortcodes and English placeholder text), `test`
(Lorem ipsum), and `hem-2` and `hem-experiment` (earlier home-page drafts, still
public). The three competition sub-pages under `/tavlingar/` duplicate the
`/sm-2017/` and `/vm-2017/` posts, plus an outdated preview of EM 2018. Most of
what is worth keeping has already been rewritten into `content/pages/`
(about, join, booking, contact, home). Still to place: the "Sagt om oss"
quotes, the press photos, the sponsor list, and the videos.

### Navigation (main menu, as rendered on `/`)

- **Hem** `/`, with anchors into the home page: Nästa framträdande
  `/#mest-aktuella-konsert`, Kommande framträdanden `/#kommande-framtradanden`,
  Möt våra musiker `/#mot-vara-musiker`, Om oss `/#om-oss`, Filmklipp
  `/#filmklipp`, Sagt om oss `/#sagt-om-oss`
- **Konserter** `/konserter/`
- **Tävlingar** `/tavlingar/`
  - Svenska mästerskapen `/tavlingar/svenska-masterskapen/`: SM 2001, 2002,
    2004, 2017, 2018, 2019, 2023 (posts `/sm-YYYY/`)
  - Världsmästerskapen `/tavlingar/varldsmasterskapen/`: VM 2017 (`/vm-2017/`)
  - Europamästerskapen `/tavlingar/europamasterskapen/`: EM 2018, 2023, 2024
    (`/em-YYYY/`)
- **Om oss** (submenu): Bilder `/bilder/`, Filmklipp `/filmklipp/`
- **Sponsorer**: anchor `#footer-bottom`, not a page. `/sponsorer/` exists but
  isn't in the menu.
- **Kontakt**: anchor `#main-footer`, not a page. `/kontakt/` is 404.
- **Press** `/press/`
- **English** `/english/`
- Header icons: Facebook, Instagram.

Not linked from the menu: `/nyheter/`, `/sponsorer/`, `/repertoar/`,
`/orkestermedlemmar/` (linked from the home page's "Alla orkestermedlemmar"),
`/styrelse/`, the membership pages, `test`, `hem-2`, `hem-experiment`.

### Home page sections (`/`)

| Section | Content | Proposal |
|---|---|---|
| Hero | "Välkommen till Uppsala Blåsarsymfoniker", link to English, header image | Already in `content/pages/home.sv.md` |
| Nästa framträdande | Next concert (Januarikalaset 2027), generated from posts | Generated from `content/concerts/` |
| Kommande framträdanden | Upcoming list, generated | Generated |
| Conductor search | "Uppsala Blåsarsymfoniker söker ny dirigent", links to a Google Form | Already migrated: `content/news/2026-08-01-vi-soker-ny-dirigent.*.md` |
| Möt våra musiker | One member Q&A profile (a 2018 post) and a link to the member list | Rework: "Möt våra musiker" on the about page, each presentation at `/musiker/<slug>/` (decision 0020, #38) |
| Om oss | Long history text. Says SM wins "fyra gånger" and EM "Våren 2022 … Amiens" as upcoming (stale) | Already reworked into `content/pages/about.sv.md` |
| Spela med oss / Sponsorer | Two short calls to action, "Kontakta oss" | Covered by `/bli-medlem/` and `/kontakt/` |
| Counters | 5 SM wins, 1 VM gold, 97/100 at SM 2023, 91 points at EM Oslo 2024 | Rework: facts belong in `/om-oss/` (they already conflict with the "fyra gånger" text and the 2025 win in about.sv.md) |
| Konstnärlig ledare | Conductor bio and portrait | Already in about.sv.md. Needs an update when the conductor leaves in spring 2027 |
| Filmklipp | 3 YouTube videos (see `/filmklipp/`) | Waiting on #12 |
| Sagt om oss | 13 quotes with portraits from adjudicators, guest conductors, composers and soloists (public figures, 2010–2019) | Rework: keep a curated few (see open questions) |
| Footer | Contact email, a phone number and a c/o postal address (both a board member's own), social links (Facebook, Instagram, YouTube), "Utvecklad av" credit, sponsor logos | Email and social links are in `content/settings.toml`. Phone and address are waiting on the board (plan.md). Sponsors: see `/sponsorer/` |

The broken `/undefined` link that plan.md mentions on the home page wasn't in
the HTML on 2026-12-03. Requesting `/undefined` gives a 404. The page has
several bare `#` links (slider controls).

### Post categories and tags seen

Categories (`/category/<slug>/`): `kommande-konserter`, `genomforda-konserter`,
`uncategorized-sv`, `repertoar`, `orkestermedlemmar` (and child
`orkestermedlemmar/med-personlig-information`, 2 archive pages), `forhandsinformation`,
`svenska-masterskapen`, `europamasterskapen`, `varldsmasterskapen`,
`nyhetsarkiv`.
Tags (`/tag/<slug>/`): `ubs-favorit`, `tavlingsstycke`, `modernt`, `avancerat`,
`fartfyllt` (used only by the two repertoire posts).
Project category: `/project_category/konserter/`.
Author archives: `/author/<name>/` (4 authors).

## Pages

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/` | Hem (Uppsala Blåsarsymfoniker) | 2026-11-01 | Home page | rework | `/` (`content/pages/home.sv.md`) | Section by section above. Intro and about text already migrated |
| `/konserter/` | Konserter | 2019-09-17 | Concert archive (generated, paged: `/konserter/page/2/`) | keep (generated) | `/konserter/` | Lists concerts back to 2019 on page 1; the posts are another slice's. "Kommande konserter" block shows "No Results Found" |
| `/nyheter/` | Nyheter | 2018-01-19 | News archive | drop (page) | `/nyheter/` (generated) | Empty: both blocks say "No Results Found". The news posts live under `/category/nyhetsarkiv/` |
| `/tavlingar/` | Tävlingar | 2019-09-19 | Competitions intro | rework | `/om-oss/` "Tävlingar" section | Says the orchestra has competed in SM 6 times and EM once, and that "i maj 2020" it goes to EM in Amiens (stale). Conductor's quotes on why compete could go into about. Image `flojtnot-EM.jpg` |
| `/tavlingar/svenska-masterskapen/` | Svenska mästerskapen | 2018-01-18 | Competition page | drop | — (redirect to the `/sm-2017/` post's new home) | Word for word the same as the `/sm-2017/` post (SM 2017: text, results table, YouTube playlist, SVT/UNT links). Menu parent only |
| `/tavlingar/varldsmasterskapen/` | Världsmästerskapen | 2018-01-18 | Competition page | drop | — (redirect to the `/vm-2017/` post's new home) | Same as the `/vm-2017/` post (WMC Kerkrade 2017 gold) |
| `/tavlingar/europamasterskapen/` | Europamästerskapen | 2018-05-23 | Competition page | drop | — (redirect to the `/em-2018/` post's new home) | A preview written before EM 2018 in Brussels ("Mot europamästerskapen 2018"), with competitors and a Spotify playlist. The `/em-2018/` post has the result |
| `/press/` | Press | 2019-09-16 | Press page | rework | Press section on `/om-oss/` or `/kontakt/` (open question) | 5 press release PDFs (2018–2019) and 8 downloadable press photos and logos. Keep the photos and the logo; attach the PDFs to their competition items or drop them |
| `/bilder/` | Bilder | 2018-05-23 | Photo index | drop | — | Links to one gallery ("Närbilder", 2018-01-03) |
| `/project/narbilder/` | Närbilder | 2018-01-03 | Photo gallery (Divi project) | rework | Pick images for `/om-oss/` or home | 20 rehearsal and concert photos from 2017–18. Use a few as page imagery; no gallery page |
| `/filmklipp/` | Filmklipp | 2019-02-09 | Video page | rework | Waiting on #12 (likely a section on `/om-oss/` or the home page) | 6 YouTube videos, all from SM 2017 and EM 2018 (Asphalt Cocktail, Mutations, Brudmarsch, The Unknown Journey, Spartacus, Wine-Dark Sea mvt 2). IDs below |
| `/english/` | English | 2026-02-17 | English landing page | rework | `/en/` and `/en/about/` | Welcome, a Johan de Meij quote, About, Join, Support, counters, conductor bio (says he works for "Västra Götaland", which contradicts the Swedish bio), photo teaser, 3 videos, contact with phone. Already covered by the `*.en.md` pages; carry over the quote if quotes are kept |
| `/sponsorer/` | Sponsorer | 2018-02-04 | Sponsors page (not in menu) | rework | Sponsor strip in the footer, or a section on `/om-oss/` | Logos of Uppsala kommun, Kulturens bildningsverksamhet and Sveriges Orkesterförbund, plus "Uppsala kulturskola" (text only). The footer shows the same three logos |
| `/orkestermedlemmar/` | Orkestermedlemmar ("Medlemmar i UBS 2022") | 2022-02-23 | Member list | drop | `/om-oss/#musiker` | About 54 names grouped by instrument (dirigent through harpa), 2022. Stale and published without consent; there is no member list (decision 0020) |
| `/styrelse/` | Styrelse ("Styrelse för verksamhetsåret 2022") | 2024-05-18 | Board list | drop | — (or a board section on `/om-oss/` if the board wants one) | 7 roles with names, no contact details, headed 2022. Not in the menu |
| `/repertoar/` | Repertoar | 2018-04-28 | Repertoire index | drop | — | Lists 2 repertoire posts (Mutations; Mont Ferrutx) and 5 tags. Never grew |
| `/membership-join/` | Join Us | 2018-02-25 | Plugin stub (Simple Membership) | drop | — | The plugin's own English placeholder text and "Insert Payment Button" |
| `/membership-join/membership-registration/` | Registration | 2018-02-25 | Plugin stub | drop | — | Unrendered `[swpm_registration_form]` |
| `/membership-login/` | Member Login | 2018-02-25 | Plugin stub | drop | — | `[swpm_login_form]` |
| `/membership-login/membership-profile/` | Profile | 2018-02-25 | Plugin stub | drop | — | `[swpm_profile_form]` |
| `/membership-login/password-reset/` | Password Reset | 2018-02-25 | Plugin stub | drop | — | `[swpm_reset_form]` |
| `/test/` | test | 2018-11-03 | Test page | drop | — | Lorem ipsum |
| `/hem-2/` | Hem (draft) | 2019-09-15 | Old home draft | drop | — | 2019 home: "Musiker sökes" (double bass), 2019 programme, short about ("vunnit SM … tre tillfällen") |
| `/hem-experiment/` | Hem (experiment) | 2019-09-17 | Old home draft | drop | — | EM 2018 recap, radio links, a broken Instagram widget ("No feed found") and an embedded Facebook feed |
| `/kontakt/` | — | — | 404 | — | `/kontakt/` | Doesn't exist; Kontakt in the menu is a footer anchor |

## Redirects

Old paths that should 301 on the new site. Paths that are the same on both
sites (`/konserter/`, `/nyheter/`) need nothing.

| Old path | Redirect to | Why |
|---|---|---|
| `/konserter/page/*` | `/konserter/` | Archive paging |
| `/tavlingar/` | `/om-oss/` | Competitions are a section of the about page |
| `/tavlingar/svenska-masterskapen/` | New home of the `/sm-2017/` post; otherwise `/om-oss/` | In the menu, probably linked from outside |
| `/tavlingar/varldsmasterskapen/` | New home of the `/vm-2017/` post; otherwise `/om-oss/` | Same |
| `/tavlingar/europamasterskapen/` | New home of the `/em-2018/` post; otherwise `/om-oss/` | Same |
| `/press/` | `/om-oss/` (or wherever the press section goes) | Linked from press releases and the menu |
| `/bilder/` | `/om-oss/` | |
| `/project/narbilder/` | `/om-oss/` | |
| `/filmklipp/` | `/om-oss/` (or the video section's home, #12) | In the menu |
| `/english/` | `/en/` | In the menu, and the URL to give English speakers |
| `/sponsorer/` | `/om-oss/` (or `/kontakt/`) | |
| `/orkestermedlemmar/` | `/om-oss/` | Linked from the home page and the English page |
| `/styrelse/` | `/om-oss/` | |
| `/repertoar/` | `/konserter/` | |
| `/category/*`, `/tag/*`, `/project_category/*`, `/author/*` | `/nyheter/` (`/category/*konserter*` and `/project_category/konserter/` to `/konserter/`) | Archive URLs in the sitemap |
| `/membership-join/*`, `/membership-login/*`, `/test/`, `/hem-2/`, `/hem-experiment/` | `/` (or let them 404) | Leftovers; probably nothing links to them |
| `/feed/`, `/?feed=rss2` | `/` (or the new feed, if there is one) | Subscribers |

## Assets

Uploads live under `https://www.uppsalablasarsymfoniker.se/wp-content/uploads/`
(written `uploads/` below).

**Press (from `/press/`)**

| Asset | Belongs to | Note |
|---|---|---|
| `uploads/2018/11/ubs_grupp_pil_4612x6918.jpg` | Press photos | Orchestra group photo, full resolution, portrait |
| `uploads/2018/11/ubs_grupp_akant_6692x4780.jpg` | Press photos | Group photo, landscape |
| `uploads/2018/11/ubs_grupp_akant_bw_6692x4780.jpg` | Press photos | The same, black and white |
| `uploads/2018/01/170325_0354.jpg` | Press photos: conductor | Leif Karlsson |
| `uploads/2018/01/close-up-ansikte.jpg` | Press photos: conductor | Leif Karlsson |
| `uploads/2018/01/close-up-med-pinnen-1.jpg` | Press photos: conductor | Leif Karlsson |
| `uploads/2019/07/leif_karlsson_5_2336x3500_fotograf_marcus_boman.jpg` | Press photos: conductor | Photo credit Marcus Boman |
| `uploads/2018/01/UBS_4_RGB.png` | Press: logo | Compare with the logo in `docs/ubs-profile.html` |
| `uploads/2018/01/Moderna-klassiker-4.2.2018.pdf` | Press release, 2018-02-04 | Concert announcement |
| `uploads/2018/04/Vägen-till-Europa-22.4.2018.pdf` | Press release, 2018-04-22 | EM 2018 |
| `uploads/2018/05/På-väg-21.5.2018.pdf` | Press release, 2018-05-21 | EM 2018 |
| `uploads/2018/05/Kalabaliken-i-Bryssel-28.5.2018.pdf` | Press release, 2018-05-28 | EM 2018 (the missing bus) |
| `uploads/2019/09/Svenska-mästare-sep-2019.pdf` | Press release, 2019-09 | SM 2019 |

**Home and English pages**

| Asset | Belongs to | Note |
|---|---|---|
| `uploads/2019/03/header-large_w2400.jpg` | Home hero | Orchestra header image |
| `uploads/2018/01/header-large.jpg`, `uploads/2017/12/1.jpg`, `2.jpg`, `3.jpg` | `/english/` hero and photo teaser | |
| `uploads/2018/01/dirigent.jpg` | Conductor section | Also on `/english/` |
| `uploads/2017/12/{johan_demeij,nils_landgren,anders_paulsson,hakan_bjorkman,kent_jonsson,annamia_larsson,kristian_moller,mats_janhagen,leif_karlsson}.png`, `uploads/2019/08/jan_van_der_roost_small-1.jpg`, `uploads/2022/02/Lennart-Blak-Jensen-foto-60x80.jpg` | "Sagt om oss" quote portraits | Small portraits. Rights unclear: the sources are probably the musicians' own press photos |
| `uploads/2026/05/UBS-rekrytering-dirigent-1920x780-1.jpg` | Conductor search | Check whether the news item already uses it |
| `uploads/2026/11/Januarikalaset-2027-1200x800-1.png` | Next concert (Januarikalaset 2027) | Check whether the concert file already uses it |
| `uploads/2017/12/ubs-logo-white.png`, `uploads/2019/03/ubs_logo_top_new.png` | Logos | Superseded by the graphical profile |

**Sponsors**

| Asset | Belongs to |
|---|---|
| `uploads/2018/02/uk_logo2_colour.png` (and footer `uk_logo_bw_micro_foot.png`) | Uppsala kommun, uppsala.se |
| `uploads/2018/02/kulturens_logo.png` (footer `kulturens_logo_micro_foot.png`) | Kulturens bildningsverksamhet, kulturens.se |
| `uploads/2018/02/sof-logo.png` (footer `sof_logo_micro_foot.png`) | Sveriges Orkesterförbund, orkester.nu |
| `uploads/2018/01/ruddocc-logo.png` | Web developer credit ("Utvecklad av", ruddocc.se), not a sponsor |

**Competitions and photos**

| Asset | Belongs to |
|---|---|
| `uploads/2018/01/flojtnot-EM.jpg` | `/tavlingar/` |
| `uploads/2018/01/SM-diplom.jpg` | SM 2017 (page and post) |
| `uploads/2018/01/guld-leif-karlsson-dirigent.jpg` | VM 2017 |
| `uploads/2018/01/ecwo_logo_small.jpg` | EM 2018 preview |
| `uploads/2018/01/CD0A0035.jpg`, `CD0A0042`, `0075`, `0078`, `0079`, `0080`, `0083`, `0132`, `0143`, `0145`, `0148`, `0149`, `0171`, `0173`, `0178`, `0305`, `0306`, `0314`, `0434`, `0438` (all `.jpg`, 20 files) | "Närbilder" gallery, `/project/narbilder/` |

**Videos (YouTube; embedding waits on #12)**

- `/filmklipp/`: `P5ZY_G49oSc` (Asphalt Cocktail, John Mackey), `KNF0kUxMBis`
  (Mutations, Bart Picqueur), `rD-KA4O0yHU` (Brudmarsch), `4pxv02d7n10` (The
  Unknown Journey), `AP4LNU-L2_E` (Spartacus), `QNiYXCs8VdA` (Wine-Dark Sea,
  mvt 2). The home and English pages show the first three.
- SM 2017 playlist: `https://www.youtube.com/embed/videoseries?list=PLMpzIic3EMjrMeeprwnilvV1wdkBR5l_T`
  (on `/tavlingar/svenska-masterskapen/` and in the `/sm-2017/` post).
- YouTube channel in the footer: `https://www.youtube.com/user/uablasarsinfonietta`
  (not in `content/settings.toml` yet).
- EM 2018 Spotify playlist: `https://open.spotify.com/user/jedaki/playlist/24945LFW0kEScl9jTChBBK`.

## Open questions for the board

1. **"Sagt om oss" quotes:** keep them? There are 13, from 2010–2019, three
   of them by the current conductor about the orchestra. If yes, which ones,
   and where: home, about, or the English page? Are the portraits cleared for
   use?
2. **Press:** should the new site have a press section with the group photos,
   logo and conductor photos? The press photos are from 2018. Are there newer
   ones? With the conductor leaving in spring 2027, should the conductor
   photos stay? Should the 2018–2019 press releases (PDFs) be kept?
3. **Sponsors:** who are the current sponsors and funders? The site lists
   Uppsala kommun, Kulturens bildningsverksamhet, Sveriges Orkesterförbund and
   (on `/sponsorer/` only) Uppsala kulturskola. Should they appear as a footer
   strip or on a page, and do we have current logos?
4. **Achievements:** how many SM wins is it now? The home page says 4 in its
   text and 5 in its counter, and about.sv.md mentions a 2025 win. Which
   figures should the about page state?
5. **Board list:** should the new site list the board (roles only, or names
   with consent)? The current page is headed 2022.
6. **Videos and photos:** all six videos are from 2017–2018 and the only
   gallery is from 2018. Are there newer recordings or photos to feature
   instead? See #12.
7. **Competitions:** is a section on `/om-oss/` enough, or should there be a
   page that collects SM/VM/EM results?
8. **Web credit:** keep the "Utvecklad av" credit for the old site's
   developer? (Probably not on the new site.)
