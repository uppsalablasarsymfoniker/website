//// What musicians, conductors and adjudicators have said about the orchestra
//// ("Sagt om oss"), kept in `content/quotes.toml` in the order they are
//// shown. Each quote stays in the language it was said in.
////
//// ```toml
//// [[quotes]]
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

import gleam/list
import gleam/option.{type Option}
import gleam/result
import ubs_website/data/entry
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

pub fn load(path: String) -> Result(List(Quote), Error) {
  use data <- result.try(entry.read_data(path))
  use items <- result.try(entry.tables(data, "quotes"))
  use item <- list.try_map(items)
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
  use year <- result.try(entry.optional_int(item, "year"))
  use year <- result.try(option.to_result(
    year,
    error.ContentMissingField(item.path, "year"),
  ))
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
