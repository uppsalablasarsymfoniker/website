import gleam/list
import gleam/option.{None, Some}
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
        Some(calendar.TimeOfDay(19, 0, 0, 0)),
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
      directory <> "/2027-01-30-a.sv.md",
      "+++\ntitle = \"A\"\nperformances = []\n+++\n",
    )

  assert concert.load(directory)
    == Error(error.ContentMissingField(
      directory <> "/2027-01-30-a.sv.md",
      "performances",
    ))
}

pub fn concert_named_without_its_date_fails_test() -> Nil {
  let directory = "build/test-content/no-date"
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  let assert Ok(_) =
    simplifile.write(
      directory <> "/2025.sv.md",
      "+++\ntitle = \"A\"\n[[performances]]\nstart = 2025-05-01T19:00:00\nvenue = \"UKK\"\n+++\n",
    )

  assert concert.load(directory)
    == Error(error.ContentConcertNameWithoutDate(directory <> "/2025.sv.md"))
}

pub fn venues_are_listed_once_in_order_test() -> Nil {
  let at = fn(day, venue) {
    Performance(
      calendar.Date(2022, calendar.May, day),
      Some(calendar.TimeOfDay(19, 0, 0, 0)),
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

pub fn past_years_are_newest_first_and_unique_test() -> Nil {
  let on = fn(slug, year) {
    let base = concert(slug, [1])
    let first =
      Performance(
        ..base.performances.first,
        date: calendar.Date(year, calendar.March, 1),
      )
    Concert(..base, performances: Performances(first:, rest: []))
  }
  let concerts = [on("a", 2019), on("b", 2024), on("c", 2019), on("d", 2027)]

  assert concert.past_years(concerts, today) == [2024, 2019]
}

pub fn performance_time_may_be_left_out_test() -> Nil {
  let directory = "build/test-content/concerts-without-time"
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  let assert Ok(_) =
    simplifile.write(
      directory <> "/2019-06-13-gavle.sv.md",
      "+++\ntitle = \"Gävle\"\n\n[[performances]]\nstart = 2019-06-13\nvenue = \"Regementsparken, Gävle\"\n+++\nText",
    )

  let assert Ok([gavle]) = concert.load(directory)
  assert gavle.performances.first.time == None
  assert gavle.performances.first.date == calendar.Date(2019, calendar.June, 13)
}
