// IMPORTS ---------------------------------------------------------------------

import gleam/float
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/competition.{
  type Award, type Competition, type Event, Bronze, EuropeanChampionship, Gold,
  Silver, SwedishChampionship, WorldMusicContest,
}
import ubs_website/data/language.{type Language, English, Swedish}
import ubs_website/data/news.{type NewsItem}
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/date
import ubs_website/view/document.{type Meta, Meta}
import ubs_website/view/icon
import ubs_website/view/timeline

// PAGES -----------------------------------------------------------------------

/// Every news item that reports a competition, as a timeline, newest first.
/// Each item links to its news item.
///
pub fn list_view(
  site: Site,
  language: Language,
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
    html.h1([attribute.class("mb-4 text-h1 font-bold")], [
      html.text(title(language)),
    ]),
    html.p([attribute.class("mb-8 max-w-(--container-prose)")], [
      html.text(language.pick(
        language,
        swedish: "Orkesterns resultat i SM, EM och VM i blåsmusik. Varje tävling har en nyhet med programmet och berättelsen från dagen.",
        english: "The orchestra's results at the Swedish, European and world championships for wind orchestras. Each competition links to a news item with the programme and the story of the day.",
      )),
    ]),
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

pub fn list_meta(language: Language) -> Meta {
  Meta(
    title: title(language),
    description: language.pick(
      language,
      swedish: "Uppsala Blåsarsymfonikers resultat i SM, EM och VM i blåsmusik.",
      english: "Uppsala Blåsarsymfoniker's results at the Swedish, European and world championships for wind orchestras.",
    ),
    route: route.Competitions,
    image: None,
  )
}

fn title(language: Language) -> String {
  language.pick(language, swedish: "Tävlingar", english: "Competitions")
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
    timeline.Item(
      label:,
      marker: marker(competition),
      content: result_view(site, language, item, competition),
    )
  })
  |> timeline.view
}

/// A win gets the trophy in red, a gold rating the medal in brass.
///
fn marker(competition: Competition) -> timeline.Marker(a) {
  case competition.place, competition.award {
    Some(1), _ -> timeline.Highlight(icon.trophy("size-4"))
    _, Some(Gold) -> timeline.Accent(icon.medal("size-4"))
    _, Some(Silver) | _, Some(Bronze) | _, None -> timeline.Plain
  }
}

fn result_view(
  site: Site,
  language: Language,
  item: NewsItem,
  competition: Competition,
) -> List(Element(a)) {
  let #(text, text_language) =
    language.with_fallback(
      language,
      swedish: item.swedish,
      english: item.english,
    )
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
        html.p([attribute.class("max-w-(--container-prose)")], [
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
