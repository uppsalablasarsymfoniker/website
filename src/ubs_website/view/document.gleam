// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language, English, Swedish}
import ubs_website/data/settings.{type Settings, type Sponsor}
import ubs_website/route.{type Route}
import ubs_website/site.{type Site}
import ubs_website/view/icon

// TYPES -----------------------------------------------------------------------

pub type Meta {
  Meta(
    title: String,
    description: String,
    route: Route,
    /// An image for link previews, as a path from the site root. Pages without
    /// one use `/images/og-default.jpg`, the group photo with the orchestra's
    /// mark.
    image: Option(String),
  )
}

/// The metadata of a page made from an entry's text: its title, and its
/// summary as the description.
///
pub fn meta(text: Text, route: Route, image: Option(String)) -> Meta {
  Meta(
    title: text.title,
    description: option.unwrap(text.summary, ""),
    route:,
    image:,
  )
}

// CONSTANTS -------------------------------------------------------------------

const site_name = "Uppsala Blåsarsymfoniker"

const navigation = [
  route.Concerts,
  route.News,
  route.Competitions,
  route.Videos,
  route.About,
  route.Join,
  route.Contact,
]

// VIEW ------------------------------------------------------------------------

/// A complete HTML page: head metadata, header, the given body, and footer.
///
/// `banner` goes across the full width of the window between the header and
/// the body, as on the home page; other pages pass `element.none()`.
///
pub fn view(
  site: Site,
  settings: Settings,
  language: Language,
  meta: Meta,
  banner: Element(a),
  body: List(Element(a)),
) -> Element(a) {
  html.html([attribute.lang(language.code(language))], [
    head(site, language, meta),
    html.body([attribute.class("flex min-h-screen flex-col")], [
      skip_link(language),
      header(site, language, Some(meta.route)),
      html.main([attribute.id("main"), attribute.class("flex-1")], [
        banner,
        html.div([attribute.class("mx-auto w-full max-w-5xl px-4 py-12")], body),
      ]),
      footer(
        site,
        settings,
        contact: language.pick(language, swedish: "Kontakt", english: "Contact"),
        support: language.pick(
          language,
          swedish: "Med stöd av",
          english: "Supported by",
        ),
      ),
    ]),
  ])
}

/// A list page's heading and the intro editors write for it, which may be
/// empty.
///
pub fn page_intro(text: Text) -> Element(a) {
  case string.trim(text.body) {
    "" ->
      html.h1([attribute.class("mb-8 text-h1 font-bold")], [
        html.text(text.title),
      ])
    _ ->
      element.fragment([
        html.h1([attribute.class("mb-4 text-h1 font-bold")], [
          html.text(text.title),
        ]),
        prose([attribute.class("mb-8")], text.body),
      ])
  }
}

/// Markdown rendered to HTML, styled by the `prose` utility.
///
pub fn prose(
  attributes: List(attribute.Attribute(a)),
  html: String,
) -> Element(a) {
  element.unsafe_raw_html(
    "",
    "div",
    [attribute.class("prose"), ..attributes],
    html,
  )
}

/// The page title shown in the browser tab and in link previews.
///
pub fn full_title(meta: Meta) -> String {
  case meta.route {
    route.Home -> site_name
    route.About
    | route.Join
    | route.Contact
    | route.Concerts
    | route.Concert(_)
    | route.ConcertYear(_)
    | route.News
    | route.NewsItem(_)
    | route.Competitions
    | route.Musician(_)
    | route.Videos -> meta.title <> " – " <> site_name
  }
}

/// The page the host serves for any missing path (`404.html`, see
/// `wrangler.jsonc`). It is the same file for
/// both languages, so it speaks both, and every link is absolute.
///
pub fn not_found(site: Site, settings: Settings) -> Element(a) {
  html.html([attribute.lang("sv")], [
    html.head(
      [],
      list.flatten([
        charset_and_viewport(),
        [
          html.title([], "Sidan finns inte – " <> site_name),
          html.meta([attribute.name("robots"), attribute.content("noindex")]),
        ],
        icon_styles_and_analytics(site),
      ]),
    ),
    html.body([attribute.class("flex min-h-screen flex-col")], [
      header(site, Swedish, None),
      html.main(
        [
          attribute.id("main"),
          attribute.class(
            "mx-auto grid w-full max-w-5xl flex-1 gap-12 px-4 py-12 md:grid-cols-2",
          ),
        ],
        [
          not_found_message(
            site,
            Swedish,
            "Sidan finns inte",
            "Sidan du letar efter finns inte, eller har flyttat.",
            "Till startsidan",
          ),
          not_found_message(
            site,
            English,
            "Page not found",
            "The page you are looking for does not exist, or has moved.",
            "Go to the home page",
          ),
        ],
      ),
      footer(
        site,
        settings,
        contact: "Kontakt · Contact",
        support: "Med stöd av · Supported by",
      ),
    ]),
  ])
}

