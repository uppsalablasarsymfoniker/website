// IMPORTS ---------------------------------------------------------------------

import gleam/option.{None, Some}
import gleam/result
import ubs_website/data/entry.{type Entry, type Text}
import ubs_website/data/language.{type Translated, Translated}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

/// The fixed pages. Each exists in both languages, as
/// `content/pages/<name>.sv.md` and `<name>.en.md`. The concert,
/// competition and video pages hold the title, description and intro of a list the
/// site builds from other content.
///
pub type Pages {
  Pages(
    home: Translated(Home),
    about: Translated(Text),
    join: Translated(Text),
    contact: Translated(Contact),
    concerts: Translated(Text),
    competitions: Translated(Text),
    videos: Translated(Text),
  )
}

/// The home page: the banner at its top, its introduction, and the labels
/// of the two buttons under it that invite visitors to join and to book the
/// orchestra.
///
pub type Home {
  Home(text: Text, banner: Banner, join: String, booking: String)
}

/// A photo across the top of the home page, with a short line above the
/// slogan set on it.
///
pub type Banner {
  Banner(eyebrow: String, slogan: String, image: String, image_alt: String)
}

/// The contact page, with its sections on booking the orchestra and for the
/// press.
///
pub type Contact {
  Contact(text: Text, booking: Booking, press: Press)
}

/// The booking section's heading and text (HTML from Markdown). The email
/// address comes from the settings.
///
pub type Booking {
  Booking(title: String, text: String)
}

/// The press section's text (HTML from Markdown), the words that lead into
/// the orchestra's email address (which comes from the settings, so it is
/// written once), the group photo with its description and caption, and the
/// label of the button to the press folder.
///
pub type Press {
  Press(
    text: String,
    email_lead: String,
    image: String,
    image_alt: String,
    caption: String,
    button: String,
  )
}

// CONSTRUCTORS ----------------------------------------------------------------

pub fn load(directory: String) -> Result(Pages, Error) {
  use home <- result.try(read(directory, "home", home))
  use about <- result.try(read(directory, "about", entry.text))
  use join <- result.try(read(directory, "join", entry.text))
  use contact <- result.try(read(directory, "contact", contact))
  use concerts <- result.try(read(directory, "concerts", entry.text))
  use competitions <- result.try(read(directory, "competitions", entry.text))
  use videos <- result.try(read(directory, "videos", entry.text))

  Ok(Pages(home:, about:, join:, contact:, concerts:, competitions:, videos:))
}

fn read(
  directory: String,
  name: String,
  decode: fn(Entry) -> Result(a, Error),
) -> Result(Translated(a), Error) {
  use entries <- result.try(entry.read_translated(directory, name))
  use swedish <- result.try(decode(entries.swedish))
  use english <- result.try(decode(entries.english))

  Ok(Translated(swedish:, english:))
}

fn home(source: Entry) -> Result(Home, Error) {
  use text <- result.try(entry.text(source))
  use banner <- result.try(table(source, "banner", banner))
  use join <- result.try(entry.string(source, "join"))
  use booking <- result.try(entry.string(source, "booking"))
  Ok(Home(text:, banner:, join:, booking:))
}

fn banner(source: Entry) -> Result(Banner, Error) {
  use eyebrow <- result.try(entry.string(source, "eyebrow"))
  use slogan <- result.try(entry.string(source, "slogan"))
  use image <- result.try(entry.string(source, "image"))
  use image_alt <- result.try(entry.string(source, "image_alt"))
  Ok(Banner(eyebrow:, slogan:, image:, image_alt:))
}

fn contact(source: Entry) -> Result(Contact, Error) {
  use text <- result.try(entry.text(source))
  use booking <- result.try(table(source, "booking", booking))
  use press <- result.try(table(source, "press", press))
  Ok(Contact(text:, booking:, press:))
}

fn booking(source: Entry) -> Result(Booking, Error) {
  use title <- result.try(entry.string(source, "title"))
  use text <- result.try(entry.string(source, "text"))
  Ok(Booking(title:, text: entry.markdown_to_html(text)))
}

fn press(source: Entry) -> Result(Press, Error) {
  use text <- result.try(entry.string(source, "text"))
  use email_lead <- result.try(entry.string(source, "email_lead"))
  use image <- result.try(entry.string(source, "image"))
  use image_alt <- result.try(entry.string(source, "image_alt"))
  use caption <- result.try(entry.string(source, "caption"))
  use button <- result.try(entry.string(source, "button"))
  Ok(Press(
    text: entry.markdown_to_html(text),
    email_lead:,
    image:,
    image_alt:,
    caption:,
    button:,
  ))
}

/// A table the page must have, read as its own entry.
///
fn table(
  source: Entry,
  field: String,
  decode: fn(Entry) -> Result(a, Error),
) -> Result(a, Error) {
  use found <- result.try(entry.optional_table(source, field))
  case found {
    Some(found) -> decode(found)
    None -> Error(error.ContentMissingField(source.path, field))
  }
}
