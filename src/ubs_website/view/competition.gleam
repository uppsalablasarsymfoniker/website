// IMPORTS ---------------------------------------------------------------------

import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/competition.{
  type Award, type Competition, type Event, Bronze, EuropeanChampionship, Gold,
  Silver, SwedishChampionship, WorldMusicContest,
}
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language, English, Swedish}
import ubs_website/data/news.{type NewsItem}
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/date
import ubs_website/view/document
import ubs_website/view/icon

// TYPES -----------------------------------------------------------------------

/// An item on the results timeline (`timeline`): a label column, a line with
/// a marker per item, and the item's content. Modelled on DaisyUI's
/// `timeline-vertical timeline-compact`, built with the site's own tokens
/// (the site doesn't use DaisyUI, decision 0005).
///
type Item(a) {
  Item(
    /// Shown beside the marker, such as a year. Visual only: the content
    /// must say the same thing for screen readers, for example in a date.
    label: Option(String),
    marker: Marker(a),
    content: List(Element(a)),
  )
}

/// The dot on the line. Its colour is never the only signal: the item's
/// content says what it marks.
///
type Marker(a) {
  /// UBS Red with an icon, for the items that stand out most.
  Highlight(icon: Element(a))
  /// Brass with an icon.
  Accent(icon: Element(a))
  /// A small hollow dot.
  Plain
}

// PAGES -----------------------------------------------------------------------

