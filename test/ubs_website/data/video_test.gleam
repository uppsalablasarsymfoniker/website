import gleam/list
import gleam/option.{None, Some}
import simplifile
import ubs_website/data/video.{Sinfonietta, Symphony}
import ubs_website/error

const directory = "build/test-content/videos"

fn load(
  files: List(#(String, String)),
) -> Result(List(video.Video), error.Error) {
  let _ = simplifile.delete(directory)
  let assert Ok(_) = simplifile.create_directory_all(directory)
  list.each(files, fn(file) {
    let assert Ok(_) = simplifile.write(directory <> "/" <> file.0, file.1)
  })
  video.load(directory, ["2018-05-26-em"])
}

fn source(title: String, date: String, extra: String) -> String {
  "title = \""
  <> title
  <> "\"\nyoutube = \"P5ZY_G49oSc\"\ndate = "
  <> date
  <> "\n"
  <> extra
}

pub fn videos_are_newest_first_then_by_title_test() -> Nil {
  let assert Ok(videos) =
    load([
      #("a.toml", source("Spring", "2011-04-12", "")),
      #("b.toml", source("Mutations", "2018-05-26", "")),
      #("c.toml", source("Asphalt Cocktail", "2018-05-26", "")),
    ])
  assert list.map(videos, fn(video) { video.title })
    == ["Asphalt Cocktail", "Mutations", "Spring"]
}

pub fn video_defaults_test() -> Nil {
  let assert Ok([clip]) = load([#("a.toml", source("A", "2018-05-26", ""))])
  assert clip.ensemble == Symphony
  assert clip.composer == None
  assert clip.news == None
  assert clip.featured == False
}

pub fn video_can_belong_to_a_news_item_test() -> Nil {
  let assert Ok([clip]) =
    load([
      #(
        "a.toml",
        source(
          "A",
          "2018-05-26",
          "news = \"2018-05-26-em\"\nensemble = \"ubsi\"",
        ),
      ),
    ])
  assert clip.news == Some("2018-05-26-em")
  assert clip.ensemble == Sinfonietta
  assert video.for_news([clip], "2018-05-26-em") == [clip]
  assert video.for_news([clip], "2017-07-23-vm") == []
}

pub fn video_news_item_must_exist_test() -> Nil {
  assert load([#("a.toml", source("A", "2018-05-26", "news = \"em-2018\""))])
    == Error(error.ContentInvalidField(
      directory <> "/a.toml",
      "news",
      "the file name of a news item, without .sv.md",
    ))
}

pub fn video_ensemble_must_be_known_test() -> Nil {
  assert load([#("a.toml", source("A", "2018-05-26", "ensemble = \"UBS\""))])
    == Error(error.ContentInvalidField(
      directory <> "/a.toml",
      "ensemble",
      "ubs or ubsi",
    ))
}

pub fn video_only_reads_toml_files_test() -> Nil {
  assert load([#("a.md", source("A", "2018-05-26", ""))])
    == Error(error.ContentUnexpectedFile(directory <> "/a.md"))
}

pub fn home_clips_are_featured_first_test() -> Nil {
  let assert Ok(videos) =
    load([
      #("a.toml", source("Old", "2011-04-12", "featured = true")),
      #("b.toml", source("Unmarked", "2020-01-01", "")),
      #("c.toml", source("New", "2018-05-26", "featured = true")),
    ])
  assert list.map(video.for_home(videos, 2), fn(clip) { clip.title })
    == ["New", "Old"]
  assert list.map(video.for_home(videos, 3), fn(clip) { clip.title })
    == ["New", "Old", "Unmarked"]
  assert video.for_home([], 2) == []
}

pub fn youtube_id_from_id_or_address_test() -> Nil {
  assert video.youtube_id("P5ZY_G49oSc") == Ok("P5ZY_G49oSc")
  assert video.youtube_id(" https://www.youtube.com/watch?v=P5ZY_G49oSc ")
    == Ok("P5ZY_G49oSc")
  assert video.youtube_id(
      "https://www.youtube.com/watch?v=I-IPn5TREhE&list=PL1&index=2",
    )
    == Ok("I-IPn5TREhE")
  assert video.youtube_id("https://youtu.be/j0k_ZPJcHkc?t=12")
    == Ok("j0k_ZPJcHkc")
  assert video.youtube_id("https://www.youtube-nocookie.com/embed/P5ZY_G49oSc")
    == Ok("P5ZY_G49oSc")
}

pub fn youtube_id_rejects_other_text_test() -> Nil {
  assert video.youtube_id("P5ZY_G49") == Error(Nil)
  assert video.youtube_id("P5ZY_G49oScX") == Error(Nil)
  assert video.youtube_id("https://vimeo.com/123456789") == Error(Nil)
  assert video.youtube_id("https://example.com/?v=P5ZY_G49oSc") == Error(Nil)
  assert video.youtube_id("P5ZY G49oSc") == Error(Nil)
}

pub fn youtube_address_is_an_error_naming_the_file_test() -> Nil {
  assert load([
      #(
        "a.toml",
        "title = \"A\"\nyoutube = \"https://vimeo.com/1\"\ndate = 2018-05-26",
      ),
    ])
    == Error(error.ContentInvalidField(
      directory <> "/a.toml",
      "youtube",
      "a YouTube video ID or address",
    ))
}

pub fn without_image_lists_clips_needing_a_thumbnail_test() -> Nil {
  let assert Ok(videos) =
    load([
      #("a.toml", source("A", "2018-05-26", "")),
      #(
        "b.toml",
        source("B", "2018-05-26", "image = \"/images/videos/b.webp\""),
      ),
    ])
  assert video.without_image(videos) == ["P5ZY_G49oSc"]
}
