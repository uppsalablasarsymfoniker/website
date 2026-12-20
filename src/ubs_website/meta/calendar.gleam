//// A calendar feed (iCalendar, RFC 5545) of every upcoming performance, one
//// per language, that visitors subscribe to from the concerts page (issue
//// #23). The site is rebuilt daily, so a performance leaves the feed the day
//// after it.

// IMPORTS ---------------------------------------------------------------------

import gleam/bit_array
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order
import gleam/string
import gleam/time/calendar.{type Date, type TimeOfDay}
import ubs_website/data/concert.{type Concert, type Performance}
import ubs_website/data/language.{type Language}
import ubs_website/route
import ubs_website/site.{type Site}

// CONSTANTS -------------------------------------------------------------------

/// Performance times are local times in Uppsala.
///
const time_zone = "Europe/Stockholm"

/// Central European Time, with summer time from the last Sunday in March to
/// the last Sunday in October. Calendars that don't know the zone by name
/// read it from here.
///
const time_zone_rules = [
  "BEGIN:VTIMEZONE", "TZID:Europe/Stockholm", "BEGIN:DAYLIGHT",
  "TZOFFSETFROM:+0100", "TZOFFSETTO:+0200", "TZNAME:CEST",
  "DTSTART:19700329T020000", "RRULE:FREQ=YEARLY;BYMONTH=3;BYDAY=-1SU",
  "END:DAYLIGHT", "BEGIN:STANDARD", "TZOFFSETFROM:+0200", "TZOFFSETTO:+0100",
  "TZNAME:CET", "DTSTART:19701025T030000",
  "RRULE:FREQ=YEARLY;BYMONTH=10;BYDAY=-1SU", "END:STANDARD", "END:VTIMEZONE",
]

/// How long a performance with a start time is shown in the calendar. The
/// content doesn't record when a concert ends; most last about two hours.
///
const duration = "PT2H"

// QUERIES ---------------------------------------------------------------------

/// Where the feed is published, from the site root.
///
pub fn path(language: Language) -> String {
  route.path(route.Concerts, language)
  <> language.pick(language, swedish: "kalender.ics", english: "calendar.ics")
}

/// The address calendar apps subscribe to: `webcal:` makes a click on it
/// offer a subscription instead of a one-off download.
///
pub fn subscribe_url(site: Site, language: Language) -> String {
  let url = site.url <> path(language)
  case url {
    "https://" <> rest | "http://" <> rest -> "webcal://" <> rest
    _ -> url
  }
}

// CONSTRUCTORS ----------------------------------------------------------------

