import gleam/option.{type Option, None, Some}
import gleam/string
import gleam/time/calendar
import lustre/element
import ubs_website/data/entry
import ubs_website/data/language.{English, Swedish}
import ubs_website/data/page as page_data
import ubs_website/data/settings.{Settings}
import ubs_website/site
import ubs_website/view/document
import ubs_website/view/page

pub fn account_name_from_profile_url_test() -> Nil {
  assert page.account_name("https://www.instagram.com/ubsymfoniker/", "@")
    == "@ubsymfoniker"
  assert page.account_name(
      "https://www.facebook.com/uppsalablasarsymfoniker",
      "",
    )
    == "uppsalablasarsymfoniker"
}

pub fn account_name_falls_back_to_url_test() -> Nil {
  let numeric = "https://www.facebook.com/profile.php?id=100064"
  let no_path = "https://www.facebook.com/"

  assert page.account_name(numeric, "") == numeric
  assert page.account_name(no_path, "") == no_path
}

fn press(folder: Option(String)) -> String {
  let site =
    site.new(
      url: "https://example.org",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 12),
    )
  let settings =
    Settings(
      email: "info@example.org",
      phone: None,
      postal_address: None,
      facebook: None,
      instagram: None,
      press_folder: folder,
      sponsors: [],
    )

  let press =
    page_data.Press(
      text: "<p>Pressbilder finns i pressmappen.</p>",
      email_lead: "Mejla",
      image: "/images/press/grupp.webp",
      image_alt: "Orkestern",
      caption: "Gruppbild",
      button: "Öppna pressmappen",
    )

  page.press_section(site, settings, Swedish, press) |> element.to_string
}

pub fn press_section_needs_a_folder_test() -> Nil {
  assert press(None) == ""
}

pub fn press_section_links_the_folder_test() -> Nil {
  let html = press(Some("https://drive.example/folder"))
  assert string.contains(html, "href=\"https://drive.example/folder\"")
  assert string.contains(html, "href=\"mailto:info@example.org\"")
}

pub fn list_page_intro_is_optional_test() -> Nil {
  let render = fn(body) {
    document.page_intro(entry.Text(title: "Tävlingar", summary: None, body:))
    |> element.to_string
  }

  assert render("") == "<h1 class=\"mb-8 text-h1 font-bold\">Tävlingar</h1>"
  assert string.contains(render("<p>Resultat</p>"), "<p>Resultat</p>")
}

pub fn sponsors_show_as_logo_or_name_test() -> Nil {
  let site =
    site.new(
      url: "https://example.org/ubs",
      analytics_token: None,
      today: calendar.Date(2026, calendar.December, 18),
    )
  let settings =
    Settings(
      email: "info@example.org",
      phone: None,
      postal_address: None,
      facebook: None,
      instagram: None,
      press_folder: None,
      sponsors: [
        settings.Sponsor(
          name: "Uppsala kommun",
          url: Some("https://www.uppsala.se/"),
          logo: Some("/images/sponsors/uppsala-kommun.svg"),
        ),
        settings.Sponsor(name: "Uppsala kulturskola", url: None, logo: None),
      ],
    )
  let html = document.not_found(site, settings) |> element.to_string

  assert string.contains(html, "Med stöd av · Supported by")
  assert string.contains(
    html,
    "alt=\"Uppsala kommun\" class=\"h-10 w-auto\" loading=\"lazy\" src=\"/ubs/images/sponsors/uppsala-kommun.svg\"",
  )
  assert string.contains(html, ">Uppsala kulturskola</span>")
}

pub fn booking_section_ids_match_the_redirects_test() -> Nil {
  let settings =
    Settings(
      email: "info@example.org",
      phone: None,
      postal_address: None,
      facebook: None,
      instagram: None,
      press_folder: None,
      sponsors: [],
    )
  let booking = page_data.Booking(title: "Boka oss", text: "<p>Hör av dig.</p>")
  let render = fn(language) {
    page.booking_section(settings, language, booking) |> element.to_string
  }

  // assets/_redirects: /boka-oss/ and /en/book-us/ point at these.
  assert string.contains(render(Swedish), "id=\"boka-oss\"")
  assert string.contains(render(English), "id=\"book-us\"")
  assert string.contains(render(Swedish), "href=\"mailto:info@example.org\"")
}
