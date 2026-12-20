//// Recordings of the orchestra on YouTube ("Filmklipp"), one file per clip in
//// `content/videos/`, such as `2018-05-26-asphalt-cocktail.toml`.
////
//// ```toml
//// title = "Asphalt Cocktail"
//// composer = "John Mackey"
//// youtube = "P5ZY_G49oSc"
//// date = 2018-05-26
//// news = "2018-05-26-em-2018-bryssel"
//// featured = true
//// ```
////
//// `youtube` is the clip's ID, or its address as copied from YouTube.
//// `ensemble = "ubsi"` marks a clip by Uppsala Blåsarsinfonietta. `news`
//// names the news item the clip belongs to, by its file name without
//// `.sv.md`; the clip is then shown on that item too. `image` replaces the
//// thumbnail the build downloads from YouTube, for a clip whose own one is a
//// title card or otherwise unsuitable.

// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date}
import simplifile
import ubs_website/data/entry
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

pub type Video {
  Video(
    title: String,
    composer: Option(String),
    /// The YouTube video ID, such as `P5ZY_G49oSc`.
    youtube: String,
    /// When it was recorded, or put on YouTube if that isn't known.
    date: Date,
    ensemble: Ensemble,
    /// The slug of the news item the clip belongs to.
    news: Option(String),
    /// Our own thumbnail, in place of YouTube's.
    image: Option(String),
    /// Shown on the home page before clips that aren't.
    featured: Bool,
  )
}

/// Who plays in the clip. Uppsala Blåsarsinfonietta was the association's
/// second orchestra.
///
pub type Ensemble {
  Symphony
  Sinfonietta
}

// CONSTRUCTORS ----------------------------------------------------------------

/// Every clip, newest first, those on the same day by title. `news` is the
/// slugs of the news items a clip may name; any other is an error. Any file
/// other than `<name>.toml` is an error; hidden files are ignored.
///
pub fn load(
  directory: String,
  news: List(String),
) -> Result(List(Video), Error) {
  use files <- result.try(
    simplifile.read_directory(directory)
    |> result.map_error(error.ContentCouldNotBeListed(directory, _)),
  )
  use videos <- result.map(
    files
    |> list.filter(fn(file) { !string.starts_with(file, ".") })
    |> list.sort(string.compare)
    |> list.try_map(fn(file) {
      let path = filepath.join(directory, file)
      case string.ends_with(file, ".toml") {
        True -> read(path, news)
        False -> Error(error.ContentUnexpectedFile(path))
      }
    }),
  )

  list.sort(videos, fn(a, b) {
    calendar.naive_date_compare(b.date, a.date)
    |> order.lazy_break_tie(fn() { string.compare(a.title, b.title) })
  })
}

fn read(path: String, news_slugs: List(String)) -> Result(Video, Error) {
  use item <- result.try(entry.read_data(path))
  use title <- result.try(entry.string(item, "title"))
  use composer <- result.try(entry.optional_string(item, "composer"))
  use youtube <- result.try(entry.string(item, "youtube"))
  use youtube <- result.try(
    youtube_id(youtube)
    |> result.replace_error(error.ContentInvalidField(
      path,
      "youtube",
      "a YouTube video ID or address",
    )),
  )
  use date <- result.try(entry.date(item, "date"))
  use ensemble <- result.try(entry.optional_string(item, "ensemble"))
  use ensemble <- result.try(case ensemble {
    None | Some("ubs") -> Ok(Symphony)
    Some("ubsi") -> Ok(Sinfonietta)
    Some(_) -> Error(error.ContentInvalidField(path, "ensemble", "ubs or ubsi"))
  })
  use news <- result.try(entry.optional_string(item, "news"))
  use news <- result.try(case news {
    None -> Ok(None)
    Some(slug) ->
      case list.contains(news_slugs, slug) {
        True -> Ok(Some(slug))
        False ->
          Error(error.ContentInvalidField(
            path,
            "news",
            "the file name of a news item, without .sv.md",
          ))
      }
  })
  use image <- result.try(entry.optional_string(item, "image"))
  use featured <- result.try(entry.bool(item, "featured"))

  Ok(Video(
    title:,
    composer:,
    youtube:,
    date:,
    ensemble:,
    news:,
    image:,
    featured:,
  ))
}

/// The video ID from an ID or from an address such as
/// `https://www.youtube.com/watch?v=P5ZY_G49oSc` or
/// `https://youtu.be/P5ZY_G49oSc?t=12`.
///
pub fn youtube_id(text: String) -> Result(String, Nil) {
  let text = string.trim(text)
  let candidate = case
    string.contains(text, "youtube.com/"),
    string.split_once(text, "v=")
  {
    True, Ok(#(_, after)) -> after
    False, _ | True, Error(Nil) ->
      case string.split_once(text, "youtu.be/") {
        Ok(#(_, after)) -> after
        Error(Nil) ->
          case string.split_once(text, "/embed/") {
            Ok(#(_, after)) -> after
            Error(Nil) -> text
          }
      }
  }
  let id = string.slice(candidate, 0, 11)
  let rest = string.drop_start(candidate, 11)
  case
    string.length(id) == 11
    && list.all(string.to_graphemes(id), is_id_character)
    && { rest == "" || is_separator(rest) }
  {
    True -> Ok(id)
    False -> Error(Nil)
  }
}

fn is_id_character(character: String) -> Bool {
  string.contains(
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_",
    character,
  )
}

fn is_separator(rest: String) -> Bool {
  list.any(["&", "?", "#", "/"], fn(prefix) { string.starts_with(rest, prefix) })
}

// QUERIES ---------------------------------------------------------------------

/// The clips that belong to a news item.
///
pub fn for_news(videos: List(Video), slug: String) -> List(Video) {
  list.filter(videos, fn(video) { video.news == Some(slug) })
}

/// The YouTube IDs of the clips without an image of their own.
///
pub fn without_image(videos: List(Video)) -> List(String) {
  list.filter_map(videos, fn(video) {
    case video.image {
      Some(_) -> Error(Nil)
      None -> Ok(video.youtube)
    }
  })
}

/// The clips for the home page: the featured ones first, newest first, then
/// the newest of the rest, `count` in all.
///
pub fn for_home(videos: List(Video), count: Int) -> List(Video) {
  let #(featured, rest) = list.partition(videos, fn(video) { video.featured })
  list.take(list.append(featured, rest), count)
}
