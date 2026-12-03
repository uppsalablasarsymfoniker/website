import gleam/list
import gleam/option.{None}
import gleam/string
import gleam/time/calendar
import lustre/element
import ubs_website/data/concert.{Concert, Performance, Performances}
import ubs_website/data/entry
import ubs_website/data/language.{Swedish}
import ubs_website/site
import ubs_website/view/concert as concert_view

fn render(venues: List(String)) -> String {
  let assert [first, ..rest] =
    venues
    |> list.index_map(fn(venue, index) {
      Performance(
        calendar.Date(2022, calendar.May, 14 + index),
        calendar.TimeOfDay(19, 0, 0, 0),
        venue,
      )
    })
  let concert =
    Concert(
      slug: "od",
      performances: Performances(first:, rest:),
      ticket_url: None,
      image: None,
      swedish: entry.Text(title: "OD", summary: None, body: ""),
      english: None,
    )
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 4),
    )

  concert_view.detail_view(site, Swedish, concert)
  |> element.fragment
  |> element.to_string
}

pub fn one_venue_is_shown_once_test() -> Nil {
  let html = render(["UKK", "UKK"])
  assert string.contains(html, ">Var</dt>")
  assert !string.contains(html, "När och var")
}

pub fn several_venues_pair_each_date_with_its_place_test() -> Nil {
  let html = render(["Berwaldhallen", "Universitetsaulan"])
  assert string.contains(html, "När och var")
  assert string.contains(html, "Berwaldhallen")
  assert string.contains(html, "Universitetsaulan")
}
