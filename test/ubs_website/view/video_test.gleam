import gleam/dict
import gleam/option.{None, Some}
import gleam/time/calendar
import ubs_website/data/video.{type Video, Symphony, Video}
import ubs_website/image.{Image}
import ubs_website/site
import ubs_website/view/video as video_view

fn clip(image: option.Option(String)) -> Video {
  Video(
    title: "Asphalt Cocktail",
    composer: None,
    youtube: "P5ZY_G49oSc",
    date: calendar.Date(2018, calendar.May, 26),
    ensemble: Symphony,
    news: None,
    image:,
    featured: False,
  )
}

fn site(downloaded: Bool) -> site.Site {
  let images = case downloaded {
    True ->
      dict.from_list([
        #(image.youtube_path("P5ZY_G49oSc"), Image(1280, 720, [480, 800, 1200])),
      ])
    False -> dict.new()
  }
  site.new(
    url: "https://example.org",
    analytics_token: None,
    today: calendar.Date(2026, calendar.December, 20),
  )
  |> site.with_images(images)
}

pub fn own_image_comes_first_test() -> Nil {
  assert video_view.thumbnail(site(True), clip(Some("/images/videos/a.webp")))
    == Some("/images/videos/a.webp")
}

pub fn downloaded_thumbnail_is_the_fallback_test() -> Nil {
  assert video_view.thumbnail(site(True), clip(None))
    == Some("/images/videos/youtube/P5ZY_G49oSc.webp")
}

pub fn no_thumbnail_when_the_download_failed_test() -> Nil {
  assert video_view.thumbnail(site(False), clip(None)) == None
}