/// The feed for one language: every performance of an upcoming concert that
/// is today or later, soonest first.
///
pub fn feed(site: Site, language: Language, concerts: List(Concert)) -> String {
  let events =
    concert.upcoming(concerts, site.today)
    |> list.flat_map(fn(concert) {
      concert.performance_list(concert)
      |> numbered
      |> list.filter(fn(performance) {
        calendar.naive_date_compare({ performance.0 }.date, site.today)
        != order.Lt
      })
      |> list.map(fn(performance) { #(concert, performance.0, performance.1) })
    })
    |> list.sort(fn(a, b) { compare_start(a.1, b.1) })
    |> list.flat_map(fn(found) {
      let #(concert, performance, number) = found
      event(site, language, concert, performance, number)
    })

  [
    "BEGIN:VCALENDAR",
    "VERSION:2.0",
    "PRODID:-//Uppsala Blåsarsymfoniker//Konserter//SV",
    "CALSCALE:GREGORIAN",
    "METHOD:PUBLISH",
    "X-WR-CALNAME:"
      <> escape(language.pick(
      language,
      swedish: "Uppsala Blåsarsymfoniker – konserter",
      english: "Uppsala Blåsarsymfoniker – concerts",
    )),
    "X-WR-TIMEZONE:" <> time_zone,
    "REFRESH-INTERVAL;VALUE=DURATION:PT12H",
    "X-PUBLISHED-TTL:PT12H",
    ..list.append(time_zone_rules, list.append(events, ["END:VCALENDAR"]))
  ]
  |> list.map(fold)
  |> string.join("\r\n")
  |> string.append("\r\n")
}

/// Each performance with its number among the concert's performances on the
/// same day, counting from 1.
///
fn numbered(performances: List(Performance)) -> List(#(Performance, Int)) {
  list.index_map(performances, fn(performance, index) {
    let earlier =
      list.take(performances, index)
      |> list.count(fn(other) { other.date == performance.date })
    #(performance, earlier + 1)
  })
}

/// By date, then by time; a performance without a time comes first on its day.
///
fn compare_start(a: Performance, b: Performance) -> order.Order {
  use <- order.lazy_break_tie(calendar.naive_date_compare(a.date, b.date))
  case a.time, b.time {
    None, None -> order.Eq
    None, Some(_) -> order.Lt
    Some(_), None -> order.Gt
    Some(a), Some(b) ->
      int.compare(a.hours * 60 + a.minutes, b.hours * 60 + b.minutes)
  }
}

fn event(
  site: Site,
  language: Language,
  concert: Concert,
  performance: Performance,
  number: Int,
) -> List(String) {
  let #(text, _) =
    language.with_fallback(
      language,
      swedish: concert.swedish,
      english: concert.english,
    )
  let page = route.url(site, route.Concert(concert.slug), language)
  let start = case performance.time {
    Some(time) -> [
      "DTSTART;TZID=" <> time_zone <> ":" <> date_time(performance.date, time),
      "DURATION:" <> duration,
    ]
    None -> ["DTSTART;VALUE=DATE:" <> date(performance.date)]
  }

  list.flatten([
    [
      "BEGIN:VEVENT",
      "UID:" <> uid(site, concert, performance, number),
      "DTSTAMP:" <> date(site.today) <> "T000000Z",
    ],
    start,
    [
      "SUMMARY:" <> escape(text.title),
      "LOCATION:" <> escape(performance.venue),
    ],
    case text.summary {
      Some(summary) -> [
        "DESCRIPTION:" <> escape(summary <> "\n\n" <> page),
      ]
      None -> ["DESCRIPTION:" <> escape(page)]
    },
    ["URL:" <> page, "END:VEVENT"],
  ])
}

/// The concert, the day and the performance's number that day: the same in
/// every build and both languages, and unchanged when an editor moves the
/// time or the venue, so a calendar updates the event rather than adding
/// another.
///
fn uid(
  site: Site,
  concert: Concert,
  performance: Performance,
  number: Int,
) -> String {
  let host = case site.url {
    "https://" <> rest | "http://" <> rest -> rest
    other -> other
  }
  concert.slug
  <> "-"
  <> date(performance.date)
  <> "-"
  <> int.to_string(number)
  <> "@"
  <> host
}

// FORMATTING ------------------------------------------------------------------

fn date(day: Date) -> String {
  pad(day.year, 4)
  <> pad(calendar.month_to_int(day.month), 2)
  <> pad(day.day, 2)
}

fn date_time(day: Date, time: TimeOfDay) -> String {
  date(day) <> "T" <> pad(time.hours, 2) <> pad(time.minutes, 2) <> "00"
}

fn pad(number: Int, width: Int) -> String {
  string.pad_start(int.to_string(number), width, "0")
}

/// Backslashes, commas, semicolons and line breaks are escaped in text.
///
pub fn escape(text: String) -> String {
  text
  |> string.replace("\\", "\\\\")
  |> string.replace(";", "\\;")
  |> string.replace(",", "\\,")
  |> string.replace("\r\n", "\\n")
  |> string.replace("\r", "\\n")
  |> string.replace("\n", "\\n")
}

/// Lines longer than 75 bytes continue on the next line after a space. The
/// limit is in bytes, so a line never breaks inside a multi-byte character.
///
pub fn fold(line: String) -> String {
  fold_graphemes(string.to_graphemes(line), "", 0, [], 75)
}

fn fold_graphemes(
  rest: List(String),
  current: String,
  size: Int,
  done: List(String),
  limit: Int,
) -> String {
  case rest {
    [] -> list.reverse([current, ..done]) |> string.join("\r\n ")
    [character, ..rest] -> {
      let bytes = bit_array.byte_size(bit_array.from_string(character))
      case size + bytes > limit {
        // Continuation lines start with a space, which counts toward 75.
        True -> fold_graphemes(rest, character, bytes, [current, ..done], 74)
        False ->
          fold_graphemes(rest, current <> character, size + bytes, done, limit)
      }
    }
  }
}
