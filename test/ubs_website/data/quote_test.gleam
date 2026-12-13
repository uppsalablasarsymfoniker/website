import gleam/list
import gleam/option.{None, Some}
import simplifile
import ubs_website/data/quote
import ubs_website/error

const directory = "build/test-content/quotes"

fn load(files: List(#(String, String))) {
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  list.each(files, fn(file) {
    let assert Ok(_) = simplifile.write(directory <> "/" <> file.0, file.1)
  })
  quote.load(directory)
}

fn source(name: String, year: String, extra: String) -> String {
  "name = \""
  <> name
  <> "\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"sv\"\nyear = "
  <> year
  <> "\n"
  <> extra
}

pub fn quotes_are_newest_first_then_by_name_test() -> Nil {
  let assert Ok(quotes) =
    load([
      #("2010-b.toml", source("Berg", "2010", "")),
      #("2016-c.toml", source("Ceder", "2016", "")),
      #("2016-a.toml", source("Ahl", "2016", "")),
    ])
  assert list.map(quotes, fn(quote) { quote.name }) == ["Ahl", "Ceder", "Berg"]
}

pub fn quote_is_not_featured_unless_marked_test() -> Nil {
  let assert Ok([quote]) = load([#("a.toml", source("A", "2016", ""))])
  assert quote.featured == False
  assert quote.role_english == None
  assert quote.portrait == None
}

pub fn quote_needs_a_year_test() -> Nil {
  assert load([
      #(
        "a.toml",
        "name = \"A\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"sv\"",
      ),
    ])
    == Error(error.ContentMissingField(directory <> "/a.toml", "year"))
}

pub fn quote_language_must_be_known_test() -> Nil {
  assert load([
      #(
        "a.toml",
        "name = \"A\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"svenska\"\nyear = 2016",
      ),
    ])
    == Error(error.ContentInvalidField(
      directory <> "/a.toml",
      "language",
      "one of sv, en, da, no or de",
    ))
}

pub fn featured_must_be_true_or_false_test() -> Nil {
  assert load([#("a.toml", source("A", "2016", "featured = \"ja\""))])
    == Error(error.ContentInvalidField(
      directory <> "/a.toml",
      "featured",
      "true or false",
    ))
}

pub fn other_files_are_an_error_test() -> Nil {
  assert load([#("a.md", "text")])
    == Error(error.ContentUnexpectedFile(directory <> "/a.md"))
}

pub fn same_name_and_year_keeps_file_order_test() -> Nil {
  let assert Ok([first, second]) =
    load([
      #("2013-leif-2.toml", source("Leif", "2013", "role_en = \"second\"")),
      #("2013-leif.toml", source("Leif", "2013", "role_en = \"first\"")),
    ])
  assert first.role_english == Some("first")
  assert second.role_english == Some("second")
}

pub fn hidden_files_are_ignored_test() -> Nil {
  let assert Ok([_]) =
    load([#(".DS_Store", "binary"), #("a.toml", source("A", "2016", ""))])
  Nil
}
