import gleam/dict
import gleam/option.{None}
import gleam/string
import gleam/time/calendar
import lustre/element
import lustre/element/html
import ubs_website/image.{Image}
import ubs_website/site
import ubs_website/view/picture

fn render(path: String) -> String {
  let site =
    site.new(
      url: "https://example.org/ubs",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 18),
    )
    |> site.with_images(
      dict.from_list([
        #("/images/concerts/a.webp", Image(1200, 800, [480, 800])),
        #("/images/concerts/small.webp", Image(400, 600, [])),
      ]),
    )
  html.img(picture.attributes(site, path, sizes: "100vw"))
  |> element.to_string
}

pub fn measured_image_gets_size_and_copies_test() -> Nil {
  let html = render("/images/concerts/a.webp")
  assert string.contains(html, "width=\"1200\"")
  assert string.contains(html, "height=\"800\"")
  assert string.contains(
    html,
    "srcset=\"/ubs/images/concerts/a-480.webp 480w, /ubs/images/concerts/a-800.webp 800w, /ubs/images/concerts/a.webp 1200w\"",
  )
  assert string.contains(html, "sizes=\"100vw\"")
}

pub fn image_without_copies_gets_only_its_size_test() -> Nil {
  let html = render("/images/concerts/small.webp")
  assert string.contains(html, "width=\"400\"")
  assert !string.contains(html, "srcset")
}

pub fn unknown_image_gets_only_its_address_test() -> Nil {
  assert render("/images/uploads/x.jpg")
    == "<img src=\"/ubs/images/uploads/x.jpg\">"
}

pub fn copies_are_webp_test() -> Nil {
  assert image.copy_name("poster.avif", 480) == "poster-480.webp"
}
