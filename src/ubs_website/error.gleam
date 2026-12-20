// IMPORTS ---------------------------------------------------------------------

import gleam/int
import gleam/string
import simplifile
import tom

// TYPES -----------------------------------------------------------------------

/// Everything the build can fail on. Content variants carry the file path so
/// an editor can find the problem from the CI log alone.
///
pub type Error {
  ContentCouldNotBeListed(directory: String, reason: simplifile.FileError)
  ContentCouldNotBeRead(path: String, reason: simplifile.FileError)
  ContentMissingFrontMatter(path: String)
  ContentInvalidFrontMatter(path: String, reason: tom.ParseError)
  ContentInvalidToml(path: String, reason: tom.ParseError)
  ContentUnexpectedFile(path: String)
  ContentMissingField(path: String, field: String)
  ContentInvalidField(path: String, field: String, expected: String)
  ContentMissingTranslation(path: String)
  ContentMissingSwedish(path: String)
  ContentConcertNameWithoutDate(path: String)
  /// A line in `assets/_redirects` that isn't `<old> <new> [status]`.
  RedirectMalformed(line: Int)
  /// An old address listed twice; Cloudflare would only use the first.
  RedirectDuplicate(line: Int, source: String)
  /// A line in `assets/_redirects` that points at a page the build didn't
  /// write.
  RedirectToMissingPage(line: Int, target: String)
  /// A line in `assets/_redirects` whose old address is now a page of its
  /// own, which the redirect would hide.
  RedirectHidesPage(line: Int, source: String)
  /// libvips could not read or resize an image (`ubs_website/image`).
  ImageCouldNotBeRead(path: String, message: String)
  /// No size of a YouTube clip's thumbnail could be downloaded
  /// (`ubs_website/image`).
  ThumbnailCouldNotBeDownloaded(youtube: String)
  OutputCouldNotBeCleared(path: String, reason: simplifile.FileError)
  OutputCouldNotBeWritten(path: String, reason: simplifile.FileError)
  AssetsCouldNotBeCopied(reason: simplifile.FileError)
  StylesCouldNotBeBuilt(reason: String)
}

// CONVERSIONS -----------------------------------------------------------------

pub fn to_string(error: Error) -> String {
  case error {
    ContentCouldNotBeListed(directory:, reason:) ->
      "Could not list "
      <> directory
      <> ": "
      <> simplifile.describe_error(reason)
    ContentCouldNotBeRead(path:, reason:) ->
      "Could not read " <> path <> ": " <> simplifile.describe_error(reason)
    ContentMissingFrontMatter(path:) ->
      path <> " must start with front matter between two `+++` lines."
    ContentInvalidFrontMatter(path:, reason:) ->
      path <> " has invalid front matter: " <> parse_error_to_string(reason)
    ContentInvalidToml(path:, reason:) ->
      path <> " is not valid TOML: " <> parse_error_to_string(reason)
    ContentUnexpectedFile(path:) ->
      path
      <> " is not named <name>.sv.md or <name>.en.md, so it would not appear on the site."
    ContentMissingField(path:, field:) ->
      path <> " is missing the required field `" <> field <> "`."
    ContentInvalidField(path:, field:, expected:) ->
      path <> ": the field `" <> field <> "` should be " <> expected <> "."
    ContentMissingTranslation(path:) ->
      "The English translation "
      <> path
      <> " is missing. General pages need both languages."
    ContentMissingSwedish(path:) ->
      path
      <> " has no Swedish version. Swedish is required; English is optional."
    ContentConcertNameWithoutDate(path:) ->
      path
      <> " must be named after its first date, like 2027-01-30-januarikalaset.sv.md."
    RedirectMalformed(line:) ->
      "assets/_redirects, line "
      <> int.to_string(line)
      <> " should be `<old path> <new path> <status>`, with status 301, 302, 303, 307, 308 or 200."
    RedirectDuplicate(line:, source:) ->
      "assets/_redirects, line "
      <> int.to_string(line)
      <> ": "
      <> source
      <> " is already redirected on an earlier line."
    RedirectToMissingPage(line:, target:) ->
      "assets/_redirects, line "
      <> int.to_string(line)
      <> ": "
      <> target
      <> " is not a page on the site."
    RedirectHidesPage(line:, source:) ->
      "assets/_redirects, line "
      <> int.to_string(line)
      <> ": "
      <> source
      <> " is a page on the site now, so it must not be redirected."
    ThumbnailCouldNotBeDownloaded(youtube:) ->
      "no thumbnail of YouTube clip "
      <> youtube
      <> " could be downloaded from i.ytimg.com; check the clip is public"
    ImageCouldNotBeRead(path:, message:) ->
      path
      <> " could not be read or resized with libvips (brew install vips, or apt install libvips-tools): "
      <> string.trim(message)
    OutputCouldNotBeCleared(path:, reason:) ->
      "Could not remove the previous build in "
      <> path
      <> ": "
      <> simplifile.describe_error(reason)
    OutputCouldNotBeWritten(path:, reason:) ->
      "Could not write " <> path <> ": " <> simplifile.describe_error(reason)
    AssetsCouldNotBeCopied(reason:) ->
      "Could not copy assets: " <> simplifile.describe_error(reason)
    StylesCouldNotBeBuilt(reason:) -> "Tailwind failed: " <> reason
  }
}

fn parse_error_to_string(error: tom.ParseError) -> String {
  case error {
    tom.Unexpected(got:, expected:) ->
      "expected " <> expected <> " but found " <> string.inspect(got)
    tom.KeyAlreadyInUse(key:) ->
      "the key `" <> string.join(key, ".") <> "` appears more than once"
  }
}
