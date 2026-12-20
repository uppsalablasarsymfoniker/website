import gleam/dict
import simplifile
import ubs_website/image

pub fn widescreen_crops_the_bars_off_a_four_by_three_image_test() -> Nil {
  assert image.widescreen(width: 480, height: 360) == #(45, 270)
  assert image.widescreen(width: 640, height: 480) == #(60, 360)
}

pub fn widescreen_keeps_a_sixteen_by_nine_image_whole_test() -> Nil {
  assert image.widescreen(width: 1280, height: 720) == #(0, 720)
  assert image.widescreen(width: 1280, height: 600) == #(0, 600)
}

pub fn broken_cached_thumbnail_is_left_out_and_deleted_test() -> Nil {
  let cache = "build/test-content/thumbnails"
  let cached = cache <> "/youtube/AAAAAAAAAAA.webp"
  let _ = simplifile.delete(cache)
  let assert Ok(_) = simplifile.create_directory_all(cache <> "/youtube")
  let assert Ok(_) = simplifile.write(cached, "not an image")
  assert image.process_youtube(
      ["AAAAAAAAAAA"],
      cache:,
      out: "build/test-content/thumbnails-out",
    )
    == Ok(dict.new())
  assert simplifile.is_file(cached) == Ok(False)
}
