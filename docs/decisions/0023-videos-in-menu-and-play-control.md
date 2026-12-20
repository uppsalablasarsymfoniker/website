# 0023. Filmklipp in the main menu, and the play control's look

Status: Accepted · 2026-12-20 · Supersedes [0022](0022-youtube-thumbnails-at-build.md)

## Context

Under 0021 and 0022, Filmklipp was left out of the main menu and reached
only from the home page and the news items. The clips' play control also
used things the graphical profile didn't cover: a circle, a shadow, a
control on top of a photo, and a thumbnail cropped to fill its frame.

## Decision

Everything in 0022 stands except the menu: Filmklipp is in the main menu,
after Tävlingar.

The profile (§05, §09) now covers the play control:
- A UBS Red disc, 56px, with a white 24px play icon, turning Dark Red on
  hover and on keyboard focus.
- `rounded-full` is allowed for circular elements only.
- `shadow-md` lifts the disc off the photo, and is the only shadow on the
  site.
- The icon must clear 3:1 against its disc; the disc against the photo
  isn't rated.
- Thumbnails are 16:9 stills that fill their frame. They aren't posters,
  so [0010](0010-images-shown-whole.md)'s images shown whole doesn't apply
  to them.

White on Dark Red, which the buttons' hover state already uses, joins the
profile's pairings. We rejected a white or outlined control: it disappears
on bright stage photos, and red keeps the brand on every card.