fn not_found_message(
  site: Site,
  language: Language,
  title: String,
  message: String,
  link: String,
) -> Element(a) {
  html.div([attribute.lang(language.code(language))], [
    html.h1([attribute.class("mb-4 text-h1 font-bold")], [html.text(title)]),
    html.p([attribute.class("mb-6")], [html.text(message)]),
    html.a(
      [
        attribute.href(route.href(site, route.Home, language)),
        attribute.class("text-primary underline"),
      ],
      [html.text(link)],
    ),
  ])
}

// TRANSLATIONS ----------------------------------------------------------------

/// A note on an English page whose text is only available in Swedish.
///
pub fn fallback_notice(
  language: Language,
  text_language: Language,
) -> Element(a) {
  case language, text_language {
    English, Swedish ->
      html.p([attribute.class("mb-6"), attribute.lang("en")], [
        swedish_label(),
      ])
    English, English | Swedish, _ -> element.none()
  }
}

/// The "In Swedish" label, on an item whose text is shown in another
/// language than the page's.
///
pub fn in_swedish_label(
  language: Language,
  text_language: Language,
) -> Element(a) {
  case language == text_language {
    True -> element.none()
    False -> swedish_label()
  }
}

fn swedish_label() -> Element(a) {
  html.span(
    [
      attribute.lang("en"),
      attribute.class(
        "inline-block self-start rounded-md bg-base-200 px-2 py-1 text-small text-muted",
      ),
    ],
    [html.text("In Swedish")],
  )
}

/// `lang` for text in another language than the page around it.
///
pub fn lang_if_different(
  page_language: Language,
  text_language: Language,
) -> attribute.Attribute(a) {
  case page_language == text_language {
    True -> attribute.none()
    False -> attribute.lang(language.code(text_language))
  }
}

// COMPONENTS ------------------------------------------------------------------

/// The link back to the list a page belongs to, above its title.
///
pub fn back_link(href: String, label: String) -> Element(a) {
  html.p([attribute.class("mb-4")], [
    html.a(
      [
        attribute.href(href),
        attribute.class("text-small text-primary hover:underline"),
      ],
      [html.text("← " <> label)],
    ),
  ])
}

/// A link onward after a selection, such as to every concert.
///
pub fn more_link(href: String, label: String) -> Element(a) {
  html.p([], [
    html.a([attribute.href(href), attribute.class("text-primary underline")], [
      html.text(label <> " →"),
    ]),
  ])
}

/// A link styled as the site's primary button.
///
pub fn button_link(href: String, label: String) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "inline-block rounded-sm bg-primary px-5 py-2 font-semibold text-primary-content hover:bg-primary-hover",
      ),
    ],
    [html.text(label)],
  )
}

pub fn section_heading(title: String) -> Element(a) {
  html.h2([attribute.class("text-h2 font-bold")], [html.text(title)])
}

// HEAD ------------------------------------------------------------------------

