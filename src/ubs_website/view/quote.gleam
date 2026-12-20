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
import ubs_website/view/icon

// VIEW ------------------------------------------------------------------------

/// The quotes marked for the home page, if any are: two side by side (one on
/// a phone) in a row that scrolls sideways, with buttons to step through it.
/// The buttons stay hidden until `assets/js/carousel.js` shows them; without
/// it the row still scrolls by swiping or with the keyboard. Long quotes are
/// cut short, with a button that shows the whole quote.
///
pub fn featured_view(
  site: Site,
  language: Language,
  quotes: List(Quote),
) -> Result(Element(a), Nil) {
  case list.filter(quotes, fn(quote) { quote.featured }) {
    [] -> Error(Nil)
    featured ->
      Ok(
        html.div(
          [
            attribute.attribute("data-carousel", ""),
            attribute.attribute("role", "region"),
            attribute.attribute(
              "aria-roledescription",
              language.pick(language, swedish: "karusell", english: "carousel"),
            ),
            attribute.attribute("aria-label", title(language)),
            attribute.class("flex flex-col gap-4"),
          ],
          [
            html.ul(
              [
                attribute.id("sagt-om-oss-karusell"),
                attribute.attribute("data-carousel-track", ""),
                attribute.attribute("tabindex", "0"),
                attribute.class(
                  "-mr-4 flex snap-x snap-mandatory overflow-x-auto focus-visible:outline-2 focus-visible:outline-primary",
                ),
              ],
              list.index_map(featured, fn(quote, index) {
                html.li(
                  [
                    attribute.class(
                      "flex w-full shrink-0 snap-start pr-4 md:w-1/2",
                    ),
                  ],
                  [
                    html.div(
                      [
                        attribute.class(
                          "flex w-full rounded-lg border border-base-300 bg-card p-6",
                        ),
                      ],
                      [
                        card(
                          site,
                          language,
                          quote,
                          Shortened(id: "citat-" <> int.to_string(index + 1)),
                        ),
                      ],
                    ),
                  ],
                )
              }),
            ),
            html.div(
              [
                attribute.attribute("data-carousel-buttons", ""),
                attribute.attribute("hidden", ""),
                attribute.class("flex gap-2"),
              ],
              [
                step_button(
                  "data-carousel-previous",
                  language.pick(
                    language,
                    swedish: "Föregående citat",
                    english: "Previous quotes",
                  ),
                  icon.arrow_left("size-6"),
                ),
                step_button(
                  "data-carousel-next",
                  language.pick(
                    language,
                    swedish: "Nästa citat",
                    english: "Next quotes",
                  ),
                  icon.arrow_right("size-6"),
                ),
              ],
            ),
          ],
        ),
      )
  }
}

fn step_button(data: String, label: String, arrow: Element(a)) -> Element(a) {
  html.button(
    [
      attribute.type_("button"),
      attribute.attribute(data, ""),
      attribute.attribute("aria-controls", "sagt-om-oss-karusell"),
      attribute.attribute("aria-label", label),
      attribute.class(
        "flex size-10 items-center justify-center rounded-sm border border-base-300 bg-card text-primary hover:border-primary aria-disabled:cursor-default aria-disabled:text-muted aria-disabled:hover:border-base-300 focus-visible:outline-2 focus-visible:outline-primary",
      ),
    ],
    [arrow],
  )
}

/// Every quote as its own card, in two columns (one on a phone) that read
/// left to right but stack without lining up across, inside a panel that scrolls by itself so
/// the about page stays short. The columns are balanced inside the panel,
/// so they scroll together. The panel takes keyboard focus, so it can be
/// scrolled without a mouse, and a fade at its foot shows there is more.
///
pub fn all_view(
  site: Site,
  language: Language,
  quotes: List(Quote),
) -> Element(a) {
  case quotes {
    [] -> element.none()
    _ ->
      html.section([attribute.class("flex flex-col gap-6")], [
        html.h2(
          [
            attribute.id("sagt-om-oss"),
            attribute.class("text-h2 font-bold"),
          ],
          [html.text(title(language))],
        ),
        html.div([attribute.class("relative")], [
          html.div(
            [
              attribute.class(
                "max-h-160 overflow-y-auto rounded-lg focus-visible:outline-2 focus-visible:outline-primary",
              ),
              attribute.attribute("tabindex", "0"),
              attribute.attribute("role", "region"),
              attribute.attribute("aria-labelledby", "sagt-om-oss"),
            ],
            [
              // Dealt alternately into two columns, so the quotes read left
              // to right, row by row, while each column stacks its cards
              // without gaps. On a phone the columns dissolve
              // (`display: contents`) and `order` puts the quotes back in
              // sequence in one column.
              html.div(
                [
                  attribute.class(
                    "flex flex-col gap-6 pb-16 md:grid md:grid-cols-2 md:items-start",
                  ),
                ],
                [
                  column(site, language, quotes, 0),
                  column(site, language, quotes, 1),
                ],
              ),
            ],
          ),
          html.div(
            [
              attribute.class(
                "pointer-events-none absolute inset-x-0 bottom-0 h-16 bg-linear-to-t from-base-100",
              ),
              attribute.aria_hidden(True),
            ],
            [],
          ),
        ]),
      ])
  }
}

/// Every other quote, starting at `offset`, as one column of cards.
///
fn column(
  site: Site,
  language: Language,
  quotes: List(Quote),
  offset: Int,
) -> Element(a) {
  html.ul(
    [attribute.class("contents md:flex md:flex-col md:gap-6")],
    list.index_map(quotes, fn(quote, index) { #(quote, index) })
      |> list.filter(fn(pair) { pair.1 % 2 == offset })
      |> list.map(fn(pair) {
        let #(quote, index) = pair
        html.li(
          [
            attribute.style("order", int.to_string(index)),
            attribute.class(
              "flex rounded-lg border border-base-300 bg-card p-6",
            ),
          ],
          [card(site, language, quote, Full)],
        )
      }),
  )
}

pub fn title(language: Language) -> String {
  language.pick(language, swedish: "Sagt om oss", english: "What they say")
}

// COMPONENTS ------------------------------------------------------------------

/// How much of a quote's text a card shows.
///
type Length {
  Full
  /// A few lines, ending in an ellipsis, with a button that shows the rest.
  /// `assets/js/expand.js` does the shortening, so without it the whole
  /// quote shows; the id ties the button to the text it expands.
  Shortened(id: String)
}

fn card(
  site: Site,
  language: Language,
  quote: Quote,
  length: Length,
) -> Element(a) {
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
      [
        html.p(
          case length {
            Full -> []
            Shortened(id:) -> [
              attribute.id(id),
              attribute.attribute("data-expandable-text", ""),
              attribute.class("data-shortened:line-clamp-6"),
            ]
          },
          [html.text(marks(quote.language, quote.text))],
        ),
      ],
    ),
    case length {
      Full -> element.none()
      Shortened(id:) ->
        html.button(
          [
            attribute.type_("button"),
            attribute.attribute("data-expandable-toggle", ""),
            attribute.attribute("hidden", ""),
            attribute.attribute("aria-controls", id),
            attribute.attribute("aria-expanded", "false"),
            attribute.attribute(
              "data-label-less",
              language.pick(
                language,
                swedish: "Visa mindre",
                english: "Show less",
              ),
            ),
            attribute.class(
              "self-start text-small text-primary underline focus-visible:outline-2 focus-visible:outline-primary",
            ),
          ],
          [
            html.text(language.pick(
              language,
              swedish: "Visa hela citatet",
              english: "Show the whole quote",
            )),
          ],
        )
    },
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
