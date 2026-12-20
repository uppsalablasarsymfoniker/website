// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/list
import gleam/result
import ubs_website/data/concert.{type Concert}
import ubs_website/data/musician.{type Musician}
import ubs_website/data/news.{type NewsItem}
import ubs_website/data/page.{type Pages}
import ubs_website/data/quote.{type Quote}
import ubs_website/data/settings.{type Settings}
import ubs_website/data/video.{type Video}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// Everything in the `content/` folder, read and checked.
///
pub type Content {
  Content(
    pages: Pages,
    concerts: List(Concert),
    news: List(NewsItem),
    musicians: List(Musician),
    quotes: List(Quote),
    videos: List(Video),
    settings: Settings,
  )
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(root: String) -> Result(Content, Error) {
  use pages <- result.try(page.load(filepath.join(root, "pages")))
  use concerts <- result.try(concert.load(filepath.join(root, "concerts")))
  use news <- result.try(news.load(filepath.join(root, "news")))
  use musicians <- result.try(musician.load(filepath.join(root, "musicians")))
  use quotes <- result.try(quote.load(filepath.join(root, "quotes")))
  use videos <- result.try(video.load(
    filepath.join(root, "videos"),
    list.map(news, fn(item) { item.slug }),
  ))
  use settings <- result.try(
    settings.load(filepath.join(root, "settings.toml")),
  )

  Ok(Content(pages:, concerts:, news:, musicians:, quotes:, videos:, settings:))
}