fn head(site: Site, language: Language, meta: Meta) -> Element(a) {
  let title = full_title(meta)
  // The default image states its size so services can show it large the
  // first time a page is shared.
  let image = case meta.image {
    Some(image) -> [property("og:image", site.url <> image)]
    None -> [
      property("og:image", site.url <> "/images/og-default.jpg"),
      property("og:image:width", "1200"),
      property("og:image:height", "630"),
      property(
        "og:image:alt",
        language.pick(
          language,
          swedish: "Uppsala Blåsarsymfoniker längs Fyrisån, med domkyrkan i bakgrunden, och orkesterns märke.",
          english: "Uppsala Blåsarsymfoniker along the Fyris river, with the cathedral behind, and the orchestra's mark.",
        ),
      ),
    ]
  }

  html.head(
    [],
    list.flatten([
      charset_and_viewport(),
      [
        html.title([], title),
        html.meta([
          attribute.name("description"),
          attribute.content(meta.description),
        ]),
        html.link([
          attribute.rel("canonical"),
          attribute.href(route.url(site, meta.route, language)),
        ]),
        element.fragment(
          list.map(language.all, fn(other) {
            html.link([
              attribute.rel("alternate"),
              attribute.attribute("hreflang", language.code(other)),
              attribute.href(route.url(site, meta.route, other)),
            ])
          }),
        ),

        // OPEN GRAPH --------------------------------------------------------------
        property("og:site_name", site_name),
        property("og:title", title),
        property("og:description", meta.description),
        property("og:url", route.url(site, meta.route, language)),
        element.fragment(image),
        property("og:type", "website"),
        property(
          "og:locale",
          language.pick(language, swedish: "sv_SE", english: "en_GB"),
        ),
        html.meta([
          attribute.name("twitter:card"),
          attribute.content("summary_large_image"),
        ]),
      ],
      icon_styles_and_analytics(site),
      scripts(site),
    ]),
  )
}

fn charset_and_viewport() -> List(Element(a)) {
  [
    html.meta([attribute.charset("utf-8")]),
    html.meta([
      attribute.name("viewport"),
      attribute.content("width=device-width, initial-scale=1"),
    ]),
  ]
}

fn icon_styles_and_analytics(site: Site) -> List(Element(a)) {
  [
    html.link([
      attribute.rel("icon"),
      attribute.type_("image/svg+xml"),
      attribute.href(route.asset(site, "/images/favicon.svg")),
    ]),
    html.link([
      attribute.rel("stylesheet"),
      attribute.href(route.asset(site, "/css/site.css")),
    ]),
    font_preloads(site),
    analytics(site.analytics_token),
  ]
}

/// Starts downloading the text and heading fonts alongside the stylesheet,
/// instead of after it has been parsed, so the fallback font shows for as
/// short a time as possible. Only the `latin` subsets: they cover Swedish,
/// and every page uses them.
///
fn font_preloads(site: Site) -> Element(a) {
  element.fragment(
    list.map(["source-sans-3-latin", "playfair-display-latin"], fn(font) {
      html.link([
        attribute.rel("preload"),
        attribute.href(route.asset(site, "/fonts/" <> font <> ".woff2")),
        attribute.attribute("as", "font"),
        attribute.type_("font/woff2"),
        // Fonts are always fetched in CORS mode; without this the preloaded
        // copy isn't reused and the font downloads twice.
        attribute.attribute("crossorigin", ""),
      ])
    }),
  )
}

/// The logo with the name in two lines of capitals beside the mark, as one
/// outlined image; the name is its alt text. The width and height are the
/// SVG's proportions (viewBox 296.96 × 66.52), so the browser reserves the
/// space before the file arrives; `class` sets the size.
///
fn logo(
  site: Site,
  file: String,
  class: String,
  extra: List(Attribute(a)),
) -> Element(a) {
  html.img([
    attribute.src(route.asset(site, "/images/" <> file)),
    attribute.width(2970),
    attribute.height(665),
    attribute.alt(site_name),
    attribute.class(class),
    ..extra
  ])
}

fn property(name: String, content: String) -> Element(a) {
  html.meta([attribute.attribute("property", name), attribute.content(content)])
}

/// Cloudflare Web Analytics: cookie-free, so no consent banner is needed.
///
fn analytics(token: Option(String)) -> Element(a) {
  case token {
    None -> element.none()
    Some(token) ->
      html.script(
        [
          attribute.attribute("defer", ""),
          attribute.src("https://static.cloudflareinsights.com/beacon.min.js"),
          attribute.attribute(
            "data-cf-beacon",
            "{\"token\": \"" <> token <> "\"}",
          ),
        ],
        "",
      )
  }
}

/// The site's scripts, in `assets/js/`:
///
/// - `carousel.js`: previous and next buttons for rows that scroll sideways.
/// - `expand.js`: shortened texts with a button that shows the rest.
/// - `video.js`: videos that start playing in the page when pressed, rather
///   than opening YouTube.
///
fn scripts(site: Site) -> List(Element(a)) {
  list.map(["carousel.js", "expand.js", "video.js"], fn(file) {
    html.script(
      [
        attribute.attribute("defer", ""),
        attribute.src(route.asset(site, "/js/" <> file)),
      ],
      "",
    )
  })
}

