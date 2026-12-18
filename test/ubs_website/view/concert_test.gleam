import gleam/list
import gleam/option.{None, Some}
import gleam/string
import gleam/time/calendar
import lustre/element
import ubs_website/data/concert.{
  type Concert, Concert, Performance, Performances,
}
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
        Some(calendar.TimeOfDay(19, 0, 0, 0)),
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

fn in_year(slug: String, year: Int) -> Concert {
  Concert(
    slug:,
    performances: Performances(
      first: Performance(
        calendar.Date(year, calendar.May, 1),
        Some(calendar.TimeOfDay(19, 0, 0, 0)),
        "UKK",
      ),
      rest: [],
    ),
    ticket_url: None,
    image: None,
    swedish: entry.Text(title: slug, summary: None, body: ""),
    english: None,
  )
}

pub fn year_page_links_the_years_either_side_test() -> Nil {
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 4),
    )
  let concerts = [in_year("a", 2024), in_year("b", 2019), in_year("c", 2015)]
  let html =
    concert_view.year_view(site, Swedish, concerts, 2019)
    |> element.fragment
    |> element.to_string

  assert string.contains(html, "Konserter 2019")
  assert string.contains(html, "href=\"/konserter/2015/\"")
  assert string.contains(html, "href=\"/konserter/2024/\"")
  assert !string.contains(html, ">a</a>")
}

pub fn list_shows_whole_recent_years_and_links_every_year_test() -> Nil {
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 4),
    )
  // Five concerts in 2026 and two in 2025: the sixth is in 2025, so all of
  // 2025 shows, and 2019 is only linked.
  let concerts = [
    in_year("a26", 2026),
    in_year("b26", 2026),
    in_year("c26", 2026),
    in_year("d26", 2026),
    in_year("e26", 2026),
    in_year("a25", 2025),
    in_year("b25", 2025),
    in_year("a19", 2019),
  ]
  let html =
    concert_view.list_view(
      site,
      Swedish,
      entry.Text(title: "Konserter", summary: None, body: ""),
      concerts,
    )
    |> element.fragment
    |> element.to_string

  assert string.contains(html, ">a25</a>")
  assert string.contains(html, ">b25</a>")
  assert !string.contains(html, ">a19</a>")
  assert string.contains(html, "href=\"/konserter/2019/\"")
}

pub fn performance_without_time_shows_only_the_date_test() -> Nil {
  let concert =
    Concert(
      slug: "gavle",
      performances: Performances(
        first: Performance(
          calendar.Date(2019, calendar.June, 13),
          None,
          "Regementsparken, Gävle",
        ),
        rest: [],
      ),
      ticket_url: None,
      image: None,
      swedish: entry.Text(title: "Gävle", summary: None, body: ""),
      english: None,
    )
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 4),
    )
  let html =
    concert_view.detail_view(site, Swedish, concert)
    |> element.fragment
    |> element.to_string

  assert string.contains(
    html,
    "<time datetime=\"2019-06-13\">13 juni 2019</time>",
  )
}
