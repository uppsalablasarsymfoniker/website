# Inventory: concert posts

Crawled 2026-12-03 from `/wp-sitemap-posts-post-1.xml` (140 posts in total) and
each post page. This slice covers the 62 posts that announce or archive a
concert or public performance, plus ticket and date notices about them. They
span **March 2015 to January 2027** (the event dates; WordPress publish dates
are unreliable because the 2015–2017 posts were re-imported in December 2017).
Category `genomforda-konserter` holds 50 of them; only Januarikalaset 2027 is
still in `kommande-konserter`. No post has an English translation, except one
2019 concert written twice (Swedish and English as separate posts). No concert
post embeds a video; the only embed in this slice is the 2020 distance-project
YouTube video.

Counts after grouping:

- **37 distinct concerts/events** (some posts are duplicates or extra performances).
- **8 already migrated** to `content/concerts/` (2025 onward).
- **Keep: 21** new concert files, of which **7 rework** (thin or broken text).
- **Fold into competitions: 7** competition performances (SM 2018, 2019, 2023;
  EM 2018, 2023, 2024; the duplicate EM 2018 post), for the planned
  `competitions` collection.
- **Drop: 14** posts (ticket/date notices, placeholders, duplicates, a cancelled
  festival, a brass-quintet appearance, two repertoire stubs).

Venue names below use the same wording as the migrated files
(`Uppsala Konsert & Kongress`, `Universitetsaulan`, `Uppsala Missionskyrka`).

## Table

All paths are under `https://www.uppsalablasarsymfoniker.se`. "Date" is the
first performance date and time. "Img" = the post has a featured image (listed
under *Assets*).