// HEADER ----------------------------------------------------------------------

fn skip_link(language: Language) -> Element(a) {
  html.a(
    [
      attribute.href("#main"),
      attribute.class(
        "sr-only focus:not-sr-only focus:absolute focus:top-2 focus:left-2 focus:rounded-sm focus:bg-primary focus:px-4 focus:py-2 focus:text-primary-content",
      ),
    ],
    [
      html.text(language.pick(
        language,
        swedish: "Hoppa till innehållet",
        english: "Skip to content",
      )),
    ],
  )
}

fn header(
  site: Site,
  language: Language,
  current: Option(Route),
) -> Element(a) {
  html.header([attribute.class("border-b border-base-300")], [
    html.div(
      [
        attribute.class(
          "mx-auto flex max-w-5xl flex-wrap items-center gap-x-6 gap-y-3 px-4 py-4",
        ),
      ],
      [
        html.a(
          [
            attribute.href(route.href(site, route.Home, language)),
            // Grows to fill the row, keeping the language switch at its end.
            attribute.class("flex flex-1 items-center"),
          ],
          [
            logo(
              site,
              "ubs-logotyp-liggande-rod.svg",
              "h-14 w-auto md:h-18",
              [],
            ),
          ],
        ),
        // On narrow screens the menu wraps onto its own rows below the logo
        // and the language switch; on wide screens all three share a row.
        html.nav(
          [
            attribute.class("order-last w-full lg:order-none lg:w-auto"),
            attribute.attribute(
              "aria-label",
              language.pick(
                language,
                swedish: "Huvudmeny",
                english: "Main menu",
              ),
            ),
          ],
          [
            html.ul(
              [
                attribute.class(
                  "flex flex-wrap items-center gap-x-4 gap-y-1 lg:gap-x-5",
                ),
              ],
              list.map(navigation, fn(target) {
                html.li([], [nav_link(site, language, current, target)])
              }),
            ),
          ],
        ),
        language_switch(site, language, current),
      ],
    ),
  ])
}

fn nav_link(
  site: Site,
  language: Language,
  current: Option(Route),
  target: Route,
) -> Element(a) {
  let is_current = case current {
    Some(current) -> section(current) == section(target)
    None -> False
  }

  html.a(
    [
      attribute.href(route.href(site, target, language)),
      attribute.class("hover:text-primary"),
      case is_current {
        True -> attribute.attribute("aria-current", "page")
        False -> attribute.none()
      },
      // Weight stays the same, so the links don't shift from page to page.
      attribute.classes([
        #("text-primary underline decoration-2 underline-offset-8", is_current),
      ]),
    ],
    [html.text(nav_label(target, language))],
  )
}

/// Concert and news pages highlight their section in the navigation, and the
/// musicians' presentations, which aren't in it, highlight About.
///
fn section(route: Route) -> Route {
  case route {
    route.Concert(_) | route.ConcertYear(_) -> route.Concerts
    route.NewsItem(_) -> route.News
    route.Musician(_) -> route.About
    route.Home
    | route.About
    | route.Join
    | route.Contact
    | route.Concerts
    | route.News
    | route.Competitions
    | route.Videos -> route
  }
}

fn nav_label(target: Route, language: Language) -> String {
  case target {
    route.Home -> language.pick(language, swedish: "Hem", english: "Home")
    route.Concerts | route.Concert(_) | route.ConcertYear(_) ->
      language.pick(language, swedish: "Konserter", english: "Concerts")
    route.News | route.NewsItem(_) ->
      language.pick(language, swedish: "Nyheter", english: "News")
    route.About -> language.pick(language, swedish: "Om oss", english: "About")
    route.Join ->
      language.pick(language, swedish: "Bli medlem", english: "Join")
    route.Contact ->
      language.pick(language, swedish: "Kontakt", english: "Contact")
    route.Competitions ->
      language.pick(language, swedish: "Tävlingar", english: "Competitions")
    route.Musician(_) ->
      language.pick(
        language,
        swedish: "Möt våra musiker",
        english: "Meet our musicians",
      )
    route.Videos ->
      language.pick(language, swedish: "Filmklipp", english: "Videos")
  }
}

