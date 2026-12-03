import gleam/list
import gleam/option.{None}
import gleam/time/calendar
import simplifile
import ubs_website/data/concert.{
  type Concert, Concert, Performance, Performances,
}
import ubs_website/data/entry
import ubs_website/error

fn concert(slug: String, days: List(Int)) -> Concert {
  let assert [first, ..rest] =
    list.map(days, fn(day) {
      Performance(
        calendar.Date(2026, calendar.November, day),
        calendar.TimeOfDay(19, 0, 0, 0),
        "UKK",
      )
    })
  let performances = Performances(first:, rest:)
  Concert(
    slug:,
    performances:,
    ticket_url: None,
    image: None,
    swedish: entry.Text(title: slug, summary: None, body: ""),
    english: None,
  )
}

const today = calendar.Date(2026, calendar.November, 25)

pub fn concert_is_upcoming_through_its_last_day_test() -> Nil {
  assert concert.status(concert("today", [25]), today) == concert.Upcoming
  assert concert.status(concert("run", [24, 26]), today) == concert.Upcoming
  assert concert.status(concert("yesterday", [24]), today) == concert.Past
}

pub fn upcoming_soonest_first_and_past_newest_first_test() -> Nil {
  let concerts = [
    concert("c", [28]),
    concert("a", [1]),
    concert("d", [26]),
    concert("b", [10]),
  ]

  assert concert.upcoming(concerts, today) |> list.map(fn(c) { c.slug })
    == ["d", "c"]
  assert concert.past(concerts, today) |> list.map(fn(c) { c.slug })
    == ["b", "a"]
}

pub fn concert_without_performances_fails_test() -> Nil {
  let directory = "build/test-content/no-performances"
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  let assert Ok(_) =
    simplifile.write(
      directory <> "/a.sv.md",
      "+++\ntitle = \"A\"\nperformances = []\n+++\n",
    )

  assert concert.load(directory)
    == Error(error.ContentMissingField(directory <> "/a.sv.md", "performances"))
}

pub fn venues_are_listed_once_in_order_test() -> Nil {
  let at = fn(day, venue) {
    Performance(
      calendar.Date(2022, calendar.May, day),
      calendar.TimeOfDay(19, 0, 0, 0),
      venue,
    )
  }
  let touring =
    Concert(
      ..concert("od", [14]),
      performances: Performances(first: at(14, "Berwaldhallen"), rest: [
        at(15, "Universitetsaulan"),
        at(15, "Universitetsaulan"),
      ]),
    )

  assert concert.venues(touring) == ["Berwaldhallen", "Universitetsaulan"]
}
