import simplifile
import ubs_website/data/news
import ubs_website/error

pub fn gallery_picture_needs_a_description_test() -> Nil {
  let directory = "build/test-content/news"
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  let assert Ok(_) =
    simplifile.write(
      directory <> "/a.sv.md",
      "+++\ntitle = \"A\"\ndate = 2026-01-01\n\n[[gallery]]\nimage = \"/images/news/a.webp\"\n+++\nText",
    )

  assert news.load(directory)
    == Error(error.ContentMissingField(
      directory <> "/a.sv.md (gallery #1)",
      "alt",
    ))
}
