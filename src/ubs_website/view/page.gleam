// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import gleam/uri
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/data/concert.{type Concert}
import ubs_website/data/entry.{type Text}
import ubs_website/data/language.{type Language}
import ubs_website/data/news.{type NewsItem}
import ubs_website/data/page.{type Banner, type Booking, type Home, type Press}
import ubs_website/data/quote.{type Quote}
import ubs_website/data/settings.{type Settings}
import ubs_website/data/video.{type Video}
import ubs_website/route.{type Route}
import ubs_website/site.{type Site}
import ubs_website/view/concert as concert_view
import ubs_website/view/document.{type Meta, Meta}
import ubs_website/view/icon
import ubs_website/view/news as news_view
import ubs_website/view/picture
import ubs_website/view/quote as quote_view
import ubs_website/view/video as video_view

// VIEW ------------------------------------------------------------------------

/// A general page: its title, its Markdown body, what belongs with the body
/// (`lead`, such as the contact details), and the sections after it.
///
pub fn view(
  text: Text,
  lead lead: List(Element(a)),
  sections sections: List(Element(a)),
) -> List(Element(a)) {
  [
    html.h1([attribute.class("mb-8 text-h1 font-bold")], [html.text(text.title)]),
    body(document.prose([], text.body), lead, sections),
  ]
}

/// The page's text, what belongs with it (`lead`, such as a button), and the
/// sections after it, further apart.
///
fn body(
  prose: Element(a),
  lead: List(Element(a)),
  sections: List(Element(a)),
) -> Element(a) {
  html.div([attribute.class("flex flex-col gap-16")], [
    html.div([attribute.class("flex flex-col gap-8")], [prose, ..lead]),
    ..sections
  ])
}

/// The home page below its banner: the introduction with buttons to join and
/// to book the orchestra, then the sections.
///
pub fn home_view(
  site: Site,
  language: Language,
  home: Home,
  sections: List(Element(a)),
) -> List(Element(a)) {
  [
    body(
      document.prose([], home.text.body),
      [
        html.p([attribute.class("flex flex-wrap gap-4")], [
          button_link(route.href(site, route.Join, language), home.join),
          outline_button_link(
            route.href(site, route.Contact, language)
              <> "#"
              <> booking_id(language),
            home.booking,
          ),
        ]),
      ],
      sections,
    ),
  ]
}

/// The photo across the top of the home page, edge to edge, with the slogan.
/// The orchestra stands at the photo's lower left and the cathedral in its
/// middle, so on wide screens the slogan sits at the lower right, over the
/// river, on a dark fade; narrower, where it would cover them, it sits on a
/// dark band under the photo.
///
pub fn banner(site: Site, banner: Banner) -> Element(a) {
  html.section([attribute.class("relative bg-neutral")], [
    html.div(
      [
        attribute.class(
          "relative aspect-4/3 max-h-160 w-full overflow-hidden md:aspect-21/9",
        ),
      ],
      [
        html.img([
          attribute.alt(banner.image_alt),
          attribute.attribute("fetchpriority", "high"),
          attribute.class(
            "absolute inset-0 size-full object-cover object-[50%_45%]",
          ),
          ..picture.attributes(site, banner.image, sizes: "100vw")
        ]),
        html.div(
          [
            attribute.class(
              "absolute inset-0 hidden bg-linear-to-tl from-neutral/90 via-neutral/65 via-45% to-transparent xl:block",
            ),
            attribute.aria_hidden(True),
          ],
          [],
        ),
      ],
    ),
    html.div(
      [
        attribute.class("xl:absolute xl:inset-0 xl:flex xl:items-end"),
      ],
      [
        html.div(
          [
            attribute.class(
              "mx-auto flex w-full max-w-5xl flex-col gap-2 px-4 py-6 xl:items-end xl:pb-12 xl:text-right",
            ),
          ],
          [
            html.p(
              [
                attribute.class(
                  "max-w-xl label-type text-accent xl:text-neutral-content",
                ),
              ],
              [
                html.text(banner.eyebrow),
              ],
            ),
            html.h1(
              [
                attribute.class(
                  "max-w-xl text-h1 font-bold text-neutral-content md:text-display",
                ),
              ],
              [html.text(banner.slogan)],
            ),
          ],
        ),
      ],
    ),
  ])
}

