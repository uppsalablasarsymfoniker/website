import gleam/list
import gleam/option.{None, Some}
import simplifile
import ubs_website/data/musician
import ubs_website/error

const directory = "build/test-content/musicians"

fn write(files: List(#(String, String))) -> Nil {
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  list.each(files, fn(file) {
    let assert Ok(_) = simplifile.write(directory <> "/" <> file.0, file.1)
  })
}

pub fn musicians_are_sorted_by_name_test() -> Nil {
  write([
    #("b.sv.md", "+++\nname = \"Öberg\"\ninstrument = \"Tuba\"\n+++\nText"),
    #("a.sv.md", "+++\nname = \"Andersson\"\ninstrument = \"Horn\"\n+++\nText"),
    #("a.en.md", "+++\ninstrument = \"French horn\"\n+++\nText"),
  ])

  let assert Ok([first, second]) = musician.load(directory)
  assert first.name == "Andersson"
  assert first.image == None
  let assert Some(english) = first.english
  assert english.instrument == "French horn"
  assert second.english == None
}

pub fn musician_needs_an_instrument_test() -> Nil {
  write([#("a.sv.md", "+++\nname = \"Andersson\"\n+++\nText")])

  assert musician.load(directory)
    == Error(error.ContentMissingField(directory <> "/a.sv.md", "instrument"))
}