### Already migrated (2025–2027)

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/januarikalaset-1a-februari-2025-kl-1900-i-universitetsaulan-uppsala/` | Januarikalaset | 2025-02-01 19:00, Universitetsaulan | concert, img | keep (done) | `content/concerts/2025-02-01-januarikalaset.sv.md` | Exists. |
| `/jubileumskonsert-uppsala-blasarsymfoniker-25-ar-17e-maj-2025-kl-1500-pa-ukk-uppsala/` | Jubileumskonsert – UBS 25 år | 2025-05-17 15:00, UKK | concert, img | keep (done) | `content/concerts/2025-05-17-jubileumskonsert.sv.md` | Exists. |
| `/januarikalaset-2026/` | Januarikalaset 2026 | 2026-01-31 19:00, Universitetsaulan | concert, img | keep (done) | `content/concerts/2026-01-31-januarikalaset.sv.md` | Exists. |
| `/varkonsert-med-allmanna-sangen/` | Vårkonsert med Allmänna Sången | 2026-05-09 15:00, Universitetsaulan | concert, img | keep (done) | `content/concerts/2026-05-09-varkonsert-allmanna-sangen.sv.md` | Exists. |
| `/soul-music-party-en-hyllning-till-stevie-wonder-13-juni-2026-1900-ukk/` | Soul Music Party – en hyllning till Stevie Wonder | 2026-06-13 19:00, UKK | concert, img | keep (done) | `content/concerts/2026-06-13-soul-music-party.sv.md` | Exists. |
| `/gemensam-konsert-med-banda-municipal-la-valenciana-29-augusti-2026-15-00-vaksala-torg/` | Gemensam konsert med Banda La Valenciana | 2026-08-29 15:00, Uppsala Missionskyrka (moved from Vaksala torg) | concert, img | keep (done) | `content/concerts/2026-08-29-banda-la-valenciana.sv.md` | Exists. **The migrated file's title ends in " test"**; fix it. |
| `/oppen-repetition-12-november-2026-20-00-brantingsskolans-aula/` | Öppen repetition | 2026-11-12 20:00, Brantingsskolans aula | open rehearsal, img | keep (done) | `content/concerts/2026-11-12-oppen-repetition.sv.md` | Exists. |
| `/januarikalaset-30-januari-2027-19-00-ukk/` | Januarikalaset (15:00 and 19:00) | 2027-01-30, UKK | concert, img | keep (done) | `content/concerts/2027-01-30-januarikalaset.sv.md` (+ `.en.md`) | Exists; still in WP "kommande". |

### To migrate: 2015–2024 concerts

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/carmina-burana/` | Carmina Burana | 2015-03-14 18:00, Idrottshuset Enköping | concert, img, PDF | rework | `content/concerts/2015-03-14-carmina-burana.sv.md` | **Body is a copy-paste of the 2017 Zetterlund post**; only the closing line (date, venue, soloists, guest conductor) and a programme-note PDF are about Carmina Burana. Needs a new short body. Links to old `ubs.nu/concerts_carmina_2015.php`. |
| `/blasarfest-25-oktober-2015-kl-18-00-pa-uppsala-konsert-kongress-sal-b/` | Blåsarfest | 2015-10-25 18:00, UKK sal B | concert, img | keep | `content/concerts/2015-10-25-blasarfest.sv.md` | Orchestra billed under its former name Uppsala Blåsarsinfonietta; tuba and woodwind soloists from Arméns musikkår. Inline conductor photo. |
| `/passion-17-januari-2016-kl-18-00-i-missionskyrkan/` | Passion | 2016-01-17 18:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2016-01-17-passion.sv.md` | Piazzolla with soloist Anders Paulsson; former orchestra name. |
| `/some-other-time-10-april-2016-kl-18-00-i-missionskyrkan/` | Some Other Time | 2016-04-10 18:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2016-04-10-some-other-time.sv.md` | Swedish premiere with Nils Landgren, Margareta Bengtson, Trio X. |
| `/nationaldagsfirande-6-juni-2016-kl-13-30-i-parksnackan-uppsala/` | Nationaldagsfirande | 2016-06-06 13:30, Parksnäckan, Uppsala | public event, img | keep | `content/concerts/2016-06-06-nationaldagsfirande.sv.md` | Uppsala kommun's national day, with Gottsunda Soul Children and Amanda Sedgwick. |
| `/sensommarkonsert-20-augusti-2016-kl-16-00-i-nannaskolans-aula-uppsala/` | Sensommarkonsert | 2016-08-20 16:00, Nannaskolans aula | concert, img | keep | `content/concerts/2016-08-20-sensommarkonsert.sv.md` | With Sveriges Militärmusikers Förening; full programme listed. |
| `/uppsala-blasarsymfoniker-moter-annamia-larsson-23-oktober-2016-kl-18-00-i-missionskyrkan-uppsala/` | UBS möter Annamia Larsson | 2016-10-23 18:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2016-10-23-annamia-larsson.sv.md` | Horn soloist; Strauss, Sibelius, Respighi. |
| `/favoritsanger-fran-pippi-emil-madicken-m-fl-12-februari-2017-kl-16-00-i-missionskyrkan-uppsala/` | Favoritsånger från Pippi, Emil, Madicken m.fl. | 2017-02-12 16:00, Uppsala Missionskyrka | family concert, img | keep | `content/concerts/2017-02-12-favoritsanger-astrid-lindgren.sv.md` | With Uppsala Musikklasser. Body repeats its first paragraph (fix). Featured image file is named `peterochvargen` (check it fits). |
| `/varkonsert-14-maj-2017-kl-18-00-pa-uppsala-konsert-kongress-sal-b/` | Vårkonsert "Departure" | 2017-05-14 18:00, UKK sal B | concert, img | keep | `content/concerts/2017-05-14-departure.sv.md` | Road to WMC 2017. |
| `/803-2/` | Monica Zetterlund 80 år | 2017-11-26 18:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2017-11-26-monica-zetterlund-80-ar.sv.md` | With Rigmor Gustafsson and Trio X; full programme. Old slug is a WP accident (`803-2`). |
| `/moderna-klassiker/` | Moderna klassiker | 2018-02-04 18:00, Korskyrkan | concert, img | keep | `content/concerts/2018-02-04-moderna-klassiker.sv.md` | Includes a premiere of a march by an orchestra member (do not name in public files without consent). Tickster link dead. |
| `/the-road-to-the-europeans-22a-april-2018-kl-1800-i-missionskyrkan/` | The road to the Europeans | 2018-04-22 18:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2018-04-22-the-road-to-the-europeans.sv.md` | EM 2018 programme. |
| `/genrep-infor-em-i-bryssel-21a-maj-2018-kl-1930-i-nannaskolans-aula/` | Genrep inför EM i Bryssel | 2018-05-21 19:30, Nannaskolans aula | open rehearsal, img | keep | `content/concerts/2018-05-21-genrep-infor-em.sv.md` | Free; same form as the 2026 open rehearsal. Names a member as presenter (omit). |
| `/kvallskonsert-14e-september-2018-kl-2130-domkyrkan-linkoping/` | Kvällskonsert | 2018-09-14 21:30, Linköpings domkyrka | concert, img | keep | `content/concerts/2018-09-14-kvallskonsert-linkopings-domkyrka.sv.md` | Part of Svensk Blåsmusikfestival; Grainger programme. Photo credit to a named photographer in the body. |
| `/the-hiphop-symphony-27e-oktober-2018-gottsundateatern-uppsala/` | The Hiphop Symphony | 2018-10-27 18:00, Gottsundateatern | stage show, img | keep (merge) | `content/concerts/2018-10-27-the-hiphop-symphony.sv.md` | **One file, three performances**: 27 Oct 18:00, 28 Oct 13:00, 28 Oct 18:00. With Uppsala Loves Hiphop dancers. Named a top integration project by Kungl. Musikaliska Akademien. |
| `/the-hiphop-symphony-28e-oktober-2018-kl-1300-pa-gottsundateatern-uppsala/` | The Hiphop Symphony | 2018-10-28 13:00 | performance | drop (merged) | → `2018-10-27-the-hiphop-symphony` | Same text as 27 Oct post. |
| `/the-hiphop-symphony-28e-oktober-2018-kl-1800-pa-gottsundateatern-uppsala/` | The Hiphop Symphony | 2018-10-28 18:00 | performance | drop (merged) | → `2018-10-27-the-hiphop-symphony` | Same text. |
| `/the-hiphop-symphony-27-28e-oktober-2018-gottsundateatern-uppsala/` | The Hiphop Symphony, 27–28 okt 2018 | 2018 (early announcement) | announcement | drop (merged) | → `2018-10-27-the-hiphop-symphony` | Uncategorized pre-announcement quoting a region press release; has an Uppsala Loves Hiphop logo image. |
| `/julkonsert-26e-december-2018-slottskyrkan-stockholm/` | Musikgudstjänst | 2018-12-26 (time TBD), Slottskyrkan, Stockholm | service, img | rework | `content/concerts/2018-12-26-musikgudstjanst-slottskyrkan.sv.md` | Body never updated after the event ("Program presenteras senare"); soloists Jeanette Köhn and Olle Hermansen; Swedish premiere of Jan Van der Roost's "I shall love but thee". Needs time and a past-tense body. |
| `/the-hiphop-symphony-23e-mars-2019-kl-1900-pa-stadsteatern-uppsala/` | The Hiphop Symphony | 2019-03-23 19:00, Uppsala stadsteater | stage show, img | keep | `content/concerts/2019-03-23-the-hiphop-symphony.sv.md` | Separate venue, so its own file. |
| `/varkonsert-19e-maj-2019-missionskyrkan-uppsala/` | Orientexpressen | 2019-05-19 18:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2019-05-19-orientexpressen.sv.md` | Jacke Sjödin presents, Jeanette Köhn soprano. Links to its English twin. |
| `/the-orient-express-may-19-2019-at-1800-missionskyrkan-uppsala/` | The Orient Express | 2019-05-19 | concert (English) | keep | `content/concerts/2019-05-19-orientexpressen.en.md` | The only English concert post; becomes the English translation of the row above. |
| `/konsert-13e-juni-2019-regementsparken-gavle/` | Konsert, Regementsparken | 2019-06-13 (time TBD), Regementsparken, Gävle | outdoor concert, img | rework | `content/concerts/2019-06-13-regementsparken-gavle.sv.md` | Placeholder that never got details ("Mer information kommer snart"). Keep only if the board can supply time/programme; else drop. Image is a third-party photo of the pavilion (credit to a building firm's site). |
| `/hostkonsert-24e-november-2019-kl-1800-missionskyrkan-uppsala/` | Japanska rytmer | 2019-11-23 16:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2019-11-23-japanska-rytmer.sv.md` | Slug says 24 Nov 18:00; moved to 23 Nov 16:00. Two percussion soloists, one an orchestra member (omit name unless consented). Full programme. |
| `/seamounts-21a-november-2021-kl-1600-cik-knivsta/` | Seamounts | 2021-11-21 16:00, CIK, Knivsta | concert, img | keep | `content/concerts/2021-11-21-seamounts.sv.md` | Premiere of Andrea Tarrodi's *Seamounts*; soloists are orchestra members (omit names unless consented). Image is a 2018 orchestra photo. |
| `/konsert-med-od-9e-april-2022-kl-1500-berwaldhallen-stockholm/` | Vårkonsert med OD | 2022-04-09 15:00, Berwaldhallen, Stockholm | concert, img | keep | `content/concerts/2022-04-09-varkonsert-orphei-drangar.sv.md` | Same body as the Uppsala post. One venue per file in the content model, so two files (or one file with a venue note: see questions). |
| `/konsert-med-od-10e-april-2022-kl-1500-ukk-sal-a-uppsala/` | Vårkonsert med OD | 2022-04-10 15:00, UKK sal A | concert, img | keep | `content/concerts/2022-04-10-varkonsert-orphei-drangar.sv.md` | Sponsor logos inline (Uppsala kommun, Kulturens, Världsklass Uppsala). |
| `/hemvarnets-musikkar-uppsala-8e-maj-2022-kl-1400-ukk-sal-b-uppsala/` | Vårkonsert med Hemvärnets musikkår Uppsala | 2022-05-08 14:00, UKK sal B | concert, img | keep | `content/concerts/2022-05-08-hemvarnets-musikkar.sv.md` | |
| `/galakonsert-med-linkopings-studentsangare-17e-september-2022-konsert-och-kongress-linkoping/` | Galakonsert med Linköpings Studentsångare | 2022-09-17 19:00, Crusellhallen, Linköping | concert, img | rework | `content/concerts/2022-09-17-galakonsert-linkopings-studentsangare.sv.md` | No body text, only the details block. Image is the choir's logo (prefer a different image or none). |
| `/jubileumskonsert-hugo-alfven-150-ar-15e-oktober-2022-kl-1500-universitetsaulan-uppsala/` | Jubileumskonsert: Hugo Alfvén 150 år | 2022-10-15 15:00, Universitetsaulan | concert, img | keep | `content/concerts/2022-10-15-hugo-alfven-150-ar.sv.md` | UBS one of seven university ensembles. Image is a 1937 Alfvén photo (check licence). |
| `/malena-ernman-martin-frost-nils-landgren-magnus-lindgren-21a-maj-2023-konsert-och-kongress-uppsala/` | Years of Sound | 2023-05-21 19:30, UKK | concert, img | keep | `content/concerts/2023-05-21-years-of-sound.sv.md` | Malena Ernman, Martin Fröst, Nils Landgren, Magnus Lindgren. Body has Wikimedia photo credits; poster is UBS-made. |
| `/concerto-for-three-trombones-and-orchestra-2a-september-2023-konsert-och-kongress-uppsala/` | Three Mute Tenors | 2023-09-02 19:00, UKK | concert, img | keep | `content/concerts/2023-09-02-three-mute-tenors.sv.md` | Premiere of Per Egland's work with Lindberg, Alessi, Bousfield. Quotes the then-chair by name (keep quote, check consent). Sponsor logos inline. |
| `/pa-vag-till-europamasterskapet-i-oslo-uppsala-missionskyrka-uppsala/` | På väg till Europamästerskapet i Oslo | 2024-03-23 16:00, Uppsala Missionskyrka | concert, img | keep | `content/concerts/2024-03-23-pa-vag-till-em-i-oslo.sv.md` | Programme block empty. |
| `/the-hiphop-symphony-19e-oktober-2024-kl-2100-pa-ukk-uppsala/` | The Hiphop Symphony | 2024-10-19 21:00, UKK | concert, img | keep | `content/concerts/2024-10-19-the-hiphop-symphony.sv.md` | Part of Jam and Juice Dance Festival. |

### Competition performances (fold into the planned `competitions` collection)

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/european-championships-for-wind-orchestras-26e-maj-2018-kl-1345-i-bozar-bryssel/` | European Championships for Wind Orchestras | 2018-05-26 14:45, Bozar, Brussels | competition, img | rework | competitions entry EM 2018 (with `/em-2018/`) | Slug says 13:45, body 14:45. Programme listed. Image credit "Jerome Latteur" (check licence). |
| `/european-championships-for-wind-orchestras/` | European Championships … (draft-like duplicate) | 2018-05-26 | duplicate | drop | → EM 2018 | Uncategorized, near-empty. |
| `/sm-i-blasmusik-15e-september-2018-crusellhallen-linkoping/` | SM i blåsmusik | 2018-09-15 10:15, Crusellhallen, Linköping | competition, img | rework | competitions entry SM 2018 (with `/sm-2018/`) | Programme listed. |
| `/sm-i-blasmusik-september-2019-crusellhallen-linkoping/` | SM i blåsmusik | 2019-09-14, Crusellhallen | competition, img | rework | competitions entry SM 2019 (with `/sm-2019/`) | Time never filled in. |
| `/ecwo-em-i-blasmusik-6-7e-maj-2023-megacite-amiens-frankrike/` | EM i blåsmusik (ECWO) | 2023-05-06/07, Mégacité, Amiens | competition, img | rework | competitions entry EM 2023 (with `/em-2023/`) | "Program annonseras efter tävlingen", never updated. Wikimedia image. |
| `/sm-i-blasmusik-16e-september-2023-kl-1400-crusellhallen-linkoping/` | SM i blåsmusik | 2023-09-16 14:00, Crusellhallen | competition, img | rework | competitions entry SM 2023 (with `/sm-2023/`) | Conducted by Markus Jonsson (not Leif Karlsson). Reuses the 2018 SM image. |
| `/em-i-blasmusik-ecwo-25e-maj-2024-oslo-konserthus-oslo-norge/` | EM i blåsmusik (ECWO) | 2024-05-25, Oslo Konserthus | competition, img | rework | competitions entry EM 2024 (with `/em-2024/`) | Same "annonseras efter tävlingen" text. Image from oslokonserthus.no (third party). |

Until the `competitions` collection exists, these could be kept as ordinary
concerts (`content/concerts/<date>-sm-i-blasmusik.sv.md` etc.) so that the
archive is complete; see *Open questions*.

### Notices, duplicates, placeholders (drop)

| Old URL (path only) | Title | Date | Type | Proposal | New home | Note |
|---|---|---|---|---|---|---|
| `/biljetter-till-varkonserterna-med-orphei-drangar/` | Biljetter till vårkonserter med Orphei Drängar | Mar 2022 | ticket notice | drop | — | Links already on the two concert posts. |
| `/biljetter-till-years-of-sound/` | Biljetter till Years Of Sound | Nov 2022 | ticket notice | drop | — | Ticket URL goes into the concert's `ticket_url`. |
| `/biljetter-till-konserten-pa-vag-till-europamasterskapet-i-oslo/` | Biljetter till konserten "På väg till EM i Oslo" | Feb 2024 | ticket notice | drop | — | Same Tickster link as the concert. |
| `/datum-och-tid-for-hostkonserten/` | Datum och tid för höstkonserten | Oct 2019 | date-change notice | drop | — | Date change folded into `2019-11-23-japanska-rytmer`. |
| `/jam-and-juice-dance-festival-2024/` | Jam and Juice Dance festival 2024 | Oct 2024 | notice | drop | — | Folded into `2024-10-19-the-hiphop-symphony`. |
| `/massingskvintett-medverkar-vid-kulturveckan-i-rasbo/` | Mässingskvintett medverkar vid Rasbo kulturvecka | Jun 2019 | notice | drop | — | Small ensemble, not an orchestra concert. |
| `/rasbo-kulturvecka-10e-augusti-2019-kl-1200-gammelgarden-gavsta/` | Rasbo kulturvecka | 2019-08-10 12:00, Gammelgården, Gåvsta | brass-quintet appearance, img | drop | — | A quintet from the orchestra; optional keep if the board wants small-ensemble gigs in the archive. |
| `/uppsala-blasmusikfestival-4e-april-2020-kl-1100-2000-ukk-uppsala/` | Uppsala Blåsmusikfestival, INSTÄLLT | 2020-04-04, UKK | cancelled festival, img | drop | — | Cancelled (pandemic). Full day schedule of other bands. Could become a line in the about page's history. |
| `/uppsala-blasmusikfestival-stalls-in/` | Uppsala Blåsmusikfestival ställs in | Mar 2020 | notice | drop | — | |
| `/information-om-nasta-konsert-kommer-inom-kort/` | Information om nästa konsert kommer inom kort | (2022) | placeholder | drop | — | Empty placeholder. |
| `/mutations-bart-picqueur/` | Mutations (Bart Picqueur) | 2018 | repertoire stub | drop | — | Category `repertoar`; only tags. Belongs with EM 2018 if anywhere. |
| `/symphony-no-8-the-mountains-of-mallorca-sats-6-mont-ferrutx-derek-bourgeois/` | Symphony No 8 … Mont Ferrutx | 2018 | repertoire stub | drop | — | Same. |
| `/distansprojekt/` | Distansprojekt | May 2020 | news with video | rework (news slice) | `content/news/2020-05-01-distansprojekt.sv.md`, or the video page | Not a concert; listed here because it sits beside the concert notices. Only video in this slice: YouTube `Hr439A50-gQ` ("Bruremarsj", remote recording; edited by a member). Video embedding is issue #12. |

## Redirects

Every kept post 301s to its new concert page; every dropped one to the most
sensible parent. Slugs follow the file names above (`/konserter/<slug>/` where
the slug is the file name without `.sv.md`, as the current build does).

| Old path | 301 to |
|---|---|
| `/januarikalaset-1a-februari-2025-kl-1900-i-universitetsaulan-uppsala/` | `/konserter/2025-02-01-januarikalaset/` |
| `/jubileumskonsert-uppsala-blasarsymfoniker-25-ar-17e-maj-2025-kl-1500-pa-ukk-uppsala/` | `/konserter/2025-05-17-jubileumskonsert/` |
| `/januarikalaset-2026/` | `/konserter/2026-01-31-januarikalaset/` |
| `/varkonsert-med-allmanna-sangen/` | `/konserter/2026-05-09-varkonsert-allmanna-sangen/` |
| `/soul-music-party-en-hyllning-till-stevie-wonder-13-juni-2026-1900-ukk/` | `/konserter/2026-06-13-soul-music-party/` |
| `/gemensam-konsert-med-banda-municipal-la-valenciana-29-augusti-2026-15-00-vaksala-torg/` | `/konserter/2026-08-29-banda-la-valenciana/` |
| `/oppen-repetition-12-november-2026-20-00-brantingsskolans-aula/` | `/konserter/2026-11-12-oppen-repetition/` |
| `/januarikalaset-30-januari-2027-19-00-ukk/` | `/konserter/2027-01-30-januarikalaset/` |
| `/carmina-burana/` | `/konserter/2015-03-14-carmina-burana/` |
| `/blasarfest-25-oktober-2015-kl-18-00-pa-uppsala-konsert-kongress-sal-b/` | `/konserter/2015-10-25-blasarfest/` |
| `/passion-17-januari-2016-kl-18-00-i-missionskyrkan/` | `/konserter/2016-01-17-passion/` |
| `/some-other-time-10-april-2016-kl-18-00-i-missionskyrkan/` | `/konserter/2016-04-10-some-other-time/` |
| `/nationaldagsfirande-6-juni-2016-kl-13-30-i-parksnackan-uppsala/` | `/konserter/2016-06-06-nationaldagsfirande/` |
| `/sensommarkonsert-20-augusti-2016-kl-16-00-i-nannaskolans-aula-uppsala/` | `/konserter/2016-08-20-sensommarkonsert/` |
| `/uppsala-blasarsymfoniker-moter-annamia-larsson-23-oktober-2016-kl-18-00-i-missionskyrkan-uppsala/` | `/konserter/2016-10-23-annamia-larsson/` |
| `/favoritsanger-fran-pippi-emil-madicken-m-fl-12-februari-2017-kl-16-00-i-missionskyrkan-uppsala/` | `/konserter/2017-02-12-favoritsanger-astrid-lindgren/` |
| `/varkonsert-14-maj-2017-kl-18-00-pa-uppsala-konsert-kongress-sal-b/` | `/konserter/2017-05-14-departure/` |
| `/803-2/` | `/konserter/2017-11-26-monica-zetterlund-80-ar/` |
| `/moderna-klassiker/` | `/konserter/2018-02-04-moderna-klassiker/` |
| `/the-road-to-the-europeans-22a-april-2018-kl-1800-i-missionskyrkan/` | `/konserter/2018-04-22-the-road-to-the-europeans/` |
| `/genrep-infor-em-i-bryssel-21a-maj-2018-kl-1930-i-nannaskolans-aula/` | `/konserter/2018-05-21-genrep-infor-em/` |
| `/kvallskonsert-14e-september-2018-kl-2130-domkyrkan-linkoping/` | `/konserter/2018-09-14-kvallskonsert-linkopings-domkyrka/` |
| `/the-hiphop-symphony-27e-oktober-2018-gottsundateatern-uppsala/` | `/konserter/2018-10-27-the-hiphop-symphony/` |
| `/the-hiphop-symphony-28e-oktober-2018-kl-1300-pa-gottsundateatern-uppsala/` | `/konserter/2018-10-27-the-hiphop-symphony/` |
| `/the-hiphop-symphony-28e-oktober-2018-kl-1800-pa-gottsundateatern-uppsala/` | `/konserter/2018-10-27-the-hiphop-symphony/` |
| `/the-hiphop-symphony-27-28e-oktober-2018-gottsundateatern-uppsala/` | `/konserter/2018-10-27-the-hiphop-symphony/` |
| `/julkonsert-26e-december-2018-slottskyrkan-stockholm/` | `/konserter/2018-12-26-musikgudstjanst-slottskyrkan/` |
| `/the-hiphop-symphony-23e-mars-2019-kl-1900-pa-stadsteatern-uppsala/` | `/konserter/2019-03-23-the-hiphop-symphony/` |
| `/varkonsert-19e-maj-2019-missionskyrkan-uppsala/` | `/konserter/2019-05-19-orientexpressen/` |
| `/the-orient-express-may-19-2019-at-1800-missionskyrkan-uppsala/` | `/en/concerts/2019-05-19-orientexpressen/` |
| `/konsert-13e-juni-2019-regementsparken-gavle/` | `/konserter/2019-06-13-regementsparken-gavle/` (or `/konserter/` if dropped) |
| `/hostkonsert-24e-november-2019-kl-1800-missionskyrkan-uppsala/` | `/konserter/2019-11-23-japanska-rytmer/` |
| `/datum-och-tid-for-hostkonserten/` | `/konserter/2019-11-23-japanska-rytmer/` |
| `/seamounts-21a-november-2021-kl-1600-cik-knivsta/` | `/konserter/2021-11-21-seamounts/` |
| `/konsert-med-od-9e-april-2022-kl-1500-berwaldhallen-stockholm/` | `/konserter/2022-04-09-varkonsert-orphei-drangar/` |
| `/konsert-med-od-10e-april-2022-kl-1500-ukk-sal-a-uppsala/` | `/konserter/2022-04-10-varkonsert-orphei-drangar/` |
| `/biljetter-till-varkonserterna-med-orphei-drangar/` | `/konserter/2022-04-10-varkonsert-orphei-drangar/` |
| `/hemvarnets-musikkar-uppsala-8e-maj-2022-kl-1400-ukk-sal-b-uppsala/` | `/konserter/2022-05-08-hemvarnets-musikkar/` |
| `/galakonsert-med-linkopings-studentsangare-17e-september-2022-konsert-och-kongress-linkoping/` | `/konserter/2022-09-17-galakonsert-linkopings-studentsangare/` |
| `/jubileumskonsert-hugo-alfven-150-ar-15e-oktober-2022-kl-1500-universitetsaulan-uppsala/` | `/konserter/2022-10-15-hugo-alfven-150-ar/` |
| `/malena-ernman-martin-frost-nils-landgren-magnus-lindgren-21a-maj-2023-konsert-och-kongress-uppsala/` | `/konserter/2023-05-21-years-of-sound/` |
| `/biljetter-till-years-of-sound/` | `/konserter/2023-05-21-years-of-sound/` |
| `/concerto-for-three-trombones-and-orchestra-2a-september-2023-konsert-och-kongress-uppsala/` | `/konserter/2023-09-02-three-mute-tenors/` |
| `/pa-vag-till-europamasterskapet-i-oslo-uppsala-missionskyrka-uppsala/` | `/konserter/2024-03-23-pa-vag-till-em-i-oslo/` |
| `/biljetter-till-konserten-pa-vag-till-europamasterskapet-i-oslo/` | `/konserter/2024-03-23-pa-vag-till-em-i-oslo/` |
| `/the-hiphop-symphony-19e-oktober-2024-kl-2100-pa-ukk-uppsala/` | `/konserter/2024-10-19-the-hiphop-symphony/` |
| `/jam-and-juice-dance-festival-2024/` | `/konserter/2024-10-19-the-hiphop-symphony/` |
| `/european-championships-for-wind-orchestras-26e-maj-2018-kl-1345-i-bozar-bryssel/`, `/european-championships-for-wind-orchestras/`, `/mutations-bart-picqueur/`, `/symphony-no-8-the-mountains-of-mallorca-sats-6-mont-ferrutx-derek-bourgeois/` | EM 2018 competition page (wherever `/em-2018/` lands; `/konserter/` until then) |
| `/sm-i-blasmusik-15e-september-2018-crusellhallen-linkoping/` | SM 2018 competition page (`/sm-2018/`'s new home) |
| `/sm-i-blasmusik-september-2019-crusellhallen-linkoping/` | SM 2019 competition page |
| `/ecwo-em-i-blasmusik-6-7e-maj-2023-megacite-amiens-frankrike/` | EM 2023 competition page |
| `/sm-i-blasmusik-16e-september-2023-kl-1400-crusellhallen-linkoping/` | SM 2023 competition page |
| `/em-i-blasmusik-ecwo-25e-maj-2024-oslo-konserthus-oslo-norge/` | EM 2024 competition page |
| `/massingskvintett-medverkar-vid-kulturveckan-i-rasbo/`, `/rasbo-kulturvecka-10e-augusti-2019-kl-1200-gammelgarden-gavsta/`, `/uppsala-blasmusikfestival-4e-april-2020-kl-1100-2000-ukk-uppsala/`, `/uppsala-blasmusikfestival-stalls-in/`, `/information-om-nasta-konsert-kommer-inom-kort/` | `/konserter/` |
| `/distansprojekt/` | its news item if kept, else `/nyheter/` |
| `/category/kommande-konserter/`, `/category/genomforda-konserter/`, `/category/forhandsinformation/` | `/konserter/` |
| `/category/repertoar/` | `/konserter/` |
| `/category/nyhetsarkiv/` | `/nyheter/` |

## Assets

Featured images (full size; the posts show `-400x250` etc. crops). All return
200. Prefix `https://www.uppsalablasarsymfoniker.se`.

| Image | Concert |
|---|---|
| `/wp-content/uploads/2015/03/camina-burana.jpg` (also `/2017/12/camina-burana-full.jpg`) | 2015-03-14 Carmina Burana |
| `/wp-content/uploads/2017/12/blasarfest.jpg` | 2015-10-25 Blåsarfest |
| `/wp-content/uploads/2017/12/passion.png` | 2016-01-17 Passion |
| `/wp-content/uploads/2017/12/some-other-time.jpg` | 2016-04-10 Some Other Time |
| `/wp-content/uploads/2016/06/nationaldagsfirande.jpg` | 2016-06-06 Nationaldagsfirande |
| `/wp-content/uploads/2017/08/sensommarkonsert.jpg` | 2016-08-20 Sensommarkonsert |
| `/wp-content/uploads/2016/10/annamia.jpg` | 2016-10-23 Annamia Larsson |
| `/wp-content/uploads/2017/02/peterochvargen.jpg` | 2017-02-12 Favoritsånger |
| `/wp-content/uploads/2017/05/departure.jpg` | 2017-05-14 Departure |
| `/wp-content/uploads/2017/11/rigmor-gustafsson.jpg` | 2017-11-26 Monica Zetterlund 80 år |
| `/wp-content/uploads/2018/01/IMG_1949-e1515964929305.jpg` | 2018-02-04 Moderna klassiker |
| `/wp-content/uploads/2018/02/varkonsert-2018.jpg` | 2018-04-22 The road to the Europeans |
| `/wp-content/uploads/2018/05/UBS-Genrep-bakgrund-blur.jpg` | 2018-05-21 Genrep |
| `/wp-content/uploads/2018/05/c-Jerome-Latteur-1.jpg` | EM 2018 Brussels (third-party photo) |
| `/wp-content/uploads/2018/05/sm_2018.jpg` | SM 2018, 2019, 2023 |
| `/wp-content/uploads/2018/08/domkyrkanute-1.jpg` | 2018-09-14 Kvällskonsert (credited photo) |
| `/wp-content/uploads/2018/08/hiphop_pr_officiell_1100x771.jpg` | Hiphop Symphony 2018, 2019, 2024 |
| `/wp-content/uploads/2018/05/Uppsala_Loves_Hiphop_450px_webb.jpg` | Hiphop Symphony 2018 (partner logo) |
| `/wp-content/uploads/2018/08/MG_9073.jpg` | 2018-12-26 Musikgudstjänst (orchestra photo) |
| `/wp-content/uploads/2018/08/varkonsert_2019_2.png` | 2019-05-19 Orientexpressen (poster) |
| `/wp-content/uploads/2019/01/Paviljong822.jpg` | 2019-06-13 Gävle (third-party) |
| `/wp-content/uploads/2018/08/MG_5868.jpg` | 2019-08-10 Rasbo (orchestra photo; reuse elsewhere) |
| `/wp-content/uploads/2019/03/hostkonsert_2019.jpg` | 2019-11-23 Japanska rytmer |
| `/wp-content/uploads/2018/05/ubs-nanna-2018.jpg` | 2021-11-21 Seamounts; 2020 festival (orchestra photo) |
| `/wp-content/uploads/2022/02/od-rund-1300.jpg` | 2022-04-09/10 Vårkonsert med OD |
| `/wp-content/uploads/2022/04/hmvk-uppsala.jpeg` | 2022-05-08 Hemvärnets musikkår |
| `/wp-content/uploads/2022/08/Logo_web.png` | 2022-09-17 Galakonsert (choir logo) |
| `/wp-content/uploads/2022/09/Hugo_Alfvén_Kungsträdgården_1937.jpeg` | 2022-10-15 Alfvén 150 |
| `/wp-content/uploads/2022/09/2048px-0_Amiens_-_Place_du_Don_-_Cathédrale_1.jpeg` | EM 2023 Amiens (Wikimedia) |
| `/wp-content/uploads/2022/09/ubs-21-maj-2023.png` | 2023-05-21 Years of Sound (poster) |
| `/wp-content/uploads/2022/10/Three_Mute_Tenors_Tickster.jpg` | 2023-09-02 Three Mute Tenors |
| `/wp-content/uploads/2023/09/oslo_konserthus.jpeg` | EM 2024 Oslo (third-party) |
| `/wp-content/uploads/2024/03/mot_oslo.jpeg` | 2024-03-23 På väg till EM i Oslo |
| `/wp-content/uploads/2024/11/januarikalaset_960_540.avif`, `/2026/04/564212574_…_n.jpg`, `/2026/04/b56b09d7a707067c698a4c31ff1e91c280abc5.avif`, `/2026/04/Soul-Music-Party-…-2026.jpg`, `/2026/07/UBS-Banda-La-Valenciana-1920x1080-v06-flyttad-konsert.jpg`, `/2026/10/Repetition-ECWO-1920x1080-v01.jpg`, `/2026/11/Januarikalaset-2027-1200x800-1.png`, `/2025/02/UBS-vertical.png` | Already migrated 2025–2027 concerts (images are in `assets/images/concerts/`) |

Other files:

- PDF programme note: `/wp-content/uploads/2017/12/Carmina-Burana-och-Carl-Orff.pdf` (Carmina Burana 2015). Worth keeping.
- Inline soloist portraits in 2015–2016 posts (`/2017/12/olle-person.png`, `karin-ingeback.png`, `peter-melin.png`, `anderspaulsson.jpg`, `leif-karlsson.jpg`): drop; the conductor portrait belongs to the about page if anywhere.
- Sponsor logos inline in several posts (`/2017/12/bra-bil.jpg`, `egra.jpg`, `musikens-hus-vanner.jpg`, `/2018/02/uk_logo_bw_micro_foot.png`, `kulturens_logo_micro_foot.png`, `/2022/02/varldsklass_uppsala_1208x126.png`, `/2023/06/uppsala_kommun_logo_50px.png`): drop from concert bodies; a sponsor line in text is enough ("Med stöd av …").
- Video: YouTube `Hr439A50-gQ` (Distansprojekt, 2020). No other video in concert posts.

## Open questions for the board

1. **How far back should the concert archive go?** Proposal: everything from
   2015 with a real description (about 30 files). Alternative: only 2018
   onward, dropping the Blåsarsinfonietta-era posts.
2. **Competition performances:** keep them as ordinary concerts now, or wait
   for the `competitions` collection (milestone 5) and fold them in there?
3. **Two-venue concerts** (Orphei Drängar 2022, Stockholm + Uppsala): two files,
   or allow one concert with several venues in the content model?
4. **Thin posts:** can someone supply a time and a sentence of description for
   Carmina Burana 2015 (current text is wrong), Musikgudstjänst in Slottskyrkan
   2018, Regementsparken Gävle 2019 and the Linköping gala 2022, or should they
   be dropped?
5. **Members named in concert texts** (soloists, presenters, a composer, a
   video editor, the chair quoted in a press text): may their names stay in the
   public archive, or should they be anonymised under decision 0012?
6. **Third-party images** (Bozar, Oslo Konserthus, Wikimedia Amiens/Alfvén,
   a building firm's photo of the Gävle pavilion, the choir's logo): replace
   with own photos or drop the image?
7. **Small-ensemble gigs and the cancelled 2020 festival:** archive them, or
   leave them out as proposed?
8. The migrated Banda La Valenciana file has " test" in its title; confirm it
   is a leftover to remove.
