import gleam/list
import gleam/option.{None, Some}
import gleam/string
import gleam/time/calendar
import lustre/element
import ubs_website/data/competition.{Competition, SwedishChampionship}
import ubs_website/data/entry
import ubs_website/data/language.{Swedish}
import ubs_website/data/news.{NewsItem}
import ubs_website/site
import ubs_website/view/competition as competition_view

fn item(slug: String, date: calendar.Date) -> news.NewsItem {
  NewsItem(
    slug:,
    date:,
    image: None,
    gallery: [],
    competition: Some(Competition(
      event: SwedishChampionship,
      city: "Linköping",
      place: Some(1),
      entrants: None,
      points: None,
      award: None,
    )),
    swedish: entry.Text(title: slug, summary: None, body: ""),
    english: None,
  )
}

pub fn year_is_shown_once_per_year_test() -> Nil {
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 12),
    )
  let html =
    competition_view.list_view(
      site,
      Swedish,
      entry.Text(title: "Tävlingar", summary: None, body: ""),
      [
        item("b", calendar.Date(2023, calendar.September, 16)),
        item("a", calendar.Date(2023, calendar.May, 6)),
        item("c", calendar.Date(2019, calendar.September, 14)),
      ],
    )
    |> element.fragment
    |> element.to_string

  // The label is the year alone; the dates read "16 september 2023".
  assert list.length(string.split(html, ">2023<")) - 1 == 1
  assert list.length(string.split(html, ">2019<")) - 1 == 1
}