fn language_switch(
  site: Site,
  language: Language,
  current: Option(Route),
) -> Element(a) {
  // The visible code begins the accessible name, so speech users can say
  // what they see.
  let #(other, name, code) = case language {
    Swedish -> #(English, "English", "EN")
    English -> #(Swedish, "Svenska", "SV")
  }

  html.a(
    [
      attribute.href(route.href(site, option.unwrap(current, route.Home), other)),
      attribute.lang(language.code(other)),
      attribute.attribute("hreflang", language.code(other)),
      attribute.attribute("aria-label", name),
      attribute.attribute("title", name),
      attribute.class(
        "inline-flex min-h-10 items-center gap-1 rounded-sm px-2 text-small font-bold hover:text-primary",
      ),
    ],
    [icon.globe("size-5"), html.text(code)],
  )
}

// FOOTER ----------------------------------------------------------------------

/// The site footer. `contact` heads the contact column and `support` the
/// sponsor strip, in the page's language, or in both on the bilingual 404
/// page.
///
fn footer(
  site: Site,
  settings: Settings,
  contact contact: String,
  support support: String,
) -> Element(a) {
  html.footer([attribute.class("bg-neutral text-neutral-content")], [
    html.div(
      [
        attribute.class(
          "mx-auto flex max-w-5xl flex-col gap-8 px-4 py-12 md:flex-row md:items-start md:justify-between",
        ),
      ],
      [
        logo(
          site,
          "ubs-logotyp-liggande-vit.svg",
          "h-14 w-auto self-start",
          // Far down every page, so it waits until the reader nears it.
          [attribute.attribute("loading", "lazy")],
        ),
        html.div([attribute.class("flex flex-col gap-2")], [
          html.h2([attribute.class("label-type font-body text-muted-inverse")], [
            html.text(contact),
          ]),
          html.a(
            [
              attribute.href("mailto:" <> settings.email),
              attribute.class("hover:underline"),
            ],
            [html.text(settings.email)],
          ),
          case settings.facebook, settings.instagram {
            None, None -> element.none()
            facebook, instagram ->
              // Pulled left so the first icon lines up with the text above,
              // keeping its full tap area.
              html.div([attribute.class("-ml-2 flex")], [
                social_link(facebook, "Facebook", icon.facebook),
                social_link(instagram, "Instagram", icon.instagram),
              ])
          },
        ]),
      ],
    ),
    sponsors(site, settings.sponsors, support),
  ])
}

/// The supporters below the contact details, as white logos on the dark
/// footer, each linking to its site; a supporter without a logo by name.
/// Uppsala kommun's brand rules ask for clear space around its logo, and for
/// its services' names to stand apart from it: hence the wide gaps.
///
fn sponsors(
  site: Site,
  sponsors: List(Sponsor),
  heading: String,
) -> Element(a) {
  case sponsors {
    [] -> element.none()
    _ ->
      html.div([attribute.class("border-t border-muted-inverse/30")], [
        html.div(
          [
            attribute.class(
              "mx-auto flex max-w-5xl flex-col gap-4 px-4 py-8 md:flex-row md:items-center md:gap-12",
            ),
          ],
          [
            html.h2(
              [attribute.class("label-type font-body text-muted-inverse")],
              [html.text(heading)],
            ),
            html.ul(
              [
                attribute.class("flex flex-wrap items-center gap-x-12 gap-y-6"),
              ],
              list.map(sponsors, fn(sponsor) {
                let content = case sponsor.logo {
                  Some(logo) ->
                    html.img([
                      attribute.src(route.asset(site, logo)),
                      attribute.alt(sponsor.name),
                      attribute.attribute("loading", "lazy"),
                      attribute.class("h-10 w-auto"),
                    ])
                  None ->
                    html.span([attribute.class("font-semibold")], [
                      html.text(sponsor.name),
                    ])
                }
                html.li([], [
                  case sponsor.url {
                    Some(url) ->
                      html.a(
                        [
                          attribute.href(url),
                          attribute.class("block hover:opacity-80"),
                        ],
                        [content],
                      )
                    None -> content
                  },
                ])
              }),
            ),
          ],
        ),
      ])
  }
}

fn social_link(
  url: Option(String),
  label: String,
  icon: fn(String) -> Element(a),
) -> Element(a) {
  case url {
    Some(url) ->
      html.a(
        [
          attribute.href(url),
          attribute.attribute("aria-label", label),
          attribute.class(
            "inline-flex size-10 items-center justify-center hover:text-accent",
          ),
        ],
        [icon("size-6")],
      )
    None -> element.none()
  }
}
