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
import ubs_website/view/document.{type Meta, Meta}

// PAGES -----------------------------------------------------------------------

/// Every news item that reports a competition, as a results table, newest
/// first. Each row links to its news item.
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
      _ -> table(site, language, results)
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

fn table(
  site: Site,
  language: Language,
  results: List(#(NewsItem, Competition)),
) -> Element(a) {
  let heading = fn(swedish, english) {
    html.th(
      [attribute.scope("col"), attribute.class("label-type pb-2 text-muted")],
      [html.text(language.pick(language, swedish:, english:))],
    )
  }
  let cell = fn(children) { html.td([attribute.class("py-3")], children) }

  html.table([attribute.class("w-full max-w-3xl text-left")], [
    html.thead([attribute.class("border-b border-base-300")], [
      html.tr([attribute.class("[&>th]:pr-4")], [
        heading("År", "Year"),
        heading("Tävling", "Competition"),
        heading("Resultat", "Result"),
        heading("Poäng", "Points"),
      ]),
    ]),
    html.tbody(
      [],
      list.map(results, fn(result) {
        let #(item, competition) = result
        html.tr([attribute.class("border-b border-base-300 [&>td]:pr-4")], [
          cell([html.text(int.to_string(item.date.year))]),
          cell([
            html.a(
              [
                attribute.href(route.href(
                  site,
                  route.NewsItem(item.slug),
                  language,
                )),
                attribute.class("text-primary underline"),
              ],
              [
                html.text(
                  event_name(competition.event, language)
                  <> ", "
                  <> competition.city,
                ),
              ],
            ),
          ]),
          cell([html.text(result_text(competition, language))]),
          cell([
            html.text(
              option.map(competition.points, points(_, language))
              |> option.unwrap("–"),
            ),
          ]),
        ])
      }),
    ),
  ])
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

/// "Guld, 14:e plats", "1:a plats", or a dash when neither is known.
///
pub fn result_text(competition: Competition, language: Language) -> String {
  let parts =
    option.values([
      option.map(competition.award, award_name(_, language)),
      option.map(competition.place, place(_, language)),
    ])
  case parts {
    [] -> "–"
    _ -> string.join(parts, ", ")
  }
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
