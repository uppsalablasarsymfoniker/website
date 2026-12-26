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
import ubs_website/view/card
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
    cards_view(site, language, items, card.H2),
  ]
}

pub fn detail_view(
  site: Site,
  language: Language,
  item: NewsItem,
  videos: List(Video),
) -> List(Element(a)) {
  let #(text, text_language) = news.text(item, language)

  [
    html.article([], [
      document.back_link(
        route.href(site, route.News, language),
        language.pick(language, swedish: "Alla nyheter", english: "All news"),
      ),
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
  let #(text, _) = news.text(item, language)
  document.meta(text, route.NewsItem(item.slug), item.image)
}

fn title(language: Language) -> String {
  language.pick(language, swedish: "Nyheter", english: "News")
}

// COMPONENTS ------------------------------------------------------------------

/// News items as cards side by side, each linking to its item: every item on
/// the news page, the latest ones on the home page.
///
pub fn cards_view(
  site: Site,
  language: Language,
  items: List(NewsItem),
  heading: card.Heading,
) -> Element(a) {
  html.ul(
    [attribute.class("grid gap-6 sm:grid-cols-2 lg:grid-cols-3")],
    list.map(items, fn(item) {
      html.li([], [card_view(site, language, item, heading)])
    }),
  )
}

/// The item's picture, or the brand tile without one, its date, title and
/// summary. The whole picture shows, like a concert poster: some are
/// diplomas or graphics with text up to the edges. The whole card links to
/// the item.
///
fn card_view(
  site: Site,
  language: Language,
  item: NewsItem,
  heading: card.Heading,
) -> Element(a) {
  let #(text, text_language) = news.text(item, language)

  card.view(
    site,
    media: case item.image {
      Some(image) ->
        card.Media(
          html.img([
            attribute.alt(""),
            attribute.attribute("loading", "lazy"),
            attribute.class("aspect-video w-full bg-neutral object-contain"),
            ..picture_view.attributes(
              site,
              image,
              sizes: "(min-width: 1024px) 330px, (min-width: 640px) 50vw, 100vw",
            )
          ]),
        )
      None -> card.BrandTile
    },
    click: card.WholeCard,
    body: [
      html.p([attribute.class("label-type text-primary")], [
        date.view(item.date, language),
      ]),
      card.title(
        heading,
        [document.lang_if_different(language, text_language)],
        [
          card.title_link(
            route.href(site, route.NewsItem(item.slug), language),
            [html.text(text.title)],
          ),
        ],
      ),
      case text.summary {
        Some(summary) ->
          html.p(
            [
              attribute.class("text-small text-muted"),
              document.lang_if_different(language, text_language),
            ],
            [html.text(summary)],
          )
        None -> element.none()
      },
      document.in_swedish_label(language, text_language),
    ],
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
