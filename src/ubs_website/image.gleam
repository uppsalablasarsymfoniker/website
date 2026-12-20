//// Smaller copies of the site's photos and posters, so a phone doesn't load
//// a 1600px image to show it 360px wide (issue #29). The build calls libvips
//// (`vipsheader`, `vipsthumbnail`; `brew install vips`, or `libvips-tools`
//// on Ubuntu) for each image in the folders below, writes WebP copies in a
//// few widths, and records every image's size so `<img>` can carry `width`,
//// `height`, `srcset` and `sizes`. Copies are kept in `build/images/` under
//// a hash of their image, and only remade when the image's bytes change.
////
//// Video clips without a thumbnail of their own get YouTube's, downloaded
//// once with `curl` into the same cache (see `process_youtube`).

// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/bit_array
import gleam/crypto
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set
import gleam/string
import shellout
import simplifile
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// An image's size, and the widths of the smaller copies made of it.
///
pub type Image {
  Image(width: Int, height: Int, copies: List(Int))
}

/// Images by their path from the site root, such as
/// `/images/concerts/2027-01-30-januarikalaset.webp`.
///
pub type Images =
  Dict(String, Image)

// CONSTANTS -------------------------------------------------------------------

/// The folders under `assets/images/` whose images get copies. The logos are
/// SVG, and the quote portraits are already tiny. `home` holds the home
/// page's banner photo.
///
const folders = ["concerts", "news", "musicians", "press", "videos", "home"]

/// The copies' widths. A copy is only made when the image is wider.
///
pub const widths = [480, 800, 1200, 1600]

/// YouTube's thumbnails, largest first. Not every clip has the larger ones.
/// `sddefault` and `hqdefault` are 4:3, with black bars above and below the
/// 16:9 picture.
///
const youtube_qualities = ["maxresdefault", "sddefault", "hqdefault"]

// BUILD -----------------------------------------------------------------------

/// Read every image under `<assets>/images/<folder>/`, make its copies in
/// `cache`, copy them into `<out>/images/<folder>/`, and return the sizes.
///
pub fn process(
  assets assets: String,
  cache cache: String,
  out out: String,
) -> Result(Images, Error) {
  use images <- result.map(
    list.try_map(folders, fn(folder) {
      let source = filepath.join(assets, "images/" <> folder)
      case simplifile.read_directory(source) {
        Error(simplifile.Enoent) -> Ok([])
        Error(reason) -> Error(error.ContentCouldNotBeListed(source, reason))
        Ok(files) -> {
          let files = list.filter(files, is_raster)
          use _ <- result.try(unique_names(source, files))
          files
          |> list.try_map(fn(file) {
            process_file(
              filepath.join(source, file),
              cache: filepath.join(cache, folder),
              out: filepath.join(out, "images/" <> folder),
            )
            |> result.map(fn(image) {
              #("/images/" <> folder <> "/" <> file, image)
            })
          })
        }
      }
    }),
  )

  images |> list.flatten |> dict.from_list
}

/// Copies are named after the image without its extension, so `poster.jpg`
/// and `poster.webp` in one folder would overwrite each other's copies.
///
fn unique_names(folder: String, files: List(String)) -> Result(Nil, Error) {
  list.try_fold(files, set.new(), fn(seen, file) {
    let name = filepath.strip_extension(file)
    case set.contains(seen, name) {
      True ->
        Error(error.ImageCouldNotBeRead(
          filepath.join(folder, file),
          "another image in the folder has the same name; rename one",
        ))
      False -> Ok(set.insert(seen, name))
    }
  })
  |> result.replace(Nil)
}

fn is_raster(file: String) -> Bool {
  !string.starts_with(file, ".")
  && list.any([".webp", ".jpg", ".jpeg", ".png", ".avif"], fn(extension) {
    string.ends_with(string.lowercase(file), extension)
  })
}

