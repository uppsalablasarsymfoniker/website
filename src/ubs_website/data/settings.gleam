// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{type Option}
import gleam/result
import ubs_website/data/entry
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// Site-wide contact details, shown in the footer and on the contact page.
///
pub type Settings {
  Settings(
    email: String,
    phone: Option(String),
    postal_address: Option(String),
    facebook: Option(String),
    instagram: Option(String),
    /// A shared folder with press photos and logos at full size. The contact
    /// page shows a press section while it is set.
    press_folder: Option(String),
    /// Who supports the orchestra, shown in the footer in this order.
    sponsors: List(Sponsor),
  )
}

/// A supporter: its name, a link to its site, and a white logo for the dark
/// footer. Without a logo the name is shown as text.
///
pub type Sponsor {
  Sponsor(name: String, url: Option(String), logo: Option(String))
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(path: String) -> Result(Settings, Error) {
  use data <- result.try(entry.read_data(path))
  use email <- result.try(entry.string(data, "email"))
  use phone <- result.try(entry.optional_string(data, "phone"))
  use postal_address <- result.try(entry.optional_string(data, "postal_address"))
  use facebook <- result.try(entry.optional_string(data, "facebook"))
  use instagram <- result.try(entry.optional_string(data, "instagram"))
  use press_folder <- result.try(entry.optional_string(data, "press_folder"))
  use sponsors <- result.try(entry.tables(data, "sponsors"))
  use sponsors <- result.try(
    list.try_map(sponsors, fn(sponsor) {
      use name <- result.try(entry.string(sponsor, "name"))
      use url <- result.try(entry.optional_string(sponsor, "url"))
      use logo <- result.try(entry.optional_string(sponsor, "logo"))
      Ok(Sponsor(name:, url:, logo:))
    }),
  )

  Ok(Settings(
    email:,
    phone:,
    postal_address:,
    facebook:,
    instagram:,
    press_folder:,
    sponsors:,
  ))
}
