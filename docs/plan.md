# UBS website — plan

Public website for Uppsala Blåsarsymfoniker (UBS), replacing the current
WordPress/Divi site at uppsalablasarsymfoniker.se (`ubs.nu` redirects there).

This file describes what the site is and is meant to be, and is edited in
place as that changes. Why each choice was made is in `docs/decisions/`;
progress and open work are GitHub issues, grouped by milestone. Preview:
https://website.uppsalablasarsymfoniker.workers.dev/

Repository: `uppsalablasarsymfoniker/website` on GitHub.

## Goals

- Board members can update content from a browser, without touching code.
- AI agents can update content just as easily — plain files in git, no
  proprietary API in the way.
- As little technology as possible: Gleam, static HTML, no database, no
  server to run or patch.
- Follows the UBS graphical profile (`docs/ubs-profile.html`).
- Swedish first, with English throughout.

## Architecture

A static site built by Gleam from Markdown content in this repo, edited
through a git-based CMS.

```
 board member ──► /admin (Sveltia CMS, in the browser)
                        │ commits via GitHub API
 AI agent ──────────────┤ edits files, opens PR / commits
                        ▼
                 GitHub repo: content/*.md + images
                        │ push, or the daily schedule, triggers CI
                        ▼
          GitHub Actions: gleam run build → dist/ (HTML, CSS, assets)
                        │
                        ▼
          Cloudflare Workers static assets
```

### Does a static site work with a CMS web UI?

Yes. A git-based CMS is itself a static single-page app served at `/admin`.
It reads and writes Markdown files in the GitHub repo through the GitHub API,
so every save is a commit, and each commit triggers a rebuild and deploy
(typically under a minute). There is no CMS server or database.

Trade-offs to accept:

- Edits appear after the rebuild, not instantly. The CMS shows a preview
  while editing.
- Editors sign in with a GitHub account — **agreed**. Each editor needs the
  Write role on the repository. See *CMS* for the sign-in options.
  Write lets them change code too, which is accepted
  ([0030](decisions/0030-editors-commit-directly.md)).
- Anything dynamic — a contact form, a newsletter sign-up — needs an
  external service. See *Forms*.

### Why this CMS shape is agent-friendly

Content is Markdown with TOML front matter in a fixed folder layout, and the
CMS config (`assets/admin/config.yml`) doubles as the schema. An agent edits
the same files the CMS does, reviewable as an ordinary diff, with git history
as the audit log and undo. No API keys, MCP server, or vendor account
required.

### Alternatives considered

Hosted and self-hosted CMSs, Decap CMS, a Gleam server, and `lustre_ssg`:
see decisions [0001](decisions/0001-static-site-built-with-gleam.md),
[0002](decisions/0002-sveltia-cms.md), and
[0004](decisions/0004-hand-written-build-module.md).

### Technology

| Concern | Choice |
|---|---|
| Generator | Gleam, a hand-written build module; Lustre elements rendered to HTML strings. Structure follows Hayleigh Thompson's `hayleigh.dev` (see *Repository layout*) |
| Markdown | `mork` — passes the full CommonMark spec test suite |
| Front matter | TOML (`+++` delimited), parsed with `tom`. Sveltia writes it with `format: toml-frontmatter`. Markdown rather than Djot: [0003](decisions/0003-markdown-with-toml-front-matter.md) |
| Dates | `gleam_time`. Sveltia writes native TOML date-times (`2027-01-30T19:00:00.000`) and dates (`2027-01-30`) |
| CSS | Tailwind, run from the build through `glailglind`; profile tokens in `@theme`; no DaisyUI ([0005](decisions/0005-tailwind-without-daisyui.md)) |
| Fonts | Self-hosted woff2 (as in Orkestra) — no request to Google at runtime |
| CMS | Sveltia CMS, loaded from unpkg unversioned, as its docs recommend |
| Hosting | Cloudflare Workers static assets, deployed from GitHub Actions ([0016](decisions/0016-cloudflare-hosting-now.md)). Rebuilt on push and daily, so a concert moves to "past" without an edit |
| Images | Sveltia converts uploads to WebP in the browser; images are shown whole ([0010](decisions/0010-images-shown-whole.md)) |
| Video | Thumbnail downloaded from YouTube by the build; a `youtube-nocookie.com` player only once play is pressed ([0022](decisions/0022-youtube-thumbnails-at-build.md), [0023](decisions/0023-videos-in-menu-and-play-control.md)) |

