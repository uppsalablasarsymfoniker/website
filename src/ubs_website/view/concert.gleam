// IMPORTS ---------------------------------------------------------------------

import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/concert.{
  type Concert, type Performance, type Performances,
}
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language}
import ubs_website/meta/calendar
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/date
import ubs_website/view/document.{type Meta, Meta}
import ubs_website/view/icon
import ubs_website/view/picture

// PAGES -----------------------------------------------------------------------

/// The concert list: upcoming soonest first, then the most recent past ones
/// by year, and links to every year's archive page.
///
pub fn list_view(
  site: Site,
  language: Language,
  text: Text,
  concerts: List(Concert),
) -> List(Element(a)) {
  let upcoming = concert.upcoming(concerts, site.today)
  let past = concert.past(concerts, site.today)

  [
    document.page_intro(text),
    html.section([attribute.class("mb-16 flex flex-col gap-6")], [
      html.h2([attribute.class("text-h2 font-bold")], [
        html.text(language.pick(
          language,
          swedish: "Kommande",
          english: "Upcoming",
        )),
      ]),
      case upcoming {
        [] ->
          html.p([attribute.class("text-muted")], [
            html.text(language.pick(
              language,
              swedish: "Inga kommande konserter just nu – håll utkik!",
              english: "No upcoming concerts right now – stay tuned!",
            )),
          ])
        [next, ..later] ->
          html.div([attribute.class("flex flex-col gap-6")], [
            featured(site, language, next, loading: Eager),
            case later {
              [] -> element.none()
              _ -> cards(site, language, later, H3)
            },
          ])
      },
      subscribe_link(site, language),
    ]),
    case past {
      [] -> element.none()
      _ ->
        html.section([], [
          html.h2([attribute.class("mb-6 text-h2 font-bold")], [
            html.text(language.pick(
              language,
              swedish: "Tidigare konserter",
              english: "Past concerts",
            )),
          ]),
          element.fragment(
            list.map(recent_years(past), fn(group) {
              let #(year, concerts) = group
              html.div([attribute.class("mb-8")], [
                html.h3([attribute.class("mb-4 text-h3")], [
                  html.text(int.to_string(year)),
                ]),
                cards(site, language, concerts, H4),
              ])
            }),
          ),
          archive_links(
            site,
            language,
            concert.past_years(concerts, site.today),
          ),
        ])
    },
  ]
}

/// How many past concerts the concert page shows, at least, before the year
/// links. Whole years are shown, so a year is never cut in half.
const recent_past = 6

fn recent_years(past: List(Concert)) -> List(#(Int, List(Concert))) {
  let #(shown, _) =
    list.fold_until(by_year(past), #([], 0), fn(acc, group) {
      let #(shown, count) = acc
      case count >= recent_past {
        True -> list.Stop(acc)
        False ->
          list.Continue(#([group, ..shown], count + list.length(group.1)))
      }
    })
  list.reverse(shown)
}

/// One year's past concerts, with links to the years either side.
///
pub fn year_view(
  site: Site,
  language: Language,
  concerts: List(Concert),
  year: Int,
) -> List(Element(a)) {
  let years = concert.past_years(concerts, site.today)
  let in_year =
    concert.past(concerts, site.today)
    |> list.filter(fn(item) { concert.year(item) == year })
    |> list.reverse
  // Years run newest first, so the newer neighbour comes before this one.
  let #(newer, older) = neighbours(years, year)

  [
    html.p([attribute.class("mb-4")], [
      html.a(
        [
          attribute.href(route.href(site, route.Concerts, language)),
          attribute.class("text-small text-primary hover:underline"),
        ],
        [
          html.text(language.pick(
            language,
            swedish: "← Alla konserter",
            english: "← All concerts",
          )),
        ],
      ),
    ]),
    html.h1([attribute.class("mb-8 text-h1 font-bold")], [
      html.text(year_title(language, year)),
    ]),
    html.div([attribute.class("mb-12")], [cards(site, language, in_year, H2)]),
    html.nav(
      [
        attribute.attribute(
          "aria-label",
          language.pick(language, swedish: "Andra år", english: "Other years"),
        ),
        attribute.class("flex justify-between gap-4"),
      ],
      [
        year_link(site, language, older, Older),
        year_link(site, language, newer, Newer),
      ],
    ),
  ]
}

pub fn year_meta(language: Language, year: Int) -> Meta {
  Meta(
    title: year_title(language, year),
    description: language.pick(
      language,
      swedish: "Uppsala Blåsarsymfonikers konserter "
        <> int.to_string(year)
        <> ".",
      english: "Uppsala Blåsarsymfoniker's concerts in "
        <> int.to_string(year)
        <> ".",
    ),
    route: route.ConcertYear(year),
    image: None,
  )
}