pub fn meta(text: Text, route: Route) -> Meta {
  Meta(
    title: text.title,
    description: option.unwrap(text.summary, ""),
    route:,
    image: None,
  )
}

/// A button that opens an email to the orchestra.
///
pub fn email_button(settings: Settings, language: Language) -> Element(a) {
  html.p([], [email_link(settings, language)])
}

fn email_link(settings: Settings, language: Language) -> Element(a) {
  button_link(
    "mailto:" <> settings.email,
    language.pick(language, swedish: "Mejla oss", english: "Email us"),
  )
}

/// A link styled as the site's primary button.
///
fn button_link(href: String, label: String) -> Element(a) {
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

/// The secondary button beside a primary one: outlined in UBS Red, filled
/// with Dark Red on hover, as hover is Dark Red everywhere. The outline is an
/// inset ring, so the button is as tall as the primary.
///
fn outline_button_link(href: String, label: String) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "inline-block rounded-sm px-5 py-2 font-semibold text-primary ring-2 ring-primary ring-inset hover:bg-primary-hover hover:text-primary-content hover:ring-primary-hover",
      ),
    ],
    [html.text(label)],
  )
}

/// The booking section on the contact page, which the home page's booking
/// box links to: the editors' text and a button to email the orchestra.
///
pub fn booking_section(
  settings: Settings,
  language: Language,
  booking: Booking,
) -> Element(a) {
  html.section(
    [
      attribute.id(booking_id(language)),
      attribute.class(
        "flex max-w-(--container-prose) scroll-mt-8 flex-col gap-6",
      ),
    ],
    [
      html.h2([attribute.class("text-h2 font-bold")], [
        html.text(booking.title),
      ]),
      document.prose([], booking.text),
      html.p([], [email_link(settings, language)]),
    ],
  )
}

/// The booking section's id, which the home page's booking button links to.
///
fn booking_id(language: Language) -> String {
  language.pick(language, swedish: "boka-oss", english: "book-us")
}

/// The press section on the contact page, shown while the settings name a
/// press folder: the editors' text, the group photo, and a button to the
/// folder.
///
pub fn press_section(
  site: Site,
  settings: Settings,
  language: Language,
  press: Press,
) -> Element(a) {
  case settings.press_folder {
    None -> element.none()
    Some(folder) ->
      html.section(
        [
          attribute.id("press"),
          attribute.class(
            "flex max-w-(--container-prose) scroll-mt-8 flex-col gap-6",
          ),
        ],
        [
          html.h2([attribute.class("text-h2 font-bold")], [
            html.text(language.pick(
              language,
              swedish: "Press",
              english: "Press",
            )),
          ]),
          document.prose([], press.text),
          html.p([], [
            html.text(press.email_lead <> " "),
            html.a(
              [
                attribute.href("mailto:" <> settings.email),
                attribute.class("text-primary underline"),
              ],
              [html.text(settings.email)],
            ),
            html.text("."),
          ]),
          html.figure([attribute.class("flex flex-col gap-2")], [
            html.img([
              attribute.alt(press.image_alt),
              attribute.attribute("loading", "lazy"),
              attribute.class("h-auto w-full rounded-md"),
              ..picture.attributes(
                site,
                press.image,
                sizes: "(min-width: 768px) 580px, 100vw",
              )
            ]),
            html.figcaption([attribute.class("text-small text-muted")], [
              html.text(press.caption),
            ]),
          ]),
          html.p([], [button_link(folder, press.button)]),
        ],
      )
  }
}

/// Contact details from the site settings.
///
pub fn contact_details(settings: Settings, language: Language) -> Element(a) {
  html.dl(
    [
      attribute.class(
        "grid items-baseline gap-x-8 gap-y-2 sm:grid-cols-[auto_1fr]",
      ),
    ],
    [
      detail(
        language.pick(language, swedish: "E-post", english: "Email"),
        Some(
          html.a(
            [
              attribute.href("mailto:" <> settings.email),
              attribute.class("text-primary underline"),
            ],
            [html.text(settings.email)],
          ),
        ),
      ),
      detail(
        language.pick(language, swedish: "Telefon", english: "Phone"),
        option.map(settings.phone, html.text),
      ),
      detail(
        language.pick(
          language,
          swedish: "Postadress",
          english: "Postal address",
        ),
        option.map(settings.postal_address, fn(address) {
          html.span([attribute.class("whitespace-pre-line")], [
            html.text(address),
          ])
        }),
      ),
      detail(
        "Facebook",
        option.map(settings.facebook, account_link(_, "", icon.facebook)),
      ),
      detail(
        "Instagram",
        option.map(settings.instagram, account_link(_, "@", icon.instagram)),
      ),
    ],
  )
}