/// Every news item that reports a competition, as a timeline, newest first.
/// Each item links to its news item.
///
pub fn list_view(
  site: Site,
  language: Language,
  text: Text,
  items: List(NewsItem),
) -> List(Element(a)) {
  let results =
    list.filter_map(items, fn(item) {
      case item.competition {
        Some(competition) -> Ok(#(item, competition))
        None -> Error(Nil)
      }
    })

  [
    document.page_intro(text),
    case results {
      [] ->
        html.p([], [
          html.text(language.pick(
            language,
            swedish: "Inga resultat ännu.",
            english: "No results yet.",
          )),
        ])
      _ -> timeline_view(site, language, results)
    },
  ]
}

// COMPONENTS ------------------------------------------------------------------

/// Newest first. The year stands beside the first competition of each year;
/// every item also carries its full date for screen readers.
///
fn timeline_view(
  site: Site,
  language: Language,
  results: List(#(NewsItem, Competition)),
) -> Element(a) {
  let years = list.map(results, fn(result) { { result.0 }.date.year })
  let previous_years = [None, ..list.map(years, Some)]

  list.zip(results, previous_years)
  |> list.map(fn(pair) {
    let #(#(item, competition), previous_year) = pair
    let label = case previous_year == Some(item.date.year) {
      True -> None
      False -> Some(int.to_string(item.date.year))
    }
    Item(
      label:,
      marker: marker(competition),
      content: result_view(site, language, item, competition),
    )
  })
  |> timeline
}

/// A win gets the trophy in red, a gold rating the medal in brass.
///
fn marker(competition: Competition) -> Marker(a) {
  case competition.place, competition.award {
    Some(1), _ -> Highlight(icon.trophy("size-4"))
    _, Some(Gold) -> Accent(icon.medal("size-4"))
    _, Some(Silver) | _, Some(Bronze) | _, None -> Plain
  }
}

fn result_view(
  site: Site,
  language: Language,
  item: NewsItem,
  competition: Competition,
) -> List(Element(a)) {
  let #(text, text_language) = news.text(item, language)
  let facts =
    list.append(
      result_parts(competition, language),
      option.values([
        option.map(competition.points, fn(value) {
          points(value, language)
          <> language.pick(language, swedish: " poäng", english: " points")
        }),
      ]),
    )

  [
    html.p([attribute.class("label-type text-muted")], [
      date.view(item.date, language),
    ]),
    html.h2([attribute.class("text-h3 font-bold")], [
      html.a(
        [
          attribute.href(route.href(site, route.NewsItem(item.slug), language)),
          attribute.class("hover:text-primary hover:underline"),
        ],
        [
          html.text(
            event_name(competition.event, language) <> ", " <> competition.city,
          ),
        ],
      ),
    ]),
    case facts {
      [] -> element.none()
      _ ->
        html.p([attribute.class("font-semibold")], [
          html.text(string.join(facts, " · ")),
        ])
    },
    // A Swedish summary on an English page would need its own "in Swedish"
    // label on every item; the link to the item is enough there.
    case text.summary, text_language == language {
      Some(summary), True ->
        html.p([], [
          html.text(summary),
        ])
      Some(_), False | None, _ -> element.none()
    },
  ]
}

/// The result on a news item's own page, with a link to all results.
///
pub fn summary_view(
  site: Site,
  language: Language,
  competition: Competition,
) -> Element(a) {
  let fact = fn(label, value) {
    html.div([], [
      html.dt([attribute.class("label-type text-muted")], [html.text(label)]),
      html.dd([], [html.text(value)]),
    ])
  }

  html.div([attribute.class("mb-8 flex flex-col gap-4")], [
    html.dl([attribute.class("flex flex-wrap gap-x-8 gap-y-4")], [
      fact(
        language.pick(language, swedish: "Tävling", english: "Competition"),
        event_name(competition.event, language) <> ", " <> competition.city,
      ),
      fact(
        language.pick(language, swedish: "Resultat", english: "Result"),
        result_text(competition, language),
      ),
      case competition.points {
        Some(value) ->
          fact(
            language.pick(language, swedish: "Poäng", english: "Points"),
            points(value, language),
          )
        None -> element.none()
      },
    ]),
    html.p([], [
      html.a(
        [
          attribute.href(route.href(site, route.Competitions, language)),
          attribute.class("text-small text-primary hover:underline"),
        ],
        [
          html.text(language.pick(
            language,
            swedish: "Alla tävlingsresultat",
            english: "All competition results",
          )),
          html.span([attribute.attribute("aria-hidden", "true")], [
            html.text(" →"),
          ]),
        ],
      ),
    ]),
  ])
}

// TIMELINE --------------------------------------------------------------------

/// The line runs from the first marker to the last, so it neither starts
/// above the first item nor trails below the last one.
///
fn timeline(items: List(Item(a))) -> Element(a) {
  let count = list.length(items)
  html.ol(
    [attribute.class("max-w-(--container-prose)")],
    list.index_map(items, fn(item, index) {
      item_view(item, first: index == 0, last: index == count - 1)
    }),
  )
}

fn item_view(item: Item(a), first first: Bool, last last: Bool) -> Element(a) {
  html.li([attribute.class("flex gap-3 md:gap-4")], [
    html.div(
      [
        attribute.class(
          "flex h-10 w-12 shrink-0 items-center justify-end font-body text-body font-bold md:w-20 md:font-display md:text-h3",
        ),
        attribute.attribute("aria-hidden", "true"),
      ],
      case item.label {
        Some(label) -> [html.text(label)]
        None -> []
      },
    ),
    html.div([attribute.class("flex w-8 shrink-0 flex-col items-center")], [
      segment("h-1", hidden: first),
      marker_view(item.marker),
      segment("flex-1", hidden: last),
    ]),
    html.div(
      [attribute.class("flex min-w-0 flex-1 flex-col gap-1 pt-1 pb-10")],
      item.content,
    ),
  ])
}

fn segment(size: String, hidden hidden: Bool) -> Element(a) {
  let colour = case hidden {
    True -> "bg-transparent"
    False -> "bg-base-300"
  }
  html.span(
    [
      attribute.class("w-0.5 " <> size <> " " <> colour),
      attribute.attribute("aria-hidden", "true"),
    ],
    [],
  )
}

fn marker_view(marker: Marker(a)) -> Element(a) {
  let circle = "flex size-8 shrink-0 items-center justify-center rounded-full "
  case marker {
    Highlight(icon:) ->
      html.span([attribute.class(circle <> "bg-primary text-primary-content")], [
        icon,
      ])
    Accent(icon:) ->
      html.span([attribute.class(circle <> "bg-accent text-accent-content")], [
        icon,
      ])
    Plain ->
      html.span([attribute.class(circle)], [
        html.span(
          [
            attribute.class(
              "size-3 rounded-full border-2 border-muted bg-base-100",
            ),
          ],
          [],
        ),
      ])
  }
}

// TEXT ------------------------------------------------------------------------

/// Short in Swedish, where the abbreviations are what everyone says; spelled
/// out in English, where they mean nothing.
///
pub fn event_name(event: Event, language: Language) -> String {
  case event, language {
    SwedishChampionship, Swedish -> "SM"
    EuropeanChampionship, Swedish -> "EM"
    WorldMusicContest, Swedish -> "VM"
    SwedishChampionship, English -> "Swedish Championship"
    EuropeanChampionship, English -> "European Championship"
    WorldMusicContest, English -> "World Music Contest"
  }
}

/// "Guld, 14:e plats av 23", "1:a plats", or a dash when neither is known.
///
pub fn result_text(competition: Competition, language: Language) -> String {
  case result_parts(competition, language) {
    [] -> "–"
    parts -> string.join(parts, ", ")
  }
}

/// The award and the placing, whichever are known.
///
fn result_parts(competition: Competition, language: Language) -> List(String) {
  option.values([
    option.map(competition.award, award_name(_, language)),
    option.map(competition.place, fn(value) {
      case competition.entrants {
        Some(entrants) ->
          place(value, language)
          <> language.pick(language, swedish: " av ", english: " of ")
          <> int.to_string(entrants)
        None -> place(value, language)
      }
    }),
  ])
}

fn award_name(award: Award, language: Language) -> String {
  case award {
    Gold -> language.pick(language, swedish: "Guld", english: "Gold")
    Silver -> language.pick(language, swedish: "Silver", english: "Silver")
    Bronze -> language.pick(language, swedish: "Brons", english: "Bronze")
  }
}

/// "1:a plats" / "1st place". Swedish takes `:a` after a final 1 or 2 (but
/// not 11 or 12), English `st`, `nd` and `rd` likewise.
///
pub fn place(place: Int, language: Language) -> String {
  let teen = place % 100 >= 11 && place % 100 <= 13
  let suffix = case language, place % 10, teen {
    Swedish, 1, False | Swedish, 2, False -> ":a"
    Swedish, _, _ -> ":e"
    English, 1, False -> "st"
    English, 2, False -> "nd"
    English, 3, False -> "rd"
    English, _, _ -> "th"
  }
  int.to_string(place)
  <> suffix
  <> language.pick(language, swedish: " plats", english: " place")
}

/// Whole points without decimals; others with a decimal comma in Swedish.
///
pub fn points(value: Float, language: Language) -> String {
  let whole = float.truncate(value)
  case int.to_float(whole) == value, language {
    True, _ -> int.to_string(whole)
    False, Swedish -> string.replace(float.to_string(value), ".", ",")
    False, English -> float.to_string(value)
  }
}
