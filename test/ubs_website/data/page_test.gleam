import simplifile
import ubs_website/data/page
import ubs_website/error

pub fn page_without_english_fails_test() -> Nil {
  let directory = "build/test-content/pages"
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  let assert Ok(_) =
    simplifile.write(directory <> "/home.sv.md", "+++\ntitle = \"Hem\"\n+++\n")

  assert page.load(directory)
    == Error(error.ContentMissingTranslation(directory <> "/home.en.md"))
}

pub fn contact_page_needs_its_press_section_test() -> Nil {
  let directory = "build/test-content/pages-press"
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  let plain = "+++\ntitle = \"Sida\"\n+++\nText"
  let home =
    "+++\ntitle = \"Hem\"\n\n[join]\ntitle = \"A\"\ntext = \"B\"\naction = \"C\"\n\n[booking]\ntitle = \"A\"\ntext = \"B\"\naction = \"C\"\n+++\nText"
  let write = fn(name, source) {
    let assert Ok(_) =
      simplifile.write(directory <> "/" <> name <> ".sv.md", source)
    let assert Ok(_) =
      simplifile.write(directory <> "/" <> name <> ".en.md", source)
    Nil
  }
  write("home", home)
  write("about", plain)
  write("join", plain)
  write("booking", plain)
  write("contact", plain)

  assert page.load(directory)
    == Error(error.ContentMissingField(directory <> "/contact.sv.md", "press"))
}
