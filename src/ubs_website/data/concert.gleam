// IMPORTS ---------------------------------------------------------------------

import gleam/bool
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date, type TimeOfDay}
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// A concert, with one or more performances. Performances, tickets, and image
/// come from the Swedish file; the English translation only adds text.
///
pub type Concert {
  Concert(
    slug: String,
    performances: Performances,
    ticket_url: Option(String),
    image: Option(String),
    swedish: Text,
    english: Option(Text),
  )
}

/// One performance. A concert can play in several places, such as Stockholm
/// one evening and Uppsala the next, so each has its own venue.
///
pub type Performance {
  Performance(
    date: Date,
    /// Missing for a few old concerts whose time was never published.
    time: Option(TimeOfDay),
    venue: String,
  )
}

/// A concert's performances in time order. Split into the first and the rest
/// so there is always at least one: a concert without a performance cannot be
/// constructed.
///
pub type Performances {
  Performances(first: Performance, rest: List(Performance))
}

pub type Status {
  Upcoming
  Past
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(directory: String) -> Result(List(Concert), Error) {
  use collection <- result.try(entry.read_collection(directory))
  use translations <- list.try_map(collection)
  let source = translations.swedish
  use <- bool.guard(
    !starts_with_date(translations.slug),
    Error(error.ContentConcertNameWithoutDate(source.path)),
  )

  use tables <- result.try(entry.tables(source, "performances"))
  use performances <- result.try(
    list.try_map(tables, fn(table) {
      use #(date, time) <- result.try(entry.date_with_optional_time(
        table,
        "start",
      ))
      use venue <- result.try(entry.string(table, "venue"))
      Ok(Performance(date:, time:, venue:))
    }),
  )
  use ticket_url <- result.try(entry.optional_string(source, "ticket_url"))
  use image <- result.try(entry.optional_string(source, "image"))
  use swedish <- result.try(entry.text(source))
  use english <- result.try(entry.translation(translations.english, entry.text))

  let sorted = list.sort(performances, compare_performances)
  use performances <- result.try(case sorted {
    [first, ..rest] -> Ok(Performances(first:, rest:))
    [] -> Error(error.ContentMissingField(source.path, "performances"))
  })

  Ok(Concert(
    slug: translations.slug,
    performances:,
    ticket_url:,
    image:,
    swedish:,
    english:,
  ))
}

/// `YYYY-MM-DD-`, as the CMS names concert files. Year pages live at
/// `/konserter/<year>/`, so a slug like `2025` would overwrite one.
///
fn starts_with_date(slug: String) -> Bool {
  case string.split(slug, "-") {
    [year, month, day, _, ..] ->
      list.all([#(year, 4), #(month, 2), #(day, 2)], fn(part) {
        string.length(part.0) == part.1 && result.is_ok(int.parse(part.0))
      })
    _ -> False
  }
}

// QUERIES ---------------------------------------------------------------------

/// The concert's text in `language` when it has been translated, otherwise
/// in Swedish, together with the language returned.
///
pub fn text(concert: Concert, language: Language) -> #(Text, Language) {
  language.with_fallback(
    language,
    swedish: concert.swedish,
    english: concert.english,
  )
}

/// A concert stays upcoming through the day of its last performance.
///
pub fn status(concert: Concert, today: Date) -> Status {
  case calendar.naive_date_compare(last_performance(concert).date, today) {
    order.Lt -> Past
    order.Eq | order.Gt -> Upcoming
  }
}

/// Every performance, in time order.
///
pub fn performance_list(concert: Concert) -> List(Performance) {
  [concert.performances.first, ..concert.performances.rest]
}

/// The concert's venues in the order it first plays them, each once.
///
pub fn venues(concert: Concert) -> List(String) {
  performance_list(concert)
  |> list.map(fn(performance) { performance.venue })
  |> list.unique
}

pub fn last_performance(concert: Concert) -> Performance {
  list.last(concert.performances.rest)
  |> result.unwrap(concert.performances.first)
}

/// Upcoming concerts, soonest first.
///
pub fn upcoming(concerts: List(Concert), today: Date) -> List(Concert) {
  concerts
  |> list.filter(fn(concert) { status(concert, today) == Upcoming })
  |> list.sort(compare_first_performance)
}

/// Past concerts, most recent first.
///
pub fn past(concerts: List(Concert), today: Date) -> List(Concert) {
  concerts
  |> list.filter(fn(concert) { status(concert, today) == Past })
  |> list.sort(fn(a, b) { order.negate(compare_first_performance(a, b)) })
}

/// The years with past concerts, most recent first: one archive page each.
///
pub fn past_years(concerts: List(Concert), today: Date) -> List(Int) {
  past(concerts, today)
  |> list.map(year)
  |> list.unique
}

/// The year a concert belongs to: that of its first performance.
///
pub fn year(concert: Concert) -> Int {
  concert.performances.first.date.year
}

fn compare_first_performance(a: Concert, b: Concert) -> order.Order {
  compare_performances(a.performances.first, b.performances.first)
}

/// By date, then by time; a performance without a known time comes first on
/// its day.
///
pub fn compare_performances(a: Performance, b: Performance) -> order.Order {
  use <- order.lazy_break_tie(calendar.naive_date_compare(a.date, b.date))
  case a.time, b.time {
    None, None -> order.Eq
    None, Some(_) -> order.Lt
    Some(_), None -> order.Gt
    Some(a_time), Some(b_time) ->
      order.break_tie(
        int.compare(a_time.hours, b_time.hours),
        int.compare(a_time.minutes, b_time.minutes),
      )
  }
}