fn year_title(language: Language, year: Int) -> String {
  language.pick(language, swedish: "Konserter ", english: "Concerts ")
  <> int.to_string(year)
}

/// The years before and after `year` in a newest-first list.
///
fn neighbours(years: List(Int), year: Int) -> #(Option(Int), Option(Int)) {
  case years {
    [newer, current, ..rest] if current == year -> #(
      Some(newer),
      option.from_result(list.first(rest)),
    )
    [current, older, ..] if current == year -> #(None, Some(older))
    [_] | [] -> #(None, None)
    [_, ..rest] -> neighbours(rest, year)
  }
}

type Direction {
  Older
  Newer
}

fn year_link(
  site: Site,
  language: Language,
  year: Option(Int),
  direction: Direction,
) -> Element(a) {
  case year {
    // Keeps the newer link on the right when there is no older one.
    None -> html.span([], [])
    Some(year) -> {
      let arrow = fn(text) {
        html.span([attribute.attribute("aria-hidden", "true")], [
          html.text(text),
        ])
      }
      let label = html.text(int.to_string(year))
      html.a(
        [
          attribute.href(route.href(site, route.ConcertYear(year), language)),
          attribute.class("text-primary underline"),
        ],
        case direction {
          Older -> [arrow("← "), label]
          Newer -> [label, arrow(" →")]
        },
      )
    }
  }
}

/// Every archive year as a link, newest first.
///
fn archive_links(
  site: Site,
  language: Language,
  years: List(Int),
) -> Element(a) {
  html.nav(
    [
      attribute.attribute(
        "aria-label",
        language.pick(
          language,
          swedish: "Konsertarkiv",
          english: "Concert archive",
        ),
      ),
      attribute.class("flex flex-col gap-2"),
    ],
    [
      html.h3([attribute.class("label-type font-body text-muted")], [
        html.text(language.pick(
          language,
          swedish: "Alla år",
          english: "All years",
        )),
      ]),
      html.ul(
        [attribute.class("flex flex-wrap gap-x-4 gap-y-2")],
        list.map(years, fn(year) {
          html.li([], [
            html.a(
              [
                attribute.href(route.href(
                  site,
                  route.ConcertYear(year),
                  language,
                )),
                attribute.class("text-primary underline"),
              ],
              [html.text(int.to_string(year))],
            ),
          ])
        }),
      ),
    ],
  )
}

/// One concert: every performance, the venue, tickets while it is upcoming,
/// the image, and the description.
///
/// The image and the description share the reading column, with the facts
/// beside them. On narrow screens the facts come between the image and the
/// description.
///
pub fn detail_view(
  site: Site,
  language: Language,
  concert: Concert,
) -> List(Element(a)) {
  let #(text, text_language) =
    language.with_fallback(
      language,
      swedish: concert.swedish,
      english: concert.english,
    )

  [
    html.article([], [
      html.p([attribute.class("mb-4")], [
        html.a(
          [
            attribute.href(route.href(site, route.Concerts, language)),
            attribute.class("text-small text-primary hover:underline"),
          ],
          [
            html.text(language.pick(
              language,
              swedish: "← Alla konserter",
              english: "← All concerts",
            )),
          ],
        ),
      ]),
      html.h1(
        [
          attribute.class("mb-8 text-h1 font-bold"),
          document.lang_if_different(language, text_language),
        ],
        [html.text(text.title)],
      ),
      document.fallback_notice(language, text_language),
      html.div(
        [
          attribute.class(
            "grid gap-8 md:grid-cols-[minmax(0,var(--container-prose))_16rem] md:justify-between",
          ),
        ],
        [
          image(
            site,
            concert.image,
            text.title,
            Eager,
            Whole,
            "(min-width: 768px) 580px, 100vw",
          ),
          html.aside(
            [
              attribute.class(
                "self-start rounded-lg bg-base-200 p-6 md:sticky md:top-8 md:col-start-2 md:row-start-1",
              ),
              // Beside both the image and the description, when there is an
              // image above the description.
              attribute.classes([
                #("md:row-span-2", option.is_some(concert.image)),
              ]),
            ],
            [facts(site, language, concert)],
          ),
          document.prose(
            [document.lang_if_different(language, text_language)],
            text.body,
          ),
        ],
      ),
    ]),
  ]
}

