// IMPORTS ---------------------------------------------------------------------

import gleam/int
import gleam/list
import gleam/option.{None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/language.{type Language, English, Swedish}
import ubs_website/data/quote.{type Quote}
import ubs_website/route
import ubs_website/site.{type Site}

// VIEW ------------------------------------------------------------------------

/// The quotes marked for the home page, side by side, if any are.
///
pub fn featured_view(
  site: Site,
  language: Language,
  quotes: List(Quote),
) -> Result(Element(a), Nil) {
  case list.filter(quotes, fn(quote) { quote.featured }) {
    [] -> Error(Nil)
    featured ->
      Ok(html.ul(
        [attribute.class("grid gap-6 md:grid-cols-3")],
        list.map(featured, fn(quote) {
          html.li(
            [
              attribute.class(
                "flex rounded-lg border border-base-300 bg-card p-6",
              ),
            ],
            [card(site, language, quote)],
          )
        }),
      ))
  }
}

/// Every quote, in a panel that scrolls by itself so the about page stays
/// short. The panel takes keyboard focus, so it can be scrolled without a
/// mouse, and a fade at its foot shows there is more below.
///
pub fn all_view(
  site: Site,
  language: Language,
  quotes: List(Quote),
) -> Element(a) {
  case quotes {
    [] -> element.none()
    _ ->
      html.section([attribute.class("mt-16")], [
        html.h2(
          [
            attribute.id("sagt-om-oss"),
            attribute.class("mb-6 text-h2 font-bold"),
          ],
          [html.text(title(language))],
        ),
        html.div([attribute.class("relative max-w-(--container-prose)")], [
          html.ul(
            [
              attribute.class(
                "flex max-h-144 flex-col gap-8 overflow-y-auto rounded-lg border border-base-300 bg-card p-6 pb-16 focus-visible:outline-2 focus-visible:outline-primary",
              ),
              attribute.attribute("tabindex", "0"),
              attribute.attribute("aria-labelledby", "sagt-om-oss"),
            ],
            list.map(quotes, fn(quote) {
              html.li([], [card(site, language, quote)])
            }),
          ),
          html.div(
            [
              attribute.class(
                "pointer-events-none absolute inset-x-px bottom-px h-16 rounded-b-lg bg-linear-to-t from-card",
              ),
              attribute.aria_hidden(True),
            ],
            [],
          ),
        ]),
      ])
  }
}

pub fn title(language: Language) -> String {
  language.pick(language, swedish: "Sagt om oss", english: "What they say")
}

// COMPONENTS ------------------------------------------------------------------

fn card(site: Site, language: Language, quote: Quote) -> Element(a) {
  let role = case language, quote.role_english {
    English, Some(role) -> role
    English, None | Swedish, _ -> quote.role
  }
  // The role falls back to Swedish on an English page.
  let role_language = case language, quote.role_english {
    English, None -> attribute.lang("sv")
    English, Some(_) | Swedish, _ -> attribute.none()
  }

  html.figure([attribute.class("flex flex-col gap-4")], [
    html.blockquote(
      [
        case quote.language == language.code(language) {
          True -> attribute.none()
          False -> attribute.lang(quote.language)
        },
      ],
      [html.p([], [html.text(marks(quote.language, quote.text))])],
    ),
    html.figcaption([attribute.class("mt-auto flex items-center gap-3")], [
      case quote.portrait {
        Some(portrait) ->
          html.img([
            attribute.src(route.asset(site, portrait)),
            attribute.alt(""),
            attribute.width(48),
            attribute.height(64),
            attribute.attribute("loading", "lazy"),
            attribute.class("h-16 w-12 shrink-0 rounded-md object-cover"),
          ])
        None -> element.none()
      },
      html.span([attribute.class("flex flex-col")], [
        html.span([attribute.class("font-semibold")], [html.text(quote.name)]),
        html.span([attribute.class("text-small text-muted")], [
          html.span([role_language], [html.text(role)]),
          html.text(", " <> int.to_string(quote.year)),
        ]),
      ]),
    ]),
  ])
}

/// Swedish and Danish open and close a quote with the same mark; English
/// uses a pair.
///
fn marks(language_code: String, text: String) -> String {
  case language_code {
    "en" -> "“" <> text <> "”"
    _ -> "”" <> text <> "”"
  }
}
