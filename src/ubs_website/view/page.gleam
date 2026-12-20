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
import ubs_website/data/page.{
  type Booking, type Home, type Invitation, type Press,
}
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

/// The home page: the orchestra's name set large, its introduction, and the
/// sections after it. There is no photo, so the type carries the page.
///
pub fn home_view(text: Text, after: List(Element(a))) -> List(Element(a)) {
  [
    html.div(
      [attribute.class("mb-6 h-1 w-12 bg-accent"), attribute.aria_hidden(True)],
      [],
    ),
    html.h1([attribute.class("mb-8 text-h1 font-bold md:text-display")], [
      html.text(text.title),
    ]),
    body(document.prose([], text.body), [], after),
  ]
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

/// The booking section's id, which the home page's booking box links to.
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
/// few more upcoming ones, ways to get involved, a featured video, the latest
/// news, and what people say about the orchestra.
///
pub fn home_sections(
  site: Site,
  language: Language,
  home: Home,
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
          concert_view.featured(site, language, next),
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
    html.section([attribute.class("grid gap-6 md:grid-cols-2")], [
      invitation(route.href(site, route.Join, language), home.join),
      invitation(
        route.href(site, route.Contact, language) <> "#" <> booking_id(language),
        home.booking,
      ),
    ]),
    case video.featured(videos) {
      Error(Nil) -> element.none()
      Ok(featured) ->
        home_section([
          section_heading(video_view.title(language)),
          video_view.featured(site, language, featured),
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
          news_view.items_view(site, language, latest),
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

fn invitation(href: String, invitation: Invitation) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "group flex flex-col gap-2 rounded-lg bg-neutral p-6 text-neutral-content",
      ),
    ],
    [
      html.span(
        [
          attribute.class("font-display text-h3 font-bold"),
        ],
        [html.text(invitation.title)],
      ),
      html.span([attribute.class("text-muted-inverse")], [
        html.text(invitation.text),
      ]),
      html.span(
        [attribute.class("font-semibold text-accent group-hover:underline")],
        [
          html.text(invitation.action <> " "),
          html.span([attribute.aria_hidden(True)], [html.text("→")]),
        ],
      ),
    ],
  )
}
