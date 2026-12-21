// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{type Option}
import gleam/order
import gleam/result
import gleam/time/calendar.{type Date}
import ubs_website/data/competition.{type Competition}
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// A news item. The date, image and competition result come from the Swedish
/// file; the English translation only adds text.
///
pub type NewsItem {
  NewsItem(
    slug: String,
    date: Date,
    image: Option(String),
    /// Set when the item reports a competition; such items are also listed on
    /// the results page.
    competition: Option(Competition),
    /// More pictures, shown after the text.
    gallery: List(Picture),
    swedish: Text,
    english: Option(Text),
  )
}

/// A picture in a news item's gallery. The description is its alt text, so it
/// is required: a gallery picture carries content, unlike the lead image.
///
pub type Picture {
  Picture(path: String, description: String)
}

// CONSTRUCTORS ----------------------------------------------------------------

/// Every news item, newest first.
///
pub fn load(directory: String) -> Result(List(NewsItem), Error) {
  use collection <- result.try(entry.read_collection(directory))
  use items <- result.map(
    list.try_map(collection, fn(translations) {
      let source = translations.swedish
      use date <- result.try(entry.date(source, "date"))
      use image <- result.try(entry.optional_string(source, "image"))
      use competition <- result.try(competition.from_entry(source))
      use gallery <- result.try(gallery(source))
      use swedish <- result.try(entry.text(source))
      use english <- result.try(entry.translation(
        translations.english,
        entry.text,
      ))

      Ok(NewsItem(
        slug: translations.slug,
        date:,
        image:,
        competition:,
        gallery:,
        swedish:,
        english:,
      ))
    }),
  )

  list.sort(items, fn(a, b) {
    order.negate(calendar.naive_date_compare(a.date, b.date))
  })
}

fn gallery(source: entry.Entry) -> Result(List(Picture), Error) {
  use pictures <- result.try(entry.tables(source, "gallery"))
  list.try_map(pictures, fn(picture) {
    use path <- result.try(entry.string(picture, "image"))
    use description <- result.try(entry.string(picture, "alt"))
    Ok(Picture(path:, description:))
  })
}

// QUERIES ---------------------------------------------------------------------

/// The item's text in `language` when it has been translated, otherwise in
/// Swedish, together with the language returned.
///
pub fn text(item: NewsItem, language: Language) -> #(Text, Language) {
  language.with_fallback(language, swedish: item.swedish, english: item.english)
}
