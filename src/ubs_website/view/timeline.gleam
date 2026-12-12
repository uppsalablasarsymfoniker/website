//// A vertical timeline: a label column, a line with a marker per item, and
//// the item's content. Modelled on DaisyUI's `timeline-vertical
//// timeline-compact`, built with the site's own tokens (the site doesn't use
//// DaisyUI, decision 0005).

// IMPORTS ---------------------------------------------------------------------

import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

// TYPES -----------------------------------------------------------------------

pub type Item(a) {
  Item(
    /// Shown beside the marker, such as a year. Visual only: the content
    /// must say the same thing for screen readers, for example in a date.
    label: Option(String),
    marker: Marker(a),
    content: List(Element(a)),
  )
}

/// The dot on the line. Its colour is never the only signal: the item's
/// content says what it marks.
///
pub type Marker(a) {
  /// UBS Red with an icon, for the items that stand out most.
  Highlight(icon: Element(a))
  /// Brass with an icon.
  Accent(icon: Element(a))
  /// A small hollow dot.
  Plain
}

// VIEW ------------------------------------------------------------------------

/// The line runs from the first marker to the last, so it neither starts
/// above the first item nor trails below the last one.
///
pub fn view(items: List(Item(a))) -> Element(a) {
  let count = list.length(items)
  html.ol(
    [attribute.class("max-w-(--container-prose)")],
    list.index_map(items, fn(item, index) {
      item_view(item, first: index == 0, last: index == count - 1)
    }),
  )
}

fn item_view(item: Item(a), first first: Bool, last last: Bool) -> Element(a) {
  html.li([attribute.class("flex gap-3 md:gap-4")], [
    html.div(
      [
        attribute.class(
          "flex h-10 w-12 shrink-0 items-center justify-end font-body text-body font-bold md:w-20 md:font-display md:text-h3",
        ),
        attribute.attribute("aria-hidden", "true"),
      ],
      case item.label {
        Some(label) -> [html.text(label)]
        None -> []
      },
    ),
    html.div([attribute.class("flex w-8 shrink-0 flex-col items-center")], [
      segment("h-1", hidden: first),
      marker(item.marker),
      segment("flex-1", hidden: last),
    ]),
    html.div(
      [attribute.class("flex min-w-0 flex-1 flex-col gap-1 pt-1 pb-10")],
      item.content,
    ),
  ])
}

fn segment(size: String, hidden hidden: Bool) -> Element(a) {
  let colour = case hidden {
    True -> "bg-transparent"
    False -> "bg-base-300"
  }
  html.span(
    [
      attribute.class("w-0.5 " <> size <> " " <> colour),
      attribute.attribute("aria-hidden", "true"),
    ],
    [],
  )
}

fn marker(marker: Marker(a)) -> Element(a) {
  let circle = "flex size-8 shrink-0 items-center justify-center rounded-full "
  case marker {
    Highlight(icon:) ->
      html.span([attribute.class(circle <> "bg-primary text-primary-content")], [
        icon,
      ])
    Accent(icon:) ->
      html.span([attribute.class(circle <> "bg-accent text-accent-content")], [
        icon,
      ])
    Plain ->
      html.span([attribute.class(circle)], [
        html.span(
          [
            attribute.class(
              "size-3 rounded-full border-2 border-muted bg-base-100",
            ),
          ],
          [],
        ),
      ])
  }
}
