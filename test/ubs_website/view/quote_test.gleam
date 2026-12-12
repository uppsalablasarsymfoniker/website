import gleam/option.{None, Some}
import gleam/string
import gleam/time/calendar
import lustre/element
import ubs_website/data/language.{English, Swedish}
import ubs_website/data/quote.{Quote}
import ubs_website/site
import ubs_website/view/quote as quote_view

fn render(language, quote) -> String {
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 12),
    )
  quote_view.all_view(site, language, [quote])
  |> element.to_string
}

fn danish() -> quote.Quote {
  Quote(
    name: "Lennart",
    role: "domare",
    role_english: None,
    text: "Et orkester",
    language: "da",
    year: 2019,
    portrait: None,
    featured: False,
  )
}

pub fn quote_in_another_language_is_marked_test() -> Nil {
  let html = render(Swedish, danish())

  assert string.contains(html, "<blockquote lang=\"da\">")
  assert string.contains(html, "”Et orkester”")
}

pub fn swedish_role_is_marked_on_an_english_page_test() -> Nil {
  assert string.contains(
    render(English, danish()),
    "<span lang=\"sv\">domare</span>",
  )
  let html = render(English, Quote(..danish(), role_english: Some("judge")))
  assert string.contains(html, "judge</span>")
  assert !string.contains(html, "lang=\"sv\">judge")
}

pub fn only_featured_quotes_on_the_home_page_test() -> Nil {
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 12),
    )
  assert quote_view.featured_view(site, Swedish, [danish()]) == Error(Nil)
}
