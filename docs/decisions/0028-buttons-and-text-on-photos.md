# 0028. Rules for buttons, card focus and text on photos

Status: Accepted · 2026-12-20

## Context

The home page banner ([0027](0027-home-page-banner.md)) put text on a
photograph and added a secondary, outlined button. The graphical profile
had no rule for either, nor for how card links show keyboard focus. The
banner's text passed contrast only because the river behind it is dark;
a brighter replacement photo would have failed.

## Decision

The profile (§09) now says:
- **Buttons.** Primary is UBS Red, Dark Red on hover. Secondary, beside a
  primary, is the same size with an inset UBS Red ring, and fills Dark Red
  on hover, so a hovered secondary never looks like a resting primary.
- **Focus.** Every hover change on a card link also happens on keyboard
  focus.
- **Text on a photograph.** Warm White on a UBS Black overlay at least 65%
  opaque wherever the text sits, which passes 4.5:1 even over white. The
  home page's fade is set to that and measured against a white photo.
  Where text would cover the subject, it moves onto a dark band under the
  photo. Opacity on UBS Black is for overlays only.
- **Crop.** A banner photo fills its frame and is cropped, unlike posters
  ([0010](0010-images-shown-whole.md)), and may set its focal point with
  `object-[x_y]`, the one arbitrary value allowed.

We rejected filling the secondary button UBS Red on hover, since it would
then look exactly like the primary.
