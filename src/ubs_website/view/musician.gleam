// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{None, Some}
import gleam/time/calendar
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/language.{type Language}
import ubs_website/data/musician.{type Musician}
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/document.{type Meta, Meta}

// PAGES -----------------------------------------------------------------------

pub fn list_view(
  site: Site,
  language: Language,
  musicians: List(Musician),
) -> List(Element(a)) {
  [
    html.h1([attribute.class("mb-4 text-h1 font-bold")], [
      html.text(title(language)),
    ]),
    html.p([attribute.class("mb-8 max-w-(--container-prose)")], [
      html.text(language.pick(
        language,
        swedish: "Några av orkesterns musiker berättar om sig själva: hur länge de har spelat i UBS, var de kommer ifrån musikaliskt och vad de helst spelar.",
        english: "Some of the orchestra's musicians tell their story: how long they have played in UBS, where they come from musically, and what they like to play most.",
      )),
    ]),
    cards(site, language, musicians),
  ]
}

pub fn list_meta(language: Language) -> Meta {
  Meta(
    title: title(language),
    description: language.pick(
      language,
      swedish: "Musiker i Uppsala Blåsarsymfoniker berättar om sig själva.",
      english: "Musicians in Uppsala Blåsarsymfoniker tell their story.",
    ),
    route: route.Musicians,
    image: None,
  )
}

pub fn detail_view(
  site: Site,
  language: Language,
  musician: Musician,
) -> List(Element(a)) {
  let #(presentation, text_language) =
    language.with_fallback(
      language,
      swedish: musician.swedish,
      english: musician.english,
    )

  [
    html.article([], [
      html.p([attribute.class("mb-4")], [
        html.a(
          [
            attribute.href(route.href(site, route.Musicians, language)),
            attribute.class("text-small text-primary hover:underline"),
          ],
          [
            html.text(language.pick(
              language,
              swedish: "← Alla musiker",
              english: "← All musicians",
            )),
          ],
        ),
      ]),
      html.div([attribute.class("grid gap-8 md:grid-cols-3")], [
        case musician.image {
          Some(image) ->
            html.img([
              attribute.src(route.asset(site, image)),
              attribute.alt(""),
              attribute.width(400),
              attribute.height(600),
              attribute.class(
                "aspect-2/3 w-full max-w-64 rounded-lg object-cover md:max-w-none",
              ),
            ])
          None -> element.none()
        },
        html.div([attribute.class("md:col-span-2")], [
          html.h1([attribute.class("mb-2 text-h1 font-bold")], [
            html.text(musician.name),
          ]),
          html.p(
            [
              attribute.class("label-type mb-8 text-muted"),
              document.lang_if_different(language, text_language),
            ],
            [html.text(presentation.instrument)],
          ),
          document.fallback_notice(language, text_language),
          document.prose(
            [document.lang_if_different(language, text_language)],
            presentation.body,
          ),
        ]),
      ]),
    ]),
  ]
}

pub fn detail_meta(language: Language, musician: Musician) -> Meta {
  let #(presentation, _) =
    language.with_fallback(
      language,
      swedish: musician.swedish,
      english: musician.english,
    )

  Meta(
    title: musician.name,
    description: musician.name <> ", " <> presentation.instrument,
    route: route.Musician(musician.slug),
    image: musician.image,
  )
}

pub fn title(language: Language) -> String {
  language.pick(
    language,
    swedish: "Möt våra musiker",
    english: "Meet our musicians",
  )
}

// COMPONENTS ------------------------------------------------------------------

/// A card per musician: photo, name and instrument, linking to their page.
///
pub fn cards(
  site: Site,
  language: Language,
  musicians: List(Musician),
) -> Element(a) {
  html.ul(
    [attribute.class("grid grid-cols-2 gap-6 md:grid-cols-4")],
    list.map(musicians, fn(musician) {
      html.li([], [card(site, language, musician)])
    }),
  )
}

fn card(site: Site, language: Language, musician: Musician) -> Element(a) {
  let #(presentation, text_language) =
    language.with_fallback(
      language,
      swedish: musician.swedish,
      english: musician.english,
    )

  html.a(
    [
      attribute.href(route.href(site, route.Musician(musician.slug), language)),
      attribute.class("group flex flex-col gap-2"),
    ],
    [
      case musician.image {
        Some(image) ->
          html.img([
            attribute.src(route.asset(site, image)),
            attribute.alt(""),
            attribute.width(400),
            attribute.height(600),
            attribute.attribute("loading", "lazy"),
            attribute.class("aspect-2/3 w-full rounded-lg object-cover"),
          ])
        None -> element.none()
      },
      html.span(
        [
          attribute.class(
            "font-display text-h3 font-bold group-hover:text-primary",
          ),
        ],
        [html.text(musician.name)],
      ),
      html.span(
        [
          attribute.class("text-small text-muted"),
          document.lang_if_different(language, text_language),
        ],
        [html.text(presentation.instrument)],
      ),
    ],
  )
}

/// One musician for the home page, a different one on each day the site is
/// built, so the home page shows them in turn without a script.
///
pub fn of_the_day(
  site: Site,
  musicians: List(Musician),
) -> Result(Musician, Nil) {
  case musicians {
    [] -> Error(Nil)
    _ -> {
      // Not a true day count, but it grows by one each day within a month,
      // which is all the rotation needs.
      let day =
        site.today.year
        * 372
        + calendar.month_to_int(site.today.month)
        * 31
        + site.today.day
      list.drop(musicians, day % list.length(musicians)) |> list.first
    }
  }
}

/// A section on the about page with every musician's card.
///
pub fn about_section(
  site: Site,
  language: Language,
  musicians: List(Musician),
) -> Element(a) {
  case musicians {
    [] -> element.none()
    _ ->
      html.section([attribute.class("mt-16")], [
        html.h2([attribute.class("mb-6 text-h2 font-bold")], [
          html.text(title(language)),
        ]),
        cards(site, language, musicians),
      ])
  }
}

/// One musician on the home page: photo beside their name and instrument,
/// linking to the whole presentation.
///
pub fn featured(
  site: Site,
  language: Language,
  musician: Musician,
) -> Element(a) {
  let #(presentation, text_language) =
    language.with_fallback(
      language,
      swedish: musician.swedish,
      english: musician.english,
    )

  html.a(
    [
      attribute.href(route.href(site, route.Musician(musician.slug), language)),
      attribute.class(
        "group flex max-w-xl gap-6 rounded-lg border border-base-300 bg-card p-4",
      ),
    ],
    [
      case musician.image {
        Some(image) ->
          html.img([
            attribute.src(route.asset(site, image)),
            attribute.alt(""),
            attribute.width(400),
            attribute.height(600),
            attribute.attribute("loading", "lazy"),
            attribute.class(
              "aspect-2/3 w-24 shrink-0 rounded-md object-cover md:w-32",
            ),
          ])
        None -> element.none()
      },
      html.span([attribute.class("flex flex-col justify-center gap-2")], [
        html.span(
          [
            attribute.class(
              "font-display text-h3 font-bold group-hover:text-primary",
            ),
          ],
          [html.text(musician.name)],
        ),
        html.span(
          [
            attribute.class("text-small text-muted"),
            document.lang_if_different(language, text_language),
          ],
          [html.text(presentation.instrument)],
        ),
        html.span(
          [attribute.class("font-semibold text-primary group-hover:underline")],
          [
            html.text(language.pick(
              language,
              swedish: "Läs presentationen ",
              english: "Read the presentation ",
            )),
            html.span([attribute.aria_hidden(True)], [html.text("→")]),
          ],
        ),
      ]),
    ],
  )
}