/// The next concert, shown large at the top of the concerts page and on the
/// home page. `loading` is `Lazy` where it starts below the first screen, so
/// its image doesn't hold up what is visible.
///
pub fn featured(
  site: Site,
  language: Language,
  concert: Concert,
  loading loading: Loading,
) -> Element(a) {
  let #(text, text_language) =
    language.with_fallback(
      language,
      swedish: concert.swedish,
      english: concert.english,
    )
  let href = route.href(site, route.Concert(concert.slug), language)

  html.article(
    [
      attribute.class(
        "grid gap-8 overflow-hidden rounded-lg border border-base-300 bg-card p-6 md:grid-cols-[3fr_2fr]",
      ),
    ],
    [
      image(
        site,
        concert.image,
        text.title,
        loading,
        Whole,
        "(min-width: 1024px) 550px, (min-width: 768px) 55vw, 100vw",
      ),
      html.div([attribute.class("flex flex-col gap-4")], [
        case text_language == language {
          True -> element.none()
          False -> document.in_swedish_label()
        },
        html.h3(
          [
            attribute.class("text-h2 font-bold"),
            document.lang_if_different(language, text_language),
          ],
          [
            html.a(
              [attribute.href(href), attribute.class("hover:text-primary")],
              [
                html.text(text.title),
              ],
            ),
          ],
        ),
        case text.summary {
          Some(summary) ->
            html.p([document.lang_if_different(language, text_language)], [
              html.text(summary),
            ])
          None -> element.none()
        },
        facts(site, language, concert),
        html.a(
          [attribute.href(href), attribute.class("text-primary underline")],
          [
            html.text(language.pick(
              language,
              swedish: "Läs mer om konserten",
              english: "More about the concert",
            )),
          ],
        ),
      ]),
    ],
  )
}

pub fn detail_meta(language: Language, concert: Concert) -> Meta {
  let #(text, _) =
    language.with_fallback(
      language,
      swedish: concert.swedish,
      english: concert.english,
    )

  Meta(
    title: text.title,
    description: option.unwrap(text.summary, ""),
    route: route.Concert(concert.slug),
    image: concert.image,
  )
}

// COMPONENTS ------------------------------------------------------------------

/// The level of the cards' titles: one below the heading they sit under.
///
pub type Heading {
  H2
  H3
  H4
}

/// Concert cards in a grid, for the concert list and the home page.
///
pub fn cards(
  site: Site,
  language: Language,
  concerts: List(Concert),
  heading: Heading,
) -> Element(a) {
  html.ul(
    [attribute.class("grid gap-6 sm:grid-cols-2 lg:grid-cols-3")],
    list.map(concerts, fn(concert) {
      html.li([], [card(site, language, concert, heading)])
    }),
  )
}

fn card(
  site: Site,
  language: Language,
  concert: Concert,
  heading: Heading,
) -> Element(a) {
  let title = case heading {
    H2 -> html.h2
    H3 -> html.h3
    H4 -> html.h4
  }

  let #(text, text_language) =
    language.with_fallback(
      language,
      swedish: concert.swedish,
      english: concert.english,
    )

  html.article(
    [
      attribute.class(
        "flex h-full flex-col overflow-hidden rounded-lg border border-base-300 bg-card",
      ),
    ],
    [
      image(
        site,
        concert.image,
        "",
        Lazy,
        Framed,
        "(min-width: 1024px) 330px, (min-width: 640px) 50vw, 100vw",
      ),
      html.div([attribute.class("flex flex-1 flex-col gap-2 p-4")], [
        first_performance(concert.performances, language),
        title(
          [
            attribute.class("text-h3 font-bold"),
            document.lang_if_different(language, text_language),
          ],
          [
            html.a(
              [
                attribute.href(route.href(
                  site,
                  route.Concert(concert.slug),
                  language,
                )),
                attribute.class("hover:text-primary"),
              ],
              [html.text(text.title)],
            ),
          ],
        ),
        html.p([attribute.class("text-small text-muted")], [
          html.text(string.join(concert.venues(concert), " · ")),
        ]),
        case text_language == language {
          True -> element.none()
          False -> document.in_swedish_label()
        },
      ]),
    ],
  )
}

