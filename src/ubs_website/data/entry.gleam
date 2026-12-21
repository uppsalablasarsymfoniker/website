// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date, type TimeOfDay}
import mork
import simplifile
import tom.{type Toml}
import ubs_website/data/language.{type Language}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// One content file: TOML fields and, for Markdown files, a Markdown body.
/// Sveltia CMS writes Markdown entries with `format: toml-frontmatter`, which
/// puts the fields between two `+++` lines.
///
pub type Entry {
  Entry(path: String, fields: Dict(String, Toml), body: String)
}

/// The translatable part of an entry: what a page, concert, or news item says.
/// The body is HTML rendered from the entry's Markdown.
///
pub type Text {
  Text(title: String, summary: Option(String), body: String)
}

/// A Swedish entry and, when someone has translated it, its English version.
///
pub type Translations {
  Translations(slug: String, swedish: Entry, english: Option(Entry))
}

// CONSTRUCTORS ----------------------------------------------------------------

/// Read a Markdown file with TOML front matter.
///
pub fn read(path: String) -> Result(Entry, Error) {
  use source <- result.try(
    simplifile.read(path)
    |> result.map_error(error.ContentCouldNotBeRead(path, _)),
  )

  parse(path, source)
}

pub fn parse(path: String, source: String) -> Result(Entry, Error) {
  use #(front_matter, body) <- result.try(split(path, source))
  use fields <- result.try(
    tom.parse(front_matter)
    |> result.map_error(error.ContentInvalidFrontMatter(path, _)),
  )

  Ok(Entry(path:, fields:, body: string.trim(body)))
}

/// Read a plain TOML data file, such as the quotes. The entry has no body.
///
pub fn read_data(path: String) -> Result(Entry, Error) {
  use source <- result.try(
    simplifile.read(path)
    |> result.map_error(error.ContentCouldNotBeRead(path, _)),
  )
  use fields <- result.try(
    tom.parse(source)
    |> result.map_error(error.ContentInvalidToml(path, _)),
  )

  Ok(Entry(path:, fields:, body: ""))
}

/// Read `<directory>/<name>.sv.md` and `<directory>/<name>.en.md`, both of
/// which must exist.
///
pub fn read_translated(
  directory: String,
  name: String,
) -> Result(language.Translated(Entry), Error) {
  use swedish <- result.try(read(path(directory, name, language.Swedish)))
  let english_path = path(directory, name, language.English)
  use english <- result.try(case simplifile.is_file(english_path) {
    Ok(True) -> read(english_path)
    Ok(False) -> Error(error.ContentMissingTranslation(english_path))
    Error(reason) -> Error(error.ContentCouldNotBeRead(english_path, reason))
  })

  Ok(language.Translated(swedish:, english:))
}

/// Read every entry in a collection folder. Each entry needs a Swedish file;
/// the English one is optional. Any other file, such as `concert.md`, is an
/// error rather than silently left off the site. Hidden files are ignored.
///
pub fn read_collection(directory: String) -> Result(List(Translations), Error) {
  use files <- result.try(list_files(directory, list.map(language.all, suffix)))
  let swedish = slugs(files, language.Swedish)
  let english = slugs(files, language.English)

  use _ <- result.try(
    list.try_each(english, fn(slug) {
      case list.contains(swedish, slug) {
        True -> Ok(Nil)
        False ->
          Error(
            error.ContentMissingSwedish(path(directory, slug, language.English)),
          )
      }
    }),
  )

  list.sort(swedish, string.compare)
  |> list.try_map(fn(slug) {
    use swedish <- result.try(read(path(directory, slug, language.Swedish)))
    use english <- result.try(case list.contains(english, slug) {
      True -> read(path(directory, slug, language.English)) |> result.map(Some)
      False -> Ok(None)
    })

    Ok(Translations(slug:, swedish:, english:))
  })
}

/// Read every `<name>.toml` in a folder of plain TOML files, such as the
/// quotes, ordered by name without the extension, so `x.toml` comes before
/// `x-2.toml`. Any other file is an error; hidden files are ignored.
///
pub fn read_data_collection(directory: String) -> Result(List(Entry), Error) {
  use files <- result.try(list_files(directory, [".toml"]))
  files
  |> list.sort(fn(a, b) {
    string.compare(filepath.strip_extension(a), filepath.strip_extension(b))
  })
  |> list.try_map(fn(file) { read_data(filepath.join(directory, file)) })
}

