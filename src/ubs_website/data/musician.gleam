//// A presentation a current member wrote about themselves, shown under "Möt
//// våra musiker" (docs/decisions/0020-no-member-list.md). One file per
//// musician in `content/musicians/`: the Swedish file holds the name and
//// photo; an English translation only adds text.
////
//// ```toml
//// +++
//// name = "Oskar Kåver"
//// instrument = "Eufonium"
//// image = "/images/musicians/oskar-kaver.webp"
//// +++
////
//// ## Hur länge har du varit med i UBS?
////
//// Ända sedan starten 2000.
//// ```

// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{type Option}
import gleam/result
import gleam/string
import ubs_website/data/entry.{type Entry}
import ubs_website/data/language.{type Language}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

pub type Musician {
  Musician(
    slug: String,
    name: String,
    image: Option(String),
    swedish: Presentation,
    english: Option(Presentation),
  )
}

/// The translatable part: what the musician plays and their answers, as HTML
/// rendered from the entry's Markdown.
///
pub type Presentation {
  Presentation(instrument: String, body: String)
}

// CONSTRUCTORS ----------------------------------------------------------------

/// Every musician, in alphabetical order by name.
///
pub fn load(directory: String) -> Result(List(Musician), Error) {
  use collection <- result.try(entry.read_collection(directory))
  use musicians <- result.map(
    list.try_map(collection, fn(translations) {
      let source = translations.swedish
      use name <- result.try(entry.string(source, "name"))
      use image <- result.try(entry.optional_string(source, "image"))
      use swedish <- result.try(read_presentation(source))
      use english <- result.try(entry.translation(
        translations.english,
        read_presentation,
      ))

      Ok(Musician(slug: translations.slug, name:, image:, swedish:, english:))
    }),
  )

  list.sort(musicians, fn(a, b) { string.compare(a.name, b.name) })
}

fn read_presentation(source: Entry) -> Result(Presentation, Error) {
  use instrument <- result.try(entry.string(source, "instrument"))
  Ok(Presentation(instrument:, body: entry.body_to_html(source)))
}

// QUERIES ---------------------------------------------------------------------

/// The presentation in `language` when it has been translated, otherwise in
/// Swedish, together with the language returned.
///
pub fn presentation(
  musician: Musician,
  language: Language,
) -> #(Presentation, Language) {
  language.with_fallback(
    language,
    swedish: musician.swedish,
    english: musician.english,
  )
}