fn facts(site: Site, language: Language, concert: Concert) -> Element(a) {
  let status = concert.status(concert, site.today)

  // The ticket link sits after the list: a <dl> may only hold term and
  // description groups.
  html.div([attribute.class("flex flex-col gap-4")], [
    html.dl(
      [attribute.class("flex flex-col gap-4")],
      case concert.venues(concert) {
        // One venue: the dates, then the place once.
        [venue] -> [
          fact(language.pick(language, swedish: "När", english: "When"), {
            use performance <- list.map(concert.performance_list(concert))
            html.p([], [
              performance_time(performance, language),
            ])
          }),
          fact(language.pick(language, swedish: "Var", english: "Where"), [
            html.text(venue),
          ]),
        ]
        // Several venues: each date with its place.
        _ -> [
          fact(
            language.pick(
              language,
              swedish: "När och var",
              english: "When and where",
            ),
            {
              use performance <- list.map(concert.performance_list(concert))
              html.p([], [
                performance_time(performance, language),
                html.br([]),
                html.span([attribute.class("text-muted")], [
                  html.text(performance.venue),
                ]),
              ])
            },
          ),
        ]
      },
    ),
    case status, concert.ticket_url {
      concert.Upcoming, Some(url) ->
        html.div([], [
          html.a(
            [
              attribute.href(url),
              attribute.class(
                "inline-block rounded-sm bg-primary px-5 py-2 font-semibold text-primary-content hover:bg-primary-hover",
              ),
            ],
            [
              html.text(language.pick(
                language,
                swedish: "Köp biljetter",
                english: "Buy tickets",
              )),
            ],
          ),
        ])
      concert.Upcoming, None | concert.Past, _ -> element.none()
    },
  ])
}

fn fact(label: String, description: List(Element(a))) -> Element(a) {
  html.div([], [
    html.dt([attribute.class("label-type text-muted")], [html.text(label)]),
    html.dd([attribute.class("flex flex-col gap-1")], description),
  ])
}

/// The first date, noting when the concert runs over more days.
///
fn first_performance(
  performances: Performances,
  language: Language,
) -> Element(a) {
  let first = performances.first

  html.p([attribute.class("label-type text-primary")], [
    date.view(first.date, language),
    case list.any(performances.rest, fn(other) { other.date != first.date }) {
      True ->
        html.text(language.pick(
          language,
          swedish: " med flera",
          english: " and more",
        ))
      False -> element.none()
    },
  ])
}

/// Whether an image loads with the page or waits until the reader scrolls
/// near it.
///
pub type Loading {
  Eager
  Lazy
}

/// Concert images are mostly posters with text up to the edges, in any
/// shape, so they are never cropped.
///
type Fit {
  /// The whole image at its own shape, kept from growing taller than the
  /// screen.
  Whole
  /// The whole image inside a 16:9 frame, so cards in a grid line up. The
  /// card's own rounded corners clip it.
  Framed
}

fn image(
  site: Site,
  path: Option(String),
  alt: String,
  loading: Loading,
  fit: Fit,
  sizes: String,
) -> Element(a) {
  case path {
    Some(path) ->
      html.img([
        attribute.alt(alt),
        attribute.attribute("loading", case loading {
          Eager -> "eager"
          Lazy -> "lazy"
        }),
        attribute.class(case fit {
          Whole -> "h-auto max-h-160 w-auto max-w-full rounded-md"
          Framed -> "aspect-video w-full bg-neutral object-contain"
        }),
        ..picture.attributes(site, path, sizes:)
      ])
    // A card without an image keeps the frame, with a music icon in it, so
    // its text lines up with the cards beside it.
    None ->
      case fit {
        Framed ->
          html.div(
            [
              attribute.class(
                "flex aspect-video w-full items-center justify-center bg-base-200 text-muted",
              ),
            ],
            [icon.music("size-12")],
          )
        Whole -> element.none()
      }
  }
}

/// How wide the image is shown, for the browser to pick a copy.
fn by_year(concerts: List(Concert)) -> List(#(Int, List(Concert))) {
  list.chunk(concerts, concert.year)
  |> list.filter_map(fn(group) {
    case group {
      [first, ..] -> Ok(#(concert.year(first), group))
      [] -> Error(Nil)
    }
  })
}

/// The performance's date and time, or only the date when the time isn't
/// known.
///
fn performance_time(
  performance: Performance,
  language: Language,
) -> Element(a) {
  case performance.time {
    Some(time) -> date.date_time_view(performance.date, time, language)
    None -> date.view(performance.date, language)
  }
}

/// A link that subscribes the visitor's calendar app to the upcoming
/// performances (`ubs_website/meta/calendar`).
///
fn subscribe_link(site: Site, language: Language) -> Element(a) {
  html.p([attribute.class("text-small")], [
    html.a(
      [
        attribute.href(calendar.subscribe_url(site, language)),
        attribute.class("text-primary underline"),
      ],
      [
        html.text(language.pick(
          language,
          swedish: "Prenumerera på konserterna i din kalender",
          english: "Subscribe to the concerts in your calendar",
        )),
      ],
    ),
  ])
}