## Languages

Swedish is the default and lives at the site root; English lives under `/en/`
([0006](decisions/0006-swedish-first-languages.md)).

| Content | Swedish | English |
|---|---|---|
| General pages (home, about, join, contact) | required | **required** — the CMS won't save without it, and the build fails without it |
| Concerts, news | required | optional |
| UI text (navigation, labels, dates) | in code | in code |

- Translations are separate files side by side: `content/concerts/<slug>.sv.md`
  and `<slug>.en.md`.
- Fields that don't vary by language — dates, venue, ticket link, image — are
  read from the Swedish file only.
- An English listing shows every concert and news item. An item without an
  English translation shows its Swedish text, marked `lang="sv"` and labelled
  "In Swedish".
- Every route exists in both languages, untranslated concerts and news
  included, so the language switch always links to the same page in the other
  language, and every page declares both with `<link rel="alternate"
  hreflang>`.
- `lang="sv"` goes on the Swedish title, summary, and body only — never on
  the English navigation, labels, and dates around them.

| Swedish | English |
|---|---|
| `/` | `/en/` |
| `/om-oss/` | `/en/about/` |
| `/bli-medlem/` | `/en/join/` |
| `/kontakt/` | `/en/contact/` |
| `/konserter/`, `/konserter/<slug>/` | `/en/concerts/`, `/en/concerts/<slug>/` |
| `/nyheter/`, `/nyheter/<slug>/` | `/en/news/`, `/en/news/<slug>/` |
| `/tavlingar/` | `/en/competitions/` |
| `/musiker/<slug>/` | `/en/musicians/<slug>/` |
| `/filmklipp/` | `/en/videos/` |
| `/grafisk-profil/` | (one page, in English) |
| `/konserter/<year>/` | `/en/concerts/<year>/` |

## Repository layout

```
content/          Markdown + TOML front matter, edited by the CMS and agents
  pages/          <page>.sv.md + <page>.en.md
  concerts/       <slug>.sv.md [+ <slug>.en.md]
  news/           <slug>.sv.md [+ <slug>.en.md]
  musicians/      <slug>.sv.md [+ <slug>.en.md]
  quotes/         <year>-<name>.toml, one per "Sagt om oss" quote
  settings.toml   contact details, social links
src/
  app.css               Tailwind input with the profile tokens
  ubs_website.gleam     entry point: `gleam run build`
  ubs_website/
    build.gleam         renders every route and writes dist/
    error.gleam         one error type for everything the build can fail on
    site.gleam          where the site is published (SITE_URL) and when built
    route.gleam         every page's path in each language
    tailwind.gleam      runs Tailwind through glailglind
    data/               what the content is, and loading it from content/:
                        entry (front matter + Markdown), content (all of it),
                        language, page, concert, news, competition,
                        musician, quote, settings
    view/               how it looks: document (shell, header, footer, 404),
                        page (general pages, home sections), concert, news,
                        competition, timeline, musician, quote, date
    meta/               sitemap.xml and robots.txt
test/                   gleeunit tests
dev/                    `gleam dev`: serves dist/, rebuilds and reloads on
                        changes; dev-only dependencies (mist, polly, shellout)
assets/                 copied to dist/ as is
  admin/              Sveltia: index.html + config.yml
  fonts/              self-hosted woff2 + OFL licences
  images/             logos; uploads/ for CMS media
dist/                   build output, not committed
workers/cms-additions/  the CMS sign-in Worker (Sveltia CMS Additions)
workers/cms-auth/       the earlier sign-in Worker (sveltia-cms-auth), until removed
wrangler.jsonc          the site's Cloudflare deploy
```

