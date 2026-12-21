//// What musicians, conductors and adjudicators have said about the orchestra
//// ("Sagt om oss"), one file per quote in `content/quotes/`, such as
//// `2016-nils-landgren.toml`. Each quote stays in the language it was said in.
////
//// ```toml
//// name = "Nils Landgren"
//// role = "trombonist och sångare"
//// role_en = "trombonist and singer"
//// text = "Att få jobba med Uppsala Blåsarsymfoniker var en stor upplevelse …"
//// language = "sv"
//// year = 2016
//// portrait = "/images/quotes/nils-landgren.webp"
//// featured = true
//// ```

// IMPORTS ---------------------------------------------------------------------

import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/order
import gleam/result
import gleam/string
import ubs_website/data/entry.{type Entry}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

pub type Quote {
  Quote(
    name: String,
    role: String,
    /// The role in English; the Swedish one is shown when it is missing.
    role_english: Option(String),
    text: String,
    /// The language the quote is in, as a language code (`sv`, `en`, `da`).
    language: String,
    year: Int,
    portrait: Option(String),
    /// Shown on the home page as well as on the about page.
    featured: Bool,
  )
}

// CONSTANTS -------------------------------------------------------------------

/// The languages a quote can be in, as the CMS offers them.
///
pub const languages = ["sv", "en", "da", "no", "de"]

// CONSTRUCTORS ----------------------------------------------------------------

/// Every quote, newest first; quotes from the same year by name, then by
/// file name.
///
pub fn load(directory: String) -> Result(List(Quote), Error) {
  use entries <- result.try(entry.read_data_collection(directory))
  use quotes <- result.map(list.try_map(entries, from_entry))

  list.sort(quotes, fn(a, b) {
    int.compare(b.year, a.year)
    |> order.lazy_break_tie(fn() { string.compare(a.name, b.name) })
  })
}

fn from_entry(item: Entry) -> Result(Quote, Error) {
  use name <- result.try(entry.string(item, "name"))
  use role <- result.try(entry.string(item, "role"))
  use role_english <- result.try(entry.optional_string(item, "role_en"))
  use text <- result.try(entry.string(item, "text"))
  use language <- result.try(entry.string(item, "language"))
  use language <- result.try(case list.contains(languages, language) {
    True -> Ok(language)
    False ->
      Error(error.ContentInvalidField(
        item.path,
        "language",
        "one of sv, en, da, no or de",
      ))
  })
  use year <- result.try(entry.int(item, "year"))
  use portrait <- result.try(entry.optional_string(item, "portrait"))
  use featured <- result.try(entry.bool(item, "featured"))

  Ok(Quote(
    name:,
    role:,
    role_english:,
    text:,
    language:,
    year:,
    portrait:,
    featured:,
  ))
}