/// The visible files in a folder, each of which must end in one of
/// `suffixes`.
///
fn list_files(
  directory: String,
  suffixes: List(String),
) -> Result(List(String), Error) {
  use files <- result.try(
    simplifile.read_directory(directory)
    |> result.map_error(error.ContentCouldNotBeListed(directory, _)),
  )
  let files = list.filter(files, fn(file) { !string.starts_with(file, ".") })
  use _ <- result.map(
    list.try_each(files, fn(file) {
      case list.any(suffixes, fn(suffix) { string.ends_with(file, suffix) }) {
        True -> Ok(Nil)
        False ->
          Error(error.ContentUnexpectedFile(filepath.join(directory, file)))
      }
    }),
  )
  files
}

fn path(directory: String, name: String, language: Language) -> String {
  filepath.join(directory, name <> "." <> language.code(language) <> ".md")
}

fn suffix(language: Language) -> String {
  "." <> language.code(language) <> ".md"
}

fn slugs(files: List(String), language: Language) -> List(String) {
  let suffix = suffix(language)
  list.filter_map(files, fn(file) {
    case string.ends_with(file, suffix) {
      True -> Ok(string.drop_end(file, string.length(suffix)))
      False -> Error(Nil)
    }
  })
}

fn split(path: String, source: String) -> Result(#(String, String), Error) {
  case string.replace(source, "\r\n", "\n") {
    "+++\n+++" <> body -> Ok(#("", body))
    "+++\n" <> rest ->
      string.split_once(rest, "\n+++")
      |> result.replace_error(error.ContentMissingFrontMatter(path))
    _ -> Error(error.ContentMissingFrontMatter(path))
  }
}

// FIELDS ----------------------------------------------------------------------

/// A required text field. An empty string counts as missing, because the CMS
/// writes one when an editor clears a field.
///
pub fn string(entry: Entry, field: String) -> Result(String, Error) {
  required(entry, field, optional_string(entry, field))
}

pub fn optional_string(
  entry: Entry,
  field: String,
) -> Result(Option(String), Error) {
  use value <- result.map(
    optional(entry, field, "text", fn(toml) {
      case toml {
        tom.String(value) -> Ok(value)
        _ -> Error(Nil)
      }
    }),
  )
  case option.map(value, string.trim) {
    Some("") -> None
    trimmed -> trimmed
  }
}

/// A date, written either as a TOML date or as the date part of a date-time.
///
pub fn date(entry: Entry, field: String) -> Result(Date, Error) {
  required(
    entry,
    field,
    optional(entry, field, "a date", fn(toml) {
      case toml {
        tom.Date(date) | tom.DateTime(date:, ..) -> Ok(date)
        _ -> Error(Nil)
      }
    }),
  )
}

/// A date with an optional time: a TOML date-time, or a bare date when the
/// time isn't known, such as for an old concert.
///
pub fn date_with_optional_time(
  entry: Entry,
  field: String,
) -> Result(#(Date, Option(TimeOfDay)), Error) {
  required(
    entry,
    field,
    optional(entry, field, "a date, with or without a time", fn(toml) {
      case toml {
        tom.DateTime(date:, time:, ..) -> Ok(#(date, Some(time)))
        tom.Date(date) -> Ok(#(date, None))
        _ -> Error(Nil)
      }
    }),
  )
}

/// A list of tables, such as `[[quotes]]`, each read as its own entry. The
/// entries' paths name their position, so errors point at the right item.
///
pub fn tables(entry: Entry, field: String) -> Result(List(Entry), Error) {
  use tables <- result.map(
    optional(entry, field, "a list of items", fn(toml) {
      case toml {
        tom.ArrayOfTables(tables) -> Ok(tables)
        // The same list written inline: `field = [{ … }, { … }]`.
        tom.Array(values) ->
          list.try_map(values, fn(value) {
            case value {
              tom.InlineTable(fields) | tom.Table(fields) -> Ok(fields)
              _ -> Error(Nil)
            }
          })
        _ -> Error(Nil)
      }
    }),
  )
  tables
  |> option.unwrap([])
  |> list.index_map(fn(fields, index) {
    let path =
      entry.path <> " (" <> field <> " #" <> int.to_string(index + 1) <> ")"
    Entry(path:, fields:, body: "")
  })
}

/// A table, such as the home page's `[banner]`, read as its own entry so
/// errors name the field they come from.
///
pub fn table(entry: Entry, field: String) -> Result(Entry, Error) {
  required(entry, field, optional_table(entry, field))
}

/// An optional table, such as a news item's `[competition]`.
///
pub fn optional_table(
  entry: Entry,
  field: String,
) -> Result(Option(Entry), Error) {
  optional(entry, field, "a table", fn(toml) {
    case toml {
      tom.Table(fields) | tom.InlineTable(fields) ->
        Ok(Entry(path: entry.path <> " (" <> field <> ")", fields:, body: ""))
      _ -> Error(Nil)
    }
  })
}

/// A required whole number.
///
pub fn int(entry: Entry, field: String) -> Result(Int, Error) {
  required(entry, field, optional_int(entry, field))
}

pub fn optional_int(entry: Entry, field: String) -> Result(Option(Int), Error) {
  optional(entry, field, "a whole number", fn(toml) {
    case toml {
      tom.Int(value) -> Ok(value)
      _ -> Error(Nil)
    }
  })
}

/// An optional true/false field; missing means false.
///
pub fn bool(entry: Entry, field: String) -> Result(Bool, Error) {
  optional(entry, field, "true or false", fn(toml) {
    case toml {
      tom.Bool(value) -> Ok(value)
      _ -> Error(Nil)
    }
  })
  |> result.map(option.unwrap(_, False))
}

/// An optional number, written with or without decimals (`97` or `88.5`).
///
pub fn optional_number(
  entry: Entry,
  field: String,
) -> Result(Option(Float), Error) {
  optional(entry, field, "a number", fn(toml) {
    case toml {
      tom.Int(value) -> Ok(int.to_float(value))
      tom.Float(value) -> Ok(value)
      _ -> Error(Nil)
    }
  })
}

/// A field that may be left out. `decode` reads its value, failing when the
/// value is of the wrong type; `expected` names the right type in the error.
///
fn optional(
  entry: Entry,
  field: String,
  expected: String,
  decode: fn(Toml) -> Result(a, Nil),
) -> Result(Option(a), Error) {
  let invalid = error.ContentInvalidField(entry.path, field, expected)
  case tom.get(entry.fields, [field]) {
    Error(tom.NotFound(_)) -> Ok(None)
    Error(tom.WrongType(..)) -> Error(invalid)
    Ok(value) ->
      decode(value)
      |> result.map(Some)
      |> result.replace_error(invalid)
  }
}

fn required(
  entry: Entry,
  field: String,
  value: Result(Option(a), Error),
) -> Result(a, Error) {
  use value <- result.try(value)
  option.to_result(value, error.ContentMissingField(entry.path, field))
}

/// The entry's title, optional summary, and body.
///
pub fn text(entry: Entry) -> Result(Text, Error) {
  use title <- result.try(string(entry, "title"))
  use summary <- result.try(optional_string(entry, "summary"))

  Ok(Text(title:, summary:, body: body_to_html(entry)))
}

/// Decode an English translation, when there is one, the same way as the
/// Swedish entry, such as with `text`.
///
pub fn translation(
  english: Option(Entry),
  decode: fn(Entry) -> Result(a, Error),
) -> Result(Option(a), Error) {
  case english {
    Some(english) -> decode(english) |> result.map(Some)
    None -> Ok(None)
  }
}

// CONVERSIONS -----------------------------------------------------------------

/// The body rendered from Markdown to HTML.
///
pub fn body_to_html(entry: Entry) -> String {
  markdown_to_html(entry.body)
}

/// Markdown from a field rendered to HTML, the same way as a body.
///
pub fn markdown_to_html(markdown: String) -> String {
  mork.configure()
  |> mork.tables(True)
  |> mork.parse_with_options(markdown)
  |> mork.to_html
}