/// Measure one image and write its copies into `out`. The copies and the
/// size are cached in `cache` under a hash of the image's bytes, so a changed
/// image gets new copies whatever its file time, which a fresh checkout in CI
/// resets.
///
pub fn process_file(
  path: String,
  cache cache: String,
  out out: String,
) -> Result(Image, Error) {
  use bytes <- result.try(
    simplifile.read_bits(path)
    |> result.map_error(error.ContentCouldNotBeRead(path, _)),
  )
  let key =
    crypto.hash(crypto.Sha256, bytes)
    |> bit_array.base16_encode
    |> string.lowercase
    |> string.slice(0, 16)
  use #(width, height) <- result.try(size(path, filepath.join(cache, key)))
  use _ <- result.try(
    simplifile.create_directory_all(out)
    |> result.map_error(error.OutputCouldNotBeWritten(out, _)),
  )
  let copies = list.filter(widths, fn(copy) { copy < width })
  use _ <- result.try(
    list.try_each(copies, fn(copy) {
      let cached =
        filepath.join(cache, key <> "-" <> int.to_string(copy) <> ".webp")
      use _ <- result.try(case simplifile.is_file(cached) {
        Ok(True) -> Ok(Nil)
        Ok(False) | Error(_) -> resize(path, cached, copy)
      })
      let name = copy_name(filepath.base_name(path), copy)
      simplifile.copy_file(cached, filepath.join(out, name))
      |> result.map_error(error.OutputCouldNotBeWritten(
        filepath.join(out, name),
        _,
      ))
    }),
  )

  Ok(Image(width:, height:, copies:))
}

/// `concert.webp` at 480 is `concert-480.webp`. Copies are always WebP.
///
pub fn copy_name(file: String, width: Int) -> String {
  filepath.strip_extension(file) <> "-" <> int.to_string(width) <> ".webp"
}

