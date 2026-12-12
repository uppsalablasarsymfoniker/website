import gleam/option.{type Option, None, Some}
import gleam/string
import gleam/time/calendar
import lustre/element
import ubs_website/data/language.{Swedish}
import ubs_website/data/settings.{Settings}
import ubs_website/site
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
    )

  page.press_section(site, settings, Swedish) |> element.to_string
}

pub fn press_section_needs_a_folder_test() -> Nil {
  assert press(None) == ""
}

pub fn press_section_links_the_folder_test() -> Nil {
  let html = press(Some("https://drive.example/folder"))
  assert string.contains(html, "href=\"https://drive.example/folder\"")
  assert string.contains(html, "href=\"mailto:info@example.org\"")
}
