import gleam/list
import gleam/option.{None, Some}
import gleam/string
import gleam/time/calendar
import ubs_website/data/concert.{Concert, Performance, Performances}
import ubs_website/data/entry
import ubs_website/data/language.{English, Swedish}
import ubs_website/meta/calendar as feed
import ubs_website/site.{type Site}

fn site() -> Site {
  site.new(
    url: "https://example.org",
    analytics_token: None,
    today: calendar.Date(2027, calendar.January, 30),
  )
}

fn concert() -> concert.Concert {
  Concert(
    slug: "2027-01-29-kalaset",
    performances: Performances(
      first: Performance(
        calendar.Date(2027, calendar.January, 29),
        Some(calendar.TimeOfDay(19, 0, 0, 0)),
        "UKK",
      ),
      rest: [
        Performance(
          calendar.Date(2027, calendar.January, 30),
          Some(calendar.TimeOfDay(15, 0, 0, 0)),
          "Uppsala Konsert & Kongress",
        ),
        Performance(
          calendar.Date(2027, calendar.January, 30),
          Some(calendar.TimeOfDay(19, 0, 0, 0)),
          "Uppsala Konsert & Kongress",
        ),
        Performance(calendar.Date(2027, calendar.February, 2), None, "Gävle"),
      ],
    ),
    ticket_url: None,
    image: None,
    swedish: entry.Text(
      title: "Kalaset",
      summary: Some("Sång, dans; och blås"),
      body: "",
    ),
    english: None,
  )
}

/// The feed's lines, with folded lines joined again.
///
fn lines(text: String) -> List(String) {
  text |> string.replace("\r\n ", "") |> string.split("\r\n")
}

pub fn feed_has_every_performance_from_today_test() -> Nil {
  let text = feed.feed(site(), Swedish, [concert()])
  // The performance on the 29th is over; the three from the 30th are not.
  assert list.count(lines(text), fn(line) { line == "BEGIN:VEVENT" }) == 3
  assert string.contains(
    text,
    "DTSTART;TZID=Europe/Stockholm:20270130T150000\r\nDURATION:PT2H",
  )
  assert !string.contains(text, "20270129T190000")
}

pub fn performance_without_a_time_is_all_day_test() -> Nil {
  let text = feed.feed(site(), Swedish, [concert()])
  assert string.contains(text, "DTSTART;VALUE=DATE:20270202\r\nSUMMARY")
}

pub fn each_performance_has_its_own_uid_test() -> Nil {
  let uids =
    feed.feed(site(), Swedish, [concert()])
    |> lines
    |> list.filter(fn(line) { string.starts_with(line, "UID:") })
  assert list.length(uids) == 3
  assert list.unique(uids) == uids
  assert list.contains(uids, "UID:2027-01-29-kalaset-20270130-1@example.org")
}

pub fn feed_is_the_same_in_both_languages_apart_from_names_test() -> Nil {
  let english = feed.feed(site(), English, [concert()])
  assert string.contains(
    english,
    "X-WR-CALNAME:Uppsala Blåsarsymfoniker – concerts",
  )
  assert string.contains(
    english,
    "URL:https://example.org/en/concerts/2027-01-29-kalaset/",
  )
}

pub fn text_is_escaped_test() -> Nil {
  assert feed.escape("Sång, dans; och\nblås \\ mer")
    == "Sång\\, dans\\; och\\nblås \\\\ mer"
}

pub fn long_lines_fold_at_75_bytes_test() -> Nil {
  let folded = feed.fold("SUMMARY:" <> string.repeat("å", 50))
  let assert [first, second] = string.split(folded, "\r\n")
  // "SUMMARY:" is 8 bytes and each "å" 2, so 33 fit on the first line.
  assert first == "SUMMARY:" <> string.repeat("å", 33)
  assert second == " " <> string.repeat("å", 17)
  assert feed.fold("SHORT:line") == "SHORT:line"
}

pub fn subscribe_url_uses_webcal_test() -> Nil {
  assert feed.subscribe_url(site(), Swedish)
    == "webcal://example.org/konserter/kalender.ics"
}

pub fn uid_survives_a_new_time_or_venue_test() -> Nil {
  let uids = fn(concert) {
    feed.feed(site(), Swedish, [concert])
    |> lines
    |> list.filter(fn(line) { string.starts_with(line, "UID:") })
  }
  let base = concert()
  let assert Performances(first:, rest: [second, ..later]) = base.performances
  let moved =
    Concert(
      ..base,
      performances: Performances(first:, rest: [
        Performance(
          ..second,
          time: Some(calendar.TimeOfDay(16, 0, 0, 0)),
          venue: "Missionskyrkan",
        ),
        ..later
      ]),
    )
  assert uids(moved) == uids(base)
}

pub fn events_are_soonest_first_test() -> Nil {
  let starts =
    feed.feed(site(), Swedish, [concert()])
    |> lines
    |> list.filter(fn(line) {
      string.starts_with(line, "DTSTART;TZID=")
      || string.starts_with(line, "DTSTART;VALUE=")
    })
  assert starts
    == [
      "DTSTART;TZID=Europe/Stockholm:20270130T150000",
      "DTSTART;TZID=Europe/Stockholm:20270130T190000",
      "DTSTART;VALUE=DATE:20270202",
    ]
}
