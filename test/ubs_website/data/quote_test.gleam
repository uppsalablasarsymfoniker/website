import gleam/option.{None}
import simplifile
import ubs_website/data/quote
import ubs_website/error

const path = "build/test-content/quotes.toml"

fn load(source: String) {
  let assert Ok(_) = simplifile.create_directory_all("build/test-content")
  let assert Ok(_) = simplifile.write(path, source)
  quote.load(path)
}

pub fn quote_is_not_featured_unless_marked_test() -> Nil {
  let assert Ok([quote]) =
    load(
      "[[quotes]]\nname = \"A\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"sv\"\nyear = 2016",
    )
  assert quote.featured == False
  assert quote.role_english == None
  assert quote.portrait == None
}

pub fn quote_needs_a_year_test() -> Nil {
  assert load(
      "[[quotes]]\nname = \"A\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"sv\"",
    )
    == Error(error.ContentMissingField(path <> " (quotes #1)", "year"))
}

pub fn quote_language_must_be_known_test() -> Nil {
  assert load(
      "[[quotes]]\nname = \"A\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"svenska\"\nyear = 2016",
    )
    == Error(error.ContentInvalidField(
      path <> " (quotes #1)",
      "language",
      "one of sv, en, da, no or de",
    ))
}

pub fn featured_must_be_true_or_false_test() -> Nil {
  assert load(
      "[[quotes]]\nname = \"A\"\nrole = \"dirigent\"\ntext = \"Bra!\"\nlanguage = \"sv\"\nyear = 2016\nfeatured = \"ja\"",
    )
    == Error(error.ContentInvalidField(
      path <> " (quotes #1)",
      "featured",
      "true or false",
    ))
}
