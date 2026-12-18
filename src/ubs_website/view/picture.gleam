//// `<img>` attributes for a photo or poster: its address, its size so the
//// page keeps room for it while it loads, and its smaller copies so the
//// browser picks the one that fits (`ubs_website/image`).

// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import lustre/attribute.{type Attribute}
import ubs_website/image
import ubs_website/route
import ubs_website/site.{type Site}

// ATTRIBUTES ------------------------------------------------------------------

/// `src`, and for an image the build has measured also `width`, `height`,
/// `srcset` and `sizes`. `sizes` says how wide the image is shown, such as
/// `"(min-width: 768px) 33vw, 100vw"`. An image the build doesn't know, such
/// as an upload in an unlisted folder, gets only its `src`.
///
pub fn attributes(
  site: Site,
  path: String,
  sizes sizes: String,
) -> List(Attribute(a)) {
  let src = route.asset(site, path)
  case dict.get(site.images, path) {
    Error(Nil) -> [attribute.src(src)]
    Ok(measured) -> {
      let directory = filepath.directory_name(path)
      let file = filepath.base_name(path)
      let copies =
        list.map(measured.copies, fn(width) {
          route.asset(site, directory <> "/" <> image.copy_name(file, width))
          <> " "
          <> int.to_string(width)
          <> "w"
        })
      let srcset =
        list.append(copies, [
          src <> " " <> int.to_string(measured.width) <> "w",
        ])
        |> string.join(", ")

      [
        attribute.src(src),
        attribute.width(measured.width),
        attribute.height(measured.height),
        ..case measured.copies {
          [] -> []
          _ -> [
            attribute.attribute("srcset", srcset),
            attribute.attribute("sizes", sizes),
          ]
        }
      ]
    }
  }
}
