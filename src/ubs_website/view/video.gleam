//// Clips from YouTube. Each shows our own thumbnail with a play button; the
//// link opens the clip on YouTube, and `assets/js/video.js` plays it in the
//// page instead, from youtube-nocookie.com, so YouTube is only contacted
//// once a visitor presses play (decisions 0021 and 0022).

// IMPORTS ---------------------------------------------------------------------

import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language}
import ubs_website/data/news.{type NewsItem}
import ubs_website/data/video.{type Video, Sinfonietta, Symphony}
import ubs_website/image
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/card
import ubs_website/view/document
import ubs_website/view/icon
import ubs_website/view/picture

// PAGES -----------------------------------------------------------------------

/// Every clip, by year, newest first. A clip that belongs to a news item
/// links to it.
///
pub fn list_view(
  site: Site,
  language: Language,
  text: Text,
  videos: List(Video),
  news: List(NewsItem),
) -> List(Element(a)) {
  [
    document.page_intro(text),
    case videos {
      [] ->
        html.p([], [
          html.text(language.pick(
            language,
            swedish: "Inga filmklipp ännu.",
            english: "No videos yet.",
          )),
        ])
      _ ->
        element.fragment(
          videos
          |> list.chunk(fn(video) { video.date.year })
          |> list.filter_map(fn(group) {
            case group {
              [first, ..] -> Ok(#(first.date.year, group))
              [] -> Error(Nil)
            }
          })
          |> list.map(fn(year) {
            let #(year, clips) = year
            html.section([attribute.class("mb-12")], [
              html.h2([attribute.class("mb-6 text-h2 font-bold")], [
                html.text(int.to_string(year)),
              ]),
              grid(site, language, clips, news),
            ])
          }),
        )
    },
  ]
}

// COMPONENTS ------------------------------------------------------------------

/// The clips of a news item, after its text.
///
pub fn news_section(
  site: Site,
  language: Language,
  videos: List(Video),
) -> Element(a) {
  case videos {
    [] -> element.none()
    _ ->
      html.section([attribute.class("flex flex-col gap-6")], [
        html.h2([attribute.class("text-h3 font-bold")], [
          html.text(title(language)),
        ]),
        grid(site, language, videos, []),
        all_link(site, language),
      ])
  }
}

/// A few clips side by side, for the home page.
///
pub fn home(site: Site, language: Language, videos: List(Video)) -> Element(a) {
  html.ul(
    [attribute.class("grid gap-6 sm:grid-cols-2")],
    list.map(videos, fn(video) {
      html.li([], [
        card(
          site,
          language,
          video,
          [],
          "(min-width: 1024px) 480px, (min-width: 640px) 50vw, 100vw",
        ),
      ])
    }),
  )
}

/// A link to every clip, after a selection of them.
///
pub fn all_link(site: Site, language: Language) -> Element(a) {
  document.more_link(
    route.href(site, route.Videos, language),
    language.pick(language, swedish: "Alla filmklipp", english: "All videos"),
  )
}

/// The heading of the clips, on the home page and on a news item.
///
pub fn title(language: Language) -> String {
  language.pick(language, swedish: "Filmklipp", english: "Videos")
}

fn grid(
  site: Site,
  language: Language,
  videos: List(Video),
  news: List(NewsItem),
) -> Element(a) {
  html.ul(
    [attribute.class("grid gap-6 sm:grid-cols-2 lg:grid-cols-3")],
    list.map(videos, fn(video) {
      html.li([], [
        card(
          site,
          language,
          video,
          news,
          "(min-width: 1024px) 330px, (min-width: 640px) 50vw, 100vw",
        ),
      ])
    }),
  )
}

/// The thumbnail that plays the clip, its title, who wrote and played it, and
/// the news item it belongs to when that is among `news`. The thumbnail's
/// link stretches over the card, so pressing anywhere on it plays the clip;
/// the thumbnail stacks its picture and play control in one grid cell rather
/// than positioning them, since a positioned link would cover only itself.
///
fn card(
  site: Site,
  language: Language,
  video: Video,
  news: List(NewsItem),
  sizes: String,
) -> Element(a) {
  let ensemble = case video.ensemble {
    Symphony -> "Uppsala Blåsarsymfoniker"
    Sinfonietta -> "Uppsala Blåsarsinfonietta"
  }
  let byline = case video.composer {
    Some(composer) -> composer <> " · " <> ensemble
    None -> ensemble
  }
  let source =
    list.find(news, fn(item) { Some(item.slug) == video.news })
    |> option.from_result

  card.view(
    site,
    media: card.Media(
      html.a(
        [
          attribute.href("https://www.youtube.com/watch?v=" <> video.youtube),
          attribute.data("video", video.youtube),
          attribute.data("title", video.title),
          attribute.aria_label(
            language.pick(language, swedish: "Spela ", english: "Play ")
            <> video.title,
          ),
          attribute.class(
            "group grid aspect-video w-full bg-base-200 focus-visible:-outline-offset-2 "
            <> card.stretched,
          ),
        ],
        [
          case thumbnail(site, video) {
            Some(image) ->
              html.img([
                attribute.alt(""),
                attribute.attribute("loading", "lazy"),
                attribute.class(
                  "col-start-1 row-start-1 size-full object-cover",
                ),
                ..picture.attributes(site, image, sizes:)
              ])
            None -> element.none()
          },
          html.span(
            [
              attribute.class(
                "col-start-1 row-start-1 flex items-center justify-center",
              ),
            ],
            [
              html.span(
                [
                  attribute.class(
                    "flex size-14 items-center justify-center rounded-full bg-primary text-primary-content shadow-md group-hover/card:bg-primary-hover group-focus-visible:bg-primary-hover",
                  ),
                ],
                [icon.play("size-6 translate-x-0.5")],
              ),
            ],
          ),
        ],
      ),
    ),
    click: card.WholeCard,
    body: [
      card.title(card.H3, [], [html.text(video.title)]),
      html.p([attribute.class("text-small text-muted")], [html.text(byline)]),
      case source {
        Some(item) ->
          html.p([attribute.class("text-small")], [
            html.a(
              [
                attribute.href(route.href(
                  site,
                  route.NewsItem(item.slug),
                  language,
                )),
                attribute.class(
                  "text-primary underline hover:text-primary-hover "
                  <> card.raised,
                ),
              ],
              {
                let #(text, text_language) = news.text(item, language)
                [
                  html.span(
                    [document.lang_if_different(language, text_language)],
                    [html.text(text.title)],
                  ),
                ]
              },
            ),
          ])
        None -> element.none()
      },
    ],
  )
}

/// The clip's own image, or else the thumbnail the build downloaded from
/// YouTube, if it got one.
///
pub fn thumbnail(site: Site, video: Video) -> Option(String) {
  case video.image {
    Some(image) -> Some(image)
    None -> {
      let downloaded = image.youtube_path(video.youtube)
      case dict.has_key(site.images, downloaded) {
        True -> Some(downloaded)
        False -> None
      }
    }
  }
}