fn detail(label: String, value: Option(Element(a))) -> Element(a) {
  case value {
    Some(value) ->
      element.fragment([
        html.dt([attribute.class("label-type text-muted")], [html.text(label)]),
        html.dd([], [value]),
      ])
    None -> element.none()
  }
}

fn account_link(
  url: String,
  prefix: String,
  icon: fn(String) -> Element(a),
) -> Element(a) {
  html.a(
    [
      attribute.href(url),
      attribute.class("inline-flex items-center gap-2 text-primary underline"),
    ],
    [icon("size-5"), html.text(account_name(url, prefix))],
  )
}

/// The account name from a profile URL: its last path segment, so
/// `https://www.instagram.com/ubsymfoniker/` with prefix "@" is
/// "@ubsymfoniker". Editors paste these URLs into the CMS, so any URL that
/// doesn't look like a plain profile address (a query string, a file name
/// like `profile.php`, no path) is shown whole rather than guessed at.
///
pub fn account_name(url: String, prefix: String) -> String {
  case uri.parse(url) {
    Ok(uri.Uri(query: None, path:, ..)) ->
      case list.last(uri.path_segments(path)) {
        Ok(name) ->
          case string.contains(name, ".") {
            True -> url
            False -> prefix <> name
          }
        Error(Nil) -> url
      }
    Ok(uri.Uri(query: Some(_), ..)) | Error(Nil) -> url
  }
}

// HOME ------------------------------------------------------------------------

/// What the home page shows after its introduction: the next concert and a
/// few more upcoming ones, up to two clips, the latest news, and what people
/// say about the orchestra.
///
pub fn home_sections(
  site: Site,
  language: Language,
  concerts: List(Concert),
  news: List(NewsItem),
  quotes: List(Quote),
  videos: List(Video),
) -> List(Element(a)) {
  let upcoming = concert.upcoming(concerts, site.today)

  [
    case upcoming {
      [next, ..rest] ->
        home_section([
          section_heading(language.pick(
            language,
            swedish: "Nästa konsert",
            english: "Next concert",
          )),
          concert_view.featured(
            site,
            language,
            next,
            loading: concert_view.Lazy,
          ),
          case list.take(rest, 3) {
            [] -> element.none()
            more -> concert_view.cards(site, language, more, concert_view.H3)
          },
          more_link(
            route.href(site, route.Concerts, language),
            language.pick(
              language,
              swedish: "Alla konserter",
              english: "All concerts",
            ),
          ),
        ])
      [] -> element.none()
    },
    case video.for_home(videos, 2) {
      [] -> element.none()
      clips ->
        home_section([
          section_heading(video_view.title(language)),
          video_view.home(site, language, clips),
          video_view.all_link(site, language),
        ])
    },
    case list.take(news, 3) {
      [] -> element.none()
      latest ->
        home_section([
          section_heading(language.pick(
            language,
            swedish: "Nyheter",
            english: "News",
          )),
          news_view.cards_view(site, language, latest),
          more_link(
            route.href(site, route.News, language),
            language.pick(
              language,
              swedish: "Alla nyheter",
              english: "All news",
            ),
          ),
        ])
    },
    case quote_view.featured_view(site, language, quotes) {
      Error(Nil) -> element.none()
      Ok(featured) ->
        home_section([
          section_heading(quote_view.title(language)),
          featured,
          more_link(
            route.href(site, route.About, language) <> "#sagt-om-oss",
            language.pick(
              language,
              swedish: "Fler röster om orkestern",
              english: "More of what they say",
            ),
          ),
        ])
    },
  ]
}

/// A home page section: its heading, content and link onward, evenly spaced.
///
fn home_section(children: List(Element(a))) -> Element(a) {
  html.section([attribute.class("flex flex-col gap-6")], children)
}

fn section_heading(title: String) -> Element(a) {
  html.h2([attribute.class("text-h2 font-bold")], [html.text(title)])
}

fn more_link(href: String, label: String) -> Element(a) {
  html.p([], [
    html.a([attribute.href(href), attribute.class("text-primary underline")], [
      html.text(label <> " →"),
    ]),
  ])
}
