//// Checks `_redirects`, the file Cloudflare reads to send the old
//// WordPress addresses to their new pages (issue #14). Each line is
//// `<old path> <new path> [status]`; a line starting with `#` is a comment.
//// The check runs after the pages are written, so a line Cloudflare would
//// drop, a redirect to a page that was renamed or removed, or one that would
//// hide a page that now exists fails the build.
//// https://developers.cloudflare.com/workers/static-assets/redirects/

// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

pub type Redirect {
  Redirect(line: Int, source: String, target: String)
}

// CONSTANTS -------------------------------------------------------------------

/// The statuses Cloudflare accepts; it drops a line with any other.
///
const statuses = ["301", "302", "303", "307", "308", "200"]

// CONSTRUCTORS ----------------------------------------------------------------

/// The redirects in a `_redirects` file. Blank lines and comments are
/// skipped; any other line must have an old path, a new path, and optionally
/// a status, separated by whitespace.
///
pub fn parse(source: String) -> Result(List(Redirect), Error) {
  source
  |> string.split("\n")
  |> list.index_map(fn(text, index) { #(index + 1, string.trim(text)) })
  |> list.filter(fn(numbered) {
    numbered.1 != "" && !string.starts_with(numbered.1, "#")
  })
  |> list.try_map(fn(numbered) {
    let #(line, text) = numbered
    let parts =
      text
      |> string.replace("\t", " ")
      |> string.split(" ")
      |> list.filter(fn(part) { part != "" })
    case parts {
      [source, target] -> Ok(Redirect(line:, source:, target:))
      [source, target, status] ->
        case list.contains(statuses, status) {
          True -> Ok(Redirect(line:, source:, target:))
          False -> Error(error.RedirectMalformed(line))
        }
      _ -> Error(error.RedirectMalformed(line))
    }
  })
}

// CHECKS ----------------------------------------------------------------------

/// Every redirect in `<out>/_redirects` must lead to a page or file in `out`,
/// none may start from a page that exists, and no old address may be listed
/// twice. Targets on other sites, sources with a `*`, and targets with a
/// placeholder such as `:splat` are not checked against the pages.
///
pub fn check(out: String) -> Result(Nil, Error) {
  use source <- result.try(
    case simplifile.read(filepath.join(out, "_redirects")) {
      Ok(source) -> Ok(source)
      Error(simplifile.Enoent) -> Ok("")
      Error(reason) ->
        Error(error.ContentCouldNotBeRead("assets/_redirects", reason))
    },
  )
  use redirects <- result.try(parse(source))
  use _ <- result.try(unique(redirects))
  list.try_each(redirects, fn(redirect) {
    use _ <- result.try(
      case
        string.contains(redirect.source, "*") || !is_page(out, redirect.source)
      {
        True -> Ok(Nil)
        False -> Error(error.RedirectHidesPage(redirect.line, redirect.source))
      },
    )
    case
      external(redirect.target)
      || string.contains(redirect.target, ":")
      || exists(out, redirect.target)
    {
      True -> Ok(Nil)
      False ->
        Error(error.RedirectToMissingPage(redirect.line, redirect.target))
    }
  })
}

fn unique(redirects: List(Redirect)) -> Result(Nil, Error) {
  list.try_fold(redirects, set.new(), fn(seen, redirect) {
    case set.contains(seen, redirect.source) {
      True -> Error(error.RedirectDuplicate(redirect.line, redirect.source))
      False -> Ok(set.insert(seen, redirect.source))
    }
  })
  |> result.replace(Nil)
}

fn external(target: String) -> Bool {
  string.starts_with(target, "https://")
  || string.starts_with(target, "http://")
}

/// Whether a path names a written page or file. A `#fragment` or `?query` is
/// ignored, and `/x/` means `x/index.html`.
///
fn exists(out: String, path: String) -> Bool {
  let path = without_suffixes(path)
  let file = case string.ends_with(path, "/") {
    True -> path <> "index.html"
    False -> path
  }
  is_file(out, file)
}

/// Like `exists`, but `/x` without its slash also counts when `/x/` is a page:
/// Cloudflare follows a matching redirect before serving the page, so a
/// redirect from either form would hide it.
///
fn is_page(out: String, path: String) -> Bool {
  let path = without_suffixes(path)
  exists(out, path)
  || { !string.ends_with(path, "/") && is_file(out, path <> "/index.html") }
}

fn without_suffixes(path: String) -> String {
  let before = fn(text, separator) {
    string.split_once(text, separator)
    |> result.map(fn(parts) { parts.0 })
    |> result.unwrap(text)
  }
  path |> before("#") |> before("?")
}

fn is_file(out: String, path: String) -> Bool {
  simplifile.is_file(filepath.join(out, path)) == Ok(True)
}
