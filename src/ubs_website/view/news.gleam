// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/language.{type Language, Swedish}
import ubs_website/data/news.{type NewsItem}
import ubs_website/data/video.{type Video}
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/competition as competition_view
import ubs_website/view/date
import ubs_website/view/document.{type Meta, Meta}
import ubs_website/view/picture as picture_view
import ubs_website/view/video as video_view

// PAGES -----------------------------------------------------------------------

pub fn list_view(
  site: Site,
  language: Language,
  items: List(NewsItem),
) -> List(Element(a)) {
  [
    html.h1([attribute.class("mb-4 text-h1 font-bold")], [
      html.text(title(language)),
    ]),
    html.p([attribute.class("mb-8")], [
      html.a(
        [
          attribute.href(route.href(site, route.Competitions, language)),
          attribute.class("text-primary underline"),
        ],
        [
          html.text(language.pick(
            language,
            swedish: "Tävlingsresultat",
            english: "Competition results",
          )),
          html.span([attribute.attribute("aria-hidden", "true")], [
            html.text(" →"),
          ]),
        ],
      ),
    ]),
    items_view(site, language, items),
  ]
}

pub fn detail_view(
  site: Site,
  language: Language,
  item: NewsItem,
  videos: List(Video),
) -> List(Element(a)) {
  let #(text, text_language) =
    language.with_fallback(
      language,
      swedish: item.swedish,
      english: item.english,
    )

  [
    html.article([], [
      html.p([attribute.class("mb-4")], [
        html.a(
          [
            attribute.href(route.href(site, route.News, language)),
            attribute.class("text-small text-primary hover:underline"),
          ],
          [
            html.text(language.pick(
              language,
              swedish: "← Alla nyheter",
              english: "← All news",
            )),
          ],
        ),
      ]),
      html.p([attribute.class("label-type mb-2 text-primary")], [
        date.view(item.date, language),
      ]),
      html.h1(
        [
          attribute.class("mb-8 text-h1 font-bold"),
          document.lang_if_different(language, text_language),
        ],
        [html.text(text.title)],
      ),
      document.fallback_notice(language, text_language),
      case item.competition {
        Some(competition) ->
          competition_view.summary_view(site, language, competition)
        None -> element.none()
      },
      case item.image {
        Some(image) ->
          html.div([attribute.class("mb-8 max-w-(--container-prose)")], [
            html.img([
              attribute.alt(""),
              attribute.class(
                "block h-auto max-h-160 w-auto max-w-full rounded-md",
              ),
              ..picture_view.attributes(
                site,
                image,
                sizes: "(min-width: 768px) 580px, 100vw",
              )
            ]),
          ])
        None -> element.none()
      },
      // The clips stand further apart from the text and its pictures.
      html.div([attribute.class("flex flex-col gap-12")], [
        html.div([attribute.class("flex flex-col gap-8")], [
          document.prose(
            [document.lang_if_different(language, text_language)],
            text.body,
          ),
          gallery_view(site, language, item.gallery),
        ]),
        video_view.news_section(
          site,
          language,
          video.for_news(videos, item.slug),
        ),
      ]),
    ]),
  ]
}

pub fn list_meta(language: Language) -> Meta {
  Meta(
    title: title(language),
    description: language.pick(
      language,
      swedish: "Nyheter från Uppsala Blåsarsymfoniker.",
      english: "News from Uppsala Blåsarsymfoniker.",
    ),
    route: route.News,
    image: None,
  )
}

pub fn detail_meta(language: Language, item: NewsItem) -> Meta {
  let #(text, _) =
    language.with_fallback(
      language,
      swedish: item.swedish,
      english: item.english,
    )

  Meta(
    title: text.title,
    description: option.unwrap(text.summary, ""),
    route: route.NewsItem(item.slug),
    image: item.image,
  )
}

fn title(language: Language) -> String {
  language.pick(language, swedish: "Nyheter", english: "News")
}

// COMPONENTS ------------------------------------------------------------------

/// The latest news items as cards side by side, each linking to its item,
/// for the home page.
///
pub fn cards_view(
  site: Site,
  language: Language,
  items: List(NewsItem),
) -> Element(a) {
  html.ul(
    [attribute.class("grid gap-6 md:grid-cols-3")],
    list.map(items, fn(item) {
      let #(text, text_language) =
        language.with_fallback(
          language,
          swedish: item.swedish,
          english: item.english,
        )
      html.li([], [
        html.a(
          [
            attribute.href(route.href(site, route.NewsItem(item.slug), language)),
            attribute.class(
              "group flex h-full flex-col gap-2 rounded-lg border border-base-300 bg-card p-6 hover:border-primary focus-visible:border-primary",
            ),
          ],
          [
            html.span([attribute.class("label-type text-primary")], [
              date.view(item.date, language),
            ]),
            html.h3(
              [
                attribute.class(
                  "font-display text-h3 font-bold group-hover:text-primary group-focus-visible:text-primary",
                ),
                document.lang_if_different(language, text_language),
              ],
              [html.text(text.title)],
            ),
            case text.summary {
              Some(summary) ->
                html.span(
                  [
                    attribute.class("text-small text-muted"),
                    document.lang_if_different(language, text_language),
                  ],
                  [html.text(summary)],
                )
              None -> element.none()
            },
            case text_language == language {
              True -> element.none()
              False -> document.in_swedish_label()
            },
          ],
        ),
      ])
    }),
  )
}

/// News items with date, title, and summary, newest first, on the news page.
///
pub fn items_view(
  site: Site,
  language: Language,
  items: List(NewsItem),
) -> Element(a) {
  html.ul(
    [attribute.class("flex flex-col gap-8")],
    list.map(items, fn(item) {
      let #(text, text_language) =
        language.with_fallback(
          language,
          swedish: item.swedish,
          english: item.english,
        )

      html.li([attribute.class("flex max-w-3xl flex-col gap-2")], [
        html.p([attribute.class("label-type text-primary")], [
          date.view(item.date, language),
        ]),
        html.h3(
          [
            attribute.class("text-h3 font-bold"),
            document.lang_if_different(language, text_language),
          ],
          [
            html.a(
              [
                attribute.href(route.href(
                  site,
                  route.NewsItem(item.slug),
                  language,
                )),
                attribute.class("hover:text-primary"),
              ],
              [html.text(text.title)],
            ),
          ],
        ),
        case text.summary {
          Some(summary) ->
            html.p([document.lang_if_different(language, text_language)], [
              html.text(summary),
            ])
          None -> element.none()
        },
        case text_language == language {
          True -> element.none()
          False -> document.in_swedish_label()
        },
      ])
    }),
  )
}

/// Pictures in a row that wraps, each at the same height so diplomas and
/// wide stage photos sit together. Each links to the full picture.
///
fn gallery_view(
  site: Site,
  language: Language,
  pictures: List(news.Picture),
) -> Element(a) {
  case pictures {
    [] -> element.none()
    _ ->
      html.ul(
        [
          attribute.class("flex max-w-(--container-prose) flex-wrap gap-4"),
          // The descriptions come from the Swedish file only.
          document.lang_if_different(language, Swedish),
        ],
        list.map(pictures, fn(picture) {
          let src = route.asset(site, picture.path)
          html.li([], [
            html.a([attribute.href(src), attribute.class("block")], [
              html.img([
                attribute.alt(picture.description),
                attribute.attribute("loading", "lazy"),
                attribute.class("block h-48 w-auto max-w-full rounded-md"),
                ..picture_view.attributes(site, picture.path, sizes: "340px")
              ]),
            ]),
          ])
        }),
      )
  }
}
