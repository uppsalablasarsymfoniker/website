//// The site's card: a white panel with a hairline border and rounded
//// corners, an optional picture across its top, and its text below
//// (decision 0031). Concerts, news items, clips, musicians and competition
//// results all use it, so a list of anything looks the same.

// IMPORTS ---------------------------------------------------------------------

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import ubs_website/route
import ubs_website/site.{type Site}

// TYPES -----------------------------------------------------------------------

/// What fills the top of a card, edge to edge. The card's rounded corners
/// clip it, so it needs no rounding of its own.
///
pub type Media(a) {
  /// A picture or a player, at the shape it sets itself.
  Media(Element(a))
  /// The red UBS mark on Surface in a 16:9 frame, for an item without a
  /// picture, so its text lines up with the cards beside it.
  BrandTile
  /// Text only.
  NoMedia
}

/// The level of a card's title: one below the heading the cards sit under.
///
pub type Heading {
  H2
  H3
  H4
}

/// How a card responds to the pointer.
///
pub type Click {
  /// The title's link (`title_link`) covers the whole card, and the card's
  /// border and title turn UBS Red on hover and keyboard focus. Such a card
  /// must hold no other link or button: the title's link lies over them.
  WholeCard
  /// The card is not a link itself and holds its own controls, such as a
  /// clip's play button.
  OwnControls
}

// VIEW ------------------------------------------------------------------------

pub fn view(
  site: Site,
  media media: Media(a),
  click click: Click,
  body body: List(Element(a)),
) -> Element(a) {
  let interaction = case click {
    WholeCard ->
      " group/card hover:border-primary has-focus-visible:border-primary"
    OwnControls -> ""
  }

  html.article(
    [
      attribute.class(
        "relative flex h-full flex-col overflow-hidden rounded-lg border border-base-300 bg-card"
        <> interaction,
      ),
    ],
    [
      case media {
        Media(element) -> element
        BrandTile -> brand_tile(site)
        NoMedia -> element.none()
      },
      html.div([attribute.class("flex flex-1 flex-col gap-2 p-4")], body),
    ],
  )
}

/// The link in a `WholeCard` card's title. It stretches over the whole card,
/// so the card is one tap target while a screen reader hears only the title.
///
pub fn title_link(href: String, content: List(Element(a))) -> Element(a) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        "after:absolute after:inset-0 group-hover/card:text-primary focus-visible:text-primary",
      ),
    ],
    content,
  )
}

/// A card's title at `heading`'s level.
///
pub fn title(
  heading: Heading,
  attributes: List(Attribute(a)),
  content: List(Element(a)),
) -> Element(a) {
  let element = case heading {
    H2 -> html.h2
    H3 -> html.h3
    H4 -> html.h4
  }
  element([attribute.class("text-h3 font-bold"), ..attributes], content)
}

fn brand_tile(site: Site) -> Element(a) {
  html.div(
    [
      attribute.class(
        "flex aspect-video w-full items-center justify-center bg-base-200",
      ),
    ],
    [
      html.img([
        attribute.src(route.asset(site, "/images/ubs-marke-rod.svg")),
        attribute.alt(""),
        attribute.width(94),
        attribute.height(66),
        attribute.class("h-16 w-auto"),
      ]),
    ],
  )
}