/// The image's width and height, from `<key>.size` in the cache or else from
/// libvips, written there for next time.
///
fn size(path: String, key: String) -> Result(#(Int, Int), Error) {
  let cached = key <> ".size"
  let from_cache = case simplifile.read(cached) {
    Ok(text) ->
      case string.split(string.trim(text), " ") {
        [width, height] ->
          case int.parse(width), int.parse(height) {
            Ok(width), Ok(height) -> Ok(#(width, height))
            Error(_), _ | _, Error(_) -> Error(Nil)
          }
        _ -> Error(Nil)
      }
    Error(_) -> Error(Nil)
  }
  case from_cache {
    Ok(size) -> Ok(size)
    Error(Nil) -> {
      use width <- result.try(header(path, "width"))
      use height <- result.try(header(path, "height"))
      use _ <- result.try(
        simplifile.create_directory_all(filepath.directory_name(cached))
        |> result.try(fn(_) {
          simplifile.write(
            cached,
            int.to_string(width) <> " " <> int.to_string(height),
          )
        })
        |> result.map_error(error.OutputCouldNotBeWritten(cached, _)),
      )
      Ok(#(width, height))
    }
  }
}

fn header(path: String, field: String) -> Result(Int, Error) {
  use output <- result.try(run("vipsheader", ["-f", field, path], path))
  int.parse(string.trim(output))
  |> result.replace_error(error.ImageCouldNotBeRead(path, output))
}

fn resize(path: String, copy: String, width: Int) -> Result(Nil, Error) {
  use _ <- result.try(
    simplifile.create_directory_all(filepath.directory_name(copy))
    |> result.map_error(error.OutputCouldNotBeWritten(copy, _)),
  )
  // vipsthumbnail reads a relative output path from the image's folder.
  use here <- result.try(
    simplifile.current_directory()
    |> result.map_error(error.OutputCouldNotBeWritten(copy, _)),
  )
  let output = case string.starts_with(copy, "/") {
    True -> copy
    False -> filepath.join(here, copy)
  }
  run(
    "vipsthumbnail",
    [path, "--size", int.to_string(width) <> "x", "-o", output <> "[Q=80]"],
    path,
  )
  |> result.replace(Nil)
}

fn run(
  command: String,
  arguments: List(String),
  path: String,
) -> Result(String, Error) {
  shellout.command(run: command, with: arguments, in: ".", opt: [])
  |> result.map_error(fn(failure) {
    let #(_, message) = failure
    error.ImageCouldNotBeRead(path, message)
  })
}

// YOUTUBE THUMBNAILS ----------------------------------------------------------

/// Where a clip's downloaded thumbnail is published, from the site root.
///
pub fn youtube_path(youtube: String) -> String {
  "/images/videos/youtube/" <> youtube <> ".webp"
}

/// Thumbnails for video clips without one of their own, downloaded from
/// YouTube so editors only paste the clip's address (decision 0022).
/// Visitors get our copy, so they contact YouTube only when they press play.
///
/// Each thumbnail is fetched once into `<cache>/youtube/`, cropped to 16:9,
/// and published with its smaller copies under
/// `<out>/images/videos/youtube/`. A thumbnail that can't be downloaded or
/// read is left out with a message rather than failing the build: the clip
/// shows its play button without a picture until a later build gets it.
///
pub fn process_youtube(
  ids: List(String),
  cache cache: String,
  out out: String,
) -> Result(Images, Error) {
  let folder = filepath.join(cache, "youtube")
  use _ <- result.try(
    simplifile.create_directory_all(folder)
    |> result.map_error(error.OutputCouldNotBeWritten(folder, _)),
  )
  use found <- result.map(
    list.try_map(list.unique(ids), fn(youtube) {
      use got <- result.map(youtube_thumbnail(youtube, folder, cache, out))
      case got {
        Ok(image) -> Some(#(youtube_path(youtube), image))
        Error(reason) -> {
          io.println(
            "The clip is shown without a thumbnail: " <> error.to_string(reason),
          )
          None
        }
      }
    }),
  )
  found |> option.values |> dict.from_list
}

/// The outer error fails the build: the output couldn't be written. The inner
/// one is a thumbnail that couldn't be downloaded, read or saved to the
/// cache, which only leaves it out; it is deleted from the cache so the next
/// build tries again.
///
fn youtube_thumbnail(
  youtube: String,
  folder: String,
  cache: String,
  out: String,
) -> Result(Result(Image, Error), Error) {
  let thumbnail = filepath.join(folder, youtube <> ".webp")
  let ready = case simplifile.is_file(thumbnail) {
    Ok(True) -> header(thumbnail, "width") |> result.replace(Nil)
    Ok(False) | Error(_) -> download(youtube, folder, thumbnail)
  }
  case ready {
    Error(reason) -> {
      let _ = simplifile.delete(thumbnail)
      Ok(Error(reason))
    }
    Ok(Nil) -> {
      let published = filepath.join(out, "images/videos/youtube")
      use measured <- result.try(process_file(
        thumbnail,
        cache: filepath.join(cache, "youtube-copies"),
        out: published,
      ))
      let target = filepath.join(published, youtube <> ".webp")
      use _ <- result.map(
        simplifile.copy_file(thumbnail, target)
        |> result.map_error(error.OutputCouldNotBeWritten(target, _)),
      )
      Ok(measured)
    }
  }
}

/// Download the largest thumbnail YouTube has with `curl` and save it as
/// `thumbnail`, cropped to 16:9.
///
fn download(
  youtube: String,
  folder: String,
  thumbnail: String,
) -> Result(Nil, Error) {
  let downloaded = filepath.join(folder, youtube <> ".jpg")
  // Written under another name and renamed when complete, so a build that
  // stops halfway never leaves a broken thumbnail under the cached name.
  let partial = filepath.join(folder, youtube <> ".partial.webp")
  use _ <- result.try(
    list.find(youtube_qualities, fn(quality) {
      shellout.command(
        run: "curl",
        with: [
          "--silent",
          "--fail",
          "--location",
          "--max-time",
          "20",
          "--output",
          downloaded,
          "https://i.ytimg.com/vi/" <> youtube <> "/" <> quality <> ".jpg",
        ],
        in: ".",
        opt: [],
      )
      |> result.is_ok
    })
    |> result.replace_error(error.ThumbnailCouldNotBeDownloaded(youtube)),
  )
  let cropped = {
    use width <- result.try(header(downloaded, "width"))
    use height <- result.try(header(downloaded, "height"))
    let #(top, rows) = widescreen(width:, height:)
    use _ <- result.try(run(
      "vips",
      [
        "crop",
        downloaded,
        partial <> "[Q=80]",
        "0",
        int.to_string(top),
        int.to_string(width),
        int.to_string(rows),
      ],
      downloaded,
    ))
    simplifile.rename(at: partial, to: thumbnail)
    |> result.map_error(error.OutputCouldNotBeWritten(thumbnail, _))
  }
  let _ = simplifile.delete(downloaded)
  let _ = simplifile.delete(partial)
  cropped
}

/// The first row and the number of rows of the 16:9 middle of an image, which
/// is all of it when it isn't taller than 16:9.
///
pub fn widescreen(width width: Int, height height: Int) -> #(Int, Int) {
  let wanted = width * 9 / 16
  case height > wanted {
    True -> #({ height - wanted } / 2, wanted)
    False -> #(0, height)
  }
}