The layout mirrors Hayleigh Thompson's `hayleigh.dev`
(github.com/hayleigh-dot-dev/hayleigh.dev): `data/` for what the content is,
`view/` for how it looks, `meta/` for machine-readable output, and one build
module. Unlike that site, the build returns errors rather than asserting, per
*Build, test, deploy*.

Build: `gleam run build`. Preview: `gleam dev`, which serves `dist/` at
`http://localhost:8000`, rebuilds when `content/`, `src/` or `assets/` change,
and reloads open pages.
`SITE_URL` sets the public address, including any path the site lives under
(e.g. `https://example.org/ubs-website`); without it the build targets
`http://localhost:8000`.
Every internal link and asset URL goes through `route.gleam`, which adds the
path, so the site works both at a domain root and under a project path.
`CLOUDFLARE_ANALYTICS_TOKEN` adds the analytics script when set.

## Content model

Milestone 1 builds the first five collections. The rest arrive with the
migration, once it is decided what to keep.

| Collection | Storage | Fields | Notes |
|---|---|---|---|
| `pages` | `content/pages/<page>.<locale>.md` | title, description (meta), body · home also: the banner (line, slogan, photo and its description) and the join and booking button labels · contact also: the booking section (heading, text) and the press section (text, group photo, its description and caption, button text) | Fixed set: home, about, join, contact, and concerts, competitions and videos, whose body is an optional intro above the list the site builds. Both languages required. Running text lives here or in another collection; navigation, section headings, labels and dates stay in the code. |
| `concerts` | `content/concerts/<slug>.<locale>.md` | title, summary, body · *Swedish only:* performances (each a start and a venue, so one concert can play in several places; the start is a date-time, or a bare date for an old concert whose time was never published), ticket URL, image | Upcoming vs. past derived from the last performance. Program and collaborators go in the body. Tickets are always sold elsewhere; the site only links out. |
| `news` | `content/news/<slug>.<locale>.md` | title, summary, body · *Swedish only:* date, image, gallery (image and alt text each), competition (event, city, place, entrants, points, award) | A news item with a competition is also listed on `/tavlingar/` ([0017](decisions/0017-competitions-as-news-with-results.md)) |
| `musicians` | `content/musicians/<slug>.<locale>.md` | instrument, body (the questions as headings, answers below) · *Swedish only:* name, photo | "Möt våra musiker": current members' own presentations ([0020](decisions/0020-no-member-list.md)) |
| `quotes` | `content/quotes/<year>-<name>.toml` | name, role, role in English (optional), text, the text's language, year, portrait, featured | "Sagt om oss". Shown newest first, then by name. Each quote stays in the language it was said in. Featured ones show on the home page. |
| `videos` | `content/videos/<date>-<title>.toml` | title, composer, YouTube ID or address, date, the name the orchestra played under (UBS, or its earlier name Blåsarsinfonietta), news item, thumbnail (optional, replaces YouTube's), featured | "Filmklipp" on `/filmklipp/`, by year; also on their news item, and the newest featured one on the home page ([0022](decisions/0022-youtube-thumbnails-at-build.md), [0023](decisions/0023-videos-in-menu-and-play-control.md)) |
| `settings` | `content/settings.toml` | email, phone, postal address, Facebook, Instagram, press folder, sponsors (name, link, white logo) | Footer and contact page. The press folder is a public Google Drive folder ("Pressmaterial" on the UBS shared drive, owned by info@) with full-size group photos and the logo kit. |
| `press` | later | releases; press images with photographer credit | |

## CMS

Sveltia CMS at `/admin`, configured in `assets/admin/config.yml`.

```yaml
i18n:
  structure: multiple_files
  locales: [sv, en]
  default_locale: sv
```

- **pages** — singletons, so each page opens straight from the side menu
  rather than from a list; one per page, file path
  `content/pages/about.{{locale}}.md`. Fields `i18n: true`, which makes every
  locale required, and each page's `preview_path` links it to the live site. The home page's boxes and the contact page's press section
  are object fields; the press photo is `i18n: duplicate`, so it is chosen
  once for both languages.
- **concerts**, **news** — folder collections, `format: toml-frontmatter`.
  New entries start in Swedish only (`initial_locales: default`); an editor
  switches English on to translate, and an English that is on must have its
  title, summary, and text. Language-neutral fields are `i18n: false`, stored
  in the Swedish file only, where the site reads them. File names: news
  `<date>-<title>`, concerts `<first performance date>-<title>`, in ASCII. The
  file name can't be edited, since the build needs the date and renaming moves
  the page. A news item's competition result is an object whose type is the
  event, so the medal field only appears for the World Music Contest.
- **musicians** — a folder collection like news: instrument and text
  translatable, name and photo in the Swedish file only. The file name comes
  from the name and can't be edited, since each musician's page is a redirect
  target.
- **quotes** — a folder collection of plain TOML files (`format: toml`), no
  i18n: one entry per quote. Portraits are shrunk to 160 px on upload, since the
  build makes no copies of them.
- **settings** — a singleton with `format: toml`, no i18n, after the pages
  and a divider. Sveltia has no collapsible menu groups, so pages and settings
  share the always-open singleton group.
- **Icons** — every collection and singleton has a Material Symbols `icon`
  in the side menu.
- **Lists** — newest first by default; concerts and news grouped by year;
  filters for competition results and for what the home page shows; videos
  and quotes as tables that can be edited several at a time.
- **Text editor** — only the formatting the site styles: bold, italic, links,
  headings 2 and 3, lists, and quotes, which get the profile's brass line. No
  images in the text; news has its gallery
  ([0034](decisions/0034-text-editor-formatting.md)).
- **Live-site links** — `site_url` (the preview address until the domain
  moves, #15) and a `preview_path` on every collection and page give each
  entry a "View on Live Site" button (#17). The English version gets `/en/`
  in front of the Swedish path (`/en/konserter/…`), which `assets/_redirects`
  sends on to the English page (`/en/concerts/…`), since Sveltia can only add
  the language code, not translate the path.
- **Media** — `media_folder: assets/images/uploads`, `public_folder:
  /images/uploads`, with the WebP transformation from *Technology*. Concerts
  and news have their own folders, `assets/images/concerts` and
  `assets/images/news`, so the CMS shows their existing images.

### Sign-in

Sveltia runs entirely in the editor's browser and talks to the GitHub API
directly, so all it needs is a GitHub access token that may write to this
repository. Sign-in is how the browser gets that token.

**Decided:** Sveltia CMS Additions
([0033](decisions/0033-cms-additions.md), superseding
[0007](decisions/0007-sign-in-with-github.md)). Editors sign in with a
username and password, or with GitHub if they are in the organisation, and
get a token limited to this repository and their role (admin, editor or
viewer). Additions also gives entry locks, comments on entries, and API keys
an admin shares with everyone (the Administration page's Credentials).

How it is set up:

- The Worker is `workers/cms-additions/`: the package's Cloudflare template,
  with the code from the `@sveltia/cms-additions` npm package pinned in
  `pnpm-lock.yaml`. Dependabot proposes upgrades.
  `.github/workflows/cms-additions.yml` deploys it to
  `sveltia-cms-additions.uppsalablasarsymfoniker.workers.dev` when that
  folder changes. Its data (accounts, sessions, comments, locks, encrypted
  keys) is in a SQLite Durable Object, on the Workers Free plan.
- `ADMIN_SECRET` is a Worker secret, set in the Cloudflare dashboard and kept
  in a password manager. It unlocks the setup wizard ("Use Admin Secret" on
  the sign-in page) and protects the key that encrypts the stored secrets.
- The setup wizard creates a GitHub App for the site, installed on this repository
  only. Saves by editors without GitHub sign-in are committed through it in
  the editor's name.
- Every setting (users, allowed domains, sign-in with GitHub and its sign-up
  rule for the organisation, shared keys) lives in the service and is
  managed on the CMS's Administration page, not in this repository.
- `assets/admin/config.yml` sets `backend.auth_type: additions` and names the
  Worker as `backend.base_url`.
- The earlier sign-in Worker, `workers/cms-auth/` (`sveltia-cms-auth`, with
  the GitHub App "UBS Website CMS"), stays until sign-in through Additions
  has worked for a while, then goes.

## Pages

Header: the logo with the name in two lines of capitals beside the mark (white in the footer), navigation (Konserter, Nyheter, Tävlingar, Filmklipp,
Om oss, Bli medlem, Kontakt), language switch. On narrow screens the navigation wraps
below the logo; no JavaScript menu.
Footer: contact details and social links from `settings`, and below them the sponsors ("Med stöd av") as white logos, or by name when there is no logo (`assets/images/sponsors/README.md` lists the sources).

| Page | Content |
|---|---|
| Hem | A photo across the full width with a short line and the slogan ([0027](decisions/0027-home-page-banner.md)); intro from `pages/home` with a join button and a booking button; the next concert, prominently; up to three more upcoming concerts; two clips side by side, featured ones first; the three latest news items as cards, the same as on the news page; the featured "Sagt om oss" quotes, two at a time in a row that scrolls sideways with previous and next buttons, long ones cut after six lines with a button that shows the whole quote |
| Konserter | Upcoming, soonest first, and a link that subscribes a calendar app to them (an iCalendar feed of every upcoming performance at `/konserter/kalender.ics`, `/en/concerts/calendar.ics`, written by the build); the most recent past years, whole, until at least six concerts show; links to every year |
| Konserter <år> | `/konserter/2019/` (`/en/concerts/2019/`): one year's past concerts, with links to the years either side |
| Concert | Title, every performance date and time with its venue (shown once when they share one), ticket button while upcoming and a URL is set, image, body |
| Nyheter | All news in one grid of cards, newest first: the picture (or the brand tile), date, title and summary ([0032](decisions/0032-clips-and-quotes-on-the-shared-card.md)) |
| News item | Title, date, the competition result if any, image, body, then a gallery of further pictures (each links to the full size); there is no separate photo page ([0025](decisions/0025-no-photo-page.md)) |
| Tävlingar | Every competition result as a vertical timeline, newest first: the year beside the line, a marker per competition (a trophy for a win, a brass medal for a gold rating), then a card with the date, competition and city (linking to its news item), award, place of entrants, points, and the item's summary ([0032](decisions/0032-clips-and-quotes-on-the-shared-card.md)). In the menu, and linked from the news page |
| Filmklipp | `/filmklipp/`: every clip by year, newest first, as a card with a 16:9 thumbnail and a play control (pressing anywhere on the card plays it, [0032](decisions/0032-clips-and-quotes-on-the-shared-card.md)), its title, composer and orchestra, and a link to its news item. A clip plays in the page once pressed. In the menu ([0023](decisions/0023-videos-in-menu-and-play-control.md)) |
| Om oss | Body from `pages/about`; "Möt våra musiker" (`#musiker`), a card per musician with photo, name, instrument and a "Läs presentationen" link; every "Sagt om oss" quote as its own card (the shared card, [0032](decisions/0032-clips-and-quotes-on-the-shared-card.md)), dealt alternately into two columns so they read left to right while each column stacks without gaps, in a full-width panel that scrolls by itself (`#sagt-om-oss`) |
| Musician | `/musiker/<slug>/`: photo, name, instrument and the whole presentation, with a link back to the about page's "Möt våra musiker" (`#musiker`). Not in the menu; highlights Om oss |
| Bli medlem | Body from `pages/join`; contact link |
| Kontakt | Body from `pages/contact`; contact details and social links from `settings`; a Boka oss section (`#boka-oss`) with an email button, which the home page's booking box links to ([0024](decisions/0024-booking-on-contact-page.md)); a Press section (`#press`) with a preview of the group photo and a link to the press folder, shown while `settings` names one |
| 404 | Both languages on one page, with links home |
| Grafisk profil | `/grafisk-profil/`: `docs/ubs-profile.html` as it is, with its logos, for the board and designers. Not in the menu |

The home page opens with the 2018 group photo, to be replaced when there is
a newer one ([0027](decisions/0027-home-page-banner.md)). Link previews use the concert's or news item's
image, otherwise `images/og-default.jpg`: the group photo over a dark band
with the white mark centred, so a square crop keeps it whole, 1200×630.
The name is left out: a preview shows the page title beside it, and at
thumbnail size it would be unreadable.

Every page has a `<title>`, a meta description, and Open Graph tags; the build
writes `sitemap.xml` with both languages. Dates are formatted per language
("30 januari 2027, 19.00" / "30 January 2027, 19:00").

Accessibility target: WCAG 2.1 AA — the profile's contrast rules, semantic
headings, visible focus, `lang` on every page and on Swedish fallbacks.

### Social media icons

Facebook and Instagram show their icons, in the colour of the link around
them: icons only in the footer, the icon beside the account name on the
contact page ([0015](decisions/0015-social-media-icons.md)). The rules are in
the profile's Icons section. The language switch is a globe with the other
language's code (EN / SV).

## Members

There is no member list ([0020](decisions/0020-no-member-list.md)). A select
number of musicians present themselves under "Möt våra musiker": current
members only, each with their consent (photo, instrument, five questions).
Four from 2018 stay; new ones come from members who want one, and a
presentation goes when its member leaves. If a full roster is wanted later,
Orkestra already holds one.

## Forms

Static hosting has no server to receive a form post, so visitors reach the
orchestra through `mailto:` links for contact and booking, and through linked
Google Forms where a form is needed, as for the conductor search. No form
service or serverless function
([0013](decisions/0013-forms-without-a-server.md)).

## Build, test, deploy

- Content errors — a missing field, malformed front matter, a general page
  without English — fail the build with a message naming the file, so an
  editor can fix it from the CI log. The build never crashes on content.
- `gleam test` covers content parsing, the language fallback rules, routing,
  and date formatting.
- GitHub Actions on push to `main`, daily at 02:00 UTC, and on demand: set up
  Erlang and Gleam (`erlef/setup-beam`), test, build, deploy `dist/` with
  `cloudflare/wrangler-action` and the `CLOUDFLARE_API_TOKEN` secret
  (`wrangler.jsonc`). The secret belongs to the `production` environment,
  which only `main` can deploy to
  ([0030](decisions/0030-editors-commit-directly.md)).
- Preview at `website.uppsalablasarsymfoniker.workers.dev` until the
  domain moves.

### Hosting

Cloudflare Workers static assets ([0016](decisions/0016-cloudflare-hosting-now.md)),
which allow real redirects of the old WordPress URLs and custom headers. The
redirects are `assets/_redirects`: every old address from the WordPress
sitemap, 301 to its new page, except former members' profiles, which hold
names and get the not-found page. The build checks the file: each target must
be a page it wrote, and no old address may be a page now.

## Analytics

"Cookie-free" analytics count visits without storing anything in the
visitor's browser and without building a profile of any one visitor. A
small script — or the host itself — records the page, referrer, country, and
device type; visits are counted in aggregate, and IP addresses are not kept.
Because nothing is stored on the device and no personal data is retained,
no cookie banner or consent prompt is needed under GDPR and the ePrivacy
rules, unlike Google Analytics.

What it answers: which pages are read, how many visits a concert page gets,
where visitors come from (Facebook, Google, a newspaper link). What it can't:
follow one person across visits, or count unique visitors exactly.

Cloudflare Web Analytics ([0009](decisions/0009-cloudflare-web-analytics.md)).
The build reads the site token from the `CLOUDFLARE_ANALYTICS_TOKEN`
environment variable (a GitHub Actions variable) and adds the script only
when it is set.

## What the current site has

Surveyed 2026-11-25. Most of this should carry over, after the cleanup in
*Migration*:

- Navigation: Hem, Konserter, Tävlingar, Om oss (with Bilder, Filmklipp),
  Sponsorer, Kontakt, Press, English.
- Home page sections: next concert, upcoming performances, "Möt våra musiker"
  (member Q&A profiles), about, video clips, "Sagt om oss" (quotes from
  adjudicators, conductors, composers).
- Concert archive back to 2015; one page per concert.
- Competition pages: SM 2001, 2002, 2004, 2017, 2018, 2019, 2023; VM 2017;
  EM 2018, 2023, 2024.
- Member list (`/orkestermedlemmar/`) grouped by instrument, last updated 2022.
- Board list (`/styrelse/`), last updated 2022.
- Press page with press releases (2018–2019) and downloadable press photos.
- Video page of YouTube recordings; a photo page.
- English page with testimonials.
- Footer: contact email and phone, postal address, Facebook and Instagram,
  sponsors.
- Conductor-search announcement linking to a Google Form.

Problems to fix in the move:

- Stale content: member and board lists from 2022; the competitions page says
  the EM 2020 trip is upcoming; the photo page holds one 2018 gallery.
- "Kontakt" and "Sponsorer" are anchor links to the footer, not pages.
- A broken `/undefined` link on the home page.
- Leftover pages: membership login and registration (2018), `test`,
  `hem-2`, `hem-experiment`.

## Core content

Milestone 1 uses real content from the current site, not placeholders:

| Content | Source | Notes |
|---|---|---|
| Home intro | "Om oss" section on the home page | |
| About | "Om oss" section, competitions intro, conductor | Updated where stale (EM 2020 "upcoming") |
| Join | Rehearsal facts from the conductor-search text (Mondays in Uppsala, members travel from Västerås and Stockholm) | The current site has no join page: new text, for the board to review |
| Booking | — | No source: new text, for the board to review |
| Contact | Footer: email, phone, postal address, Facebook, Instagram | Board to confirm phone and postal address — they belong to individual board members |
| Concerts | Every concert from 2025 onward, with images | Older ones follow with the full migration |
| News | Conductor search; latest from the news archive (SM 2023) | |
| Members | The four 2018 presentations of current members | No member list ([0020](decisions/0020-no-member-list.md)); the 2022 list is dropped |

English text for the general pages is translated from the Swedish, since the
current English page covers only a fraction of it. Machine-drafted text is
listed in the pull request or commit so the board can review it.

## Migration

The inventory of the current site is in
[migration/inventory.md](migration/inventory.md): every page and post with a
keep / rework / drop proposal, its new home, and its redirect. In short:
concerts from 2015 move to `content/concerts/`; each competition becomes one
news item, back to SM 2001, listed together on `/tavlingar/`; the 2018 member
profiles, the 2022 member and board lists, and the leftover pages are dropped.
The intent is to clean up rather than carry everything over.

Then:

1. Export the kept content from WordPress (WP export XML, or scrape
   with Playwright) into Markdown files in the content model above.
2. Download images, press photos, and posters into the repo.
3. Redirect every old URL to its new page (`assets/_redirects`, see
   *Hosting*).
4. Switch DNS for uppsalablasarsymfoniker.se and `ubs.nu` (domain at One.com)
   once the new site is live.

## Graphical profile

`docs/ubs-profile.html` is copied from Orkestra and is the source of truth for
color, typography, logo, and spacing. The `ubs-brand` and `tailwind` skills in
`.claude/skills/` apply it to this repository.

The profile is written for an app UI, and a public site needs more of it
(the home page's Display size, for one). Extend the profile first, then the
code.

## Milestones

Progress on each is tracked in the GitHub milestone of the same name.

1. **Core pages** — the Gleam build, content loading, the general pages,
   concerts, news, 404, sitemap, and the deploy to the preview URL,
   with the content from *Core content*.
2. **CMS** — Sveltia at `/admin` with the five collections; "Sign in with
   GitHub" via the Worker; Cloudflare Web Analytics token.
3. **Migration** — inventory, select, and migrate content; members give
   consent.
4. **Launch** — redirects, DNS switch, retire WordPress.
5. **Later** — remaining collections; Orkestra integration for members and/or
   concerts.
