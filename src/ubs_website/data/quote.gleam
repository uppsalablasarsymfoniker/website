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

import filepath
import gleam/int
import gleam/list
import gleam/option.{type Option}
import gleam/order
import gleam/result
import gleam/string
import simplifile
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

/// Every quote, newest first; quotes from the same year by name, then by
/// file name. Any file other than `<name>.toml` is an error rather than left
/// off the site; hidden files are ignored.
///
pub fn load(directory: String) -> Result(List(Quote), Error) {
  use files <- result.try(
    simplifile.read_directory(directory)
    |> result.map_error(error.ContentCouldNotBeListed(directory, _)),
  )
  let files =
    files
    |> list.filter(fn(file) { !string.starts_with(file, ".") })
    // By name without the extension, so `x.toml` comes before `x-2.toml`.
    |> list.sort(fn(a, b) {
      string.compare(filepath.strip_extension(a), filepath.strip_extension(b))
    })
  use quotes <- result.map(
    list.try_map(files, fn(file) {
      let path = filepath.join(directory, file)
      case string.ends_with(file, ".toml") {
        True -> read(path)
        False -> Error(error.ContentUnexpectedFile(path))
      }
    }),
  )

  list.sort(quotes, fn(a, b) {
    int.compare(b.year, a.year)
    |> order.lazy_break_tie(fn() { string.compare(a.name, b.name) })
  })
}

fn read(path: String) -> Result(Quote, Error) {
  use item <- result.try(entry.read_data(path))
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
