// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/language.{type Language}
import ubs_website/data/musician.{type Musician}
import ubs_website/route
import ubs_website/site.{type Site}
import ubs_website/view/card
import ubs_website/view/document.{type Meta, Meta}
import ubs_website/view/picture

// PAGES -----------------------------------------------------------------------

pub fn detail_view(
  site: Site,
  language: Language,
  musician: Musician,
) -> List(Element(a)) {
  let #(presentation, text_language) = musician.presentation(musician, language)

  [
    html.article([], [
      document.back_link(
        route.href(site, route.About, language) <> "#" <> section_id,
        language.pick(
          language,
          swedish: "Alla musiker",
          english: "All musicians",
        ),
      ),
      html.div([attribute.class("grid gap-8 md:grid-cols-3")], [
        case musician.image {
          Some(image) ->
            html.img([
              attribute.alt(""),
              attribute.class(
                "aspect-2/3 w-full max-w-64 rounded-lg object-cover md:max-w-none",
              ),
              ..picture.attributes(
                site,
                image,
                sizes: "(min-width: 768px) 330px, 256px",
              )
            ])
          None -> element.none()
        },
        html.div([attribute.class("md:col-span-2")], [
          html.h1([attribute.class("mb-2 text-h1 font-bold")], [
            html.text(musician.name),
          ]),
          html.p(
            [
              attribute.class("label-type mb-8 text-muted"),
              document.lang_if_different(language, text_language),
            ],
            [html.text(presentation.instrument)],
          ),
          document.fallback_notice(language, text_language),
          document.prose(
            [document.lang_if_different(language, text_language)],
            presentation.body,
          ),
        ]),
      ]),
    ]),
  ]
}

pub fn detail_meta(language: Language, musician: Musician) -> Meta {
  let #(presentation, _) = musician.presentation(musician, language)

  Meta(
    title: musician.name,
    description: musician.name <> ", " <> presentation.instrument,
    route: route.Musician(musician.slug),
    image: musician.image,
  )
}

fn title(language: Language) -> String {
  language.pick(
    language,
    swedish: "Möt våra musiker",
    english: "Meet our musicians",
  )
}

// COMPONENTS ------------------------------------------------------------------

/// The about page section's id, which the presentations link back to.
///
const section_id = "musiker"

/// A section on the about page with a card per musician.
///
pub fn about_section(
  site: Site,
  language: Language,
  musicians: List(Musician),
) -> Element(a) {
  case musicians {
    [] -> element.none()
    _ ->
      html.section([attribute.class("flex flex-col gap-6")], [
        html.h2(
          [attribute.id(section_id), attribute.class("text-h2 font-bold")],
          [html.text(title(language))],
        ),
        html.ul(
          [attribute.class("grid grid-cols-2 gap-6 md:grid-cols-4")],
          list.map(musicians, fn(musician) {
            html.li([], [card(site, language, musician)])
          }),
        ),
      ])
  }
}

/// A musician's photo, name and instrument, with a visible "read more" line,
/// since a tap target is not obvious from a photo alone on a phone. The whole
/// card links to the presentation; the "read more" line is for the eye only,
/// since the name's link already says where it goes.
///
fn card(site: Site, language: Language, musician: Musician) -> Element(a) {
  let #(presentation, text_language) = musician.presentation(musician, language)

  card.view(
    site,
    media: case musician.image {
      Some(image) ->
        card.Media(
          html.img([
            attribute.alt(""),
            attribute.attribute("loading", "lazy"),
            attribute.class("aspect-2/3 w-full object-cover"),
            ..picture.attributes(
              site,
              image,
              sizes: "(min-width: 1024px) 240px, (min-width: 768px) 25vw, 50vw",
            )
          ]),
        )
      None -> card.NoMedia
    },
    click: card.WholeCard,
    body: [
      card.title(card.H3, [], [
        card.title_link(
          route.href(site, route.Musician(musician.slug), language),
          [html.text(musician.name)],
        ),
      ]),
      html.p(
        [
          attribute.class("mb-2 text-small text-muted"),
          document.lang_if_different(language, text_language),
        ],
        [html.text(presentation.instrument)],
      ),
      html.p(
        [
          attribute.class(
            "mt-auto text-small font-semibold text-primary group-hover/card:underline group-has-[.card-link:focus-visible]/card:underline",
          ),
          attribute.aria_hidden(True),
        ],
        [
          html.text(language.pick(
            language,
            swedish: "Läs presentationen →",
            english: "Read the presentation →",
          )),
        ],
      ),
    ],
  )
}
