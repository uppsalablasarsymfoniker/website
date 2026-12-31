# 0034. The text editor offers only what the site styles

Status: Accepted · 2026-12-31

## Context

Sveltia's rich-text editor offers Heading 1, code, block quotes and images in
the text by default. The page title is the only Heading 1 a page should have,
the `prose` style in `src/app.css` has no rule for code or quotes, and an
image placed in the text skips the resized copies the build makes for
posters and news pictures. No content uses Heading 1, code or images in the
text; two old concerts use a block quote, which shows as a plain paragraph.

## Decision

The editor offers bold, italic, links, headings 2 and 3, and lists, and no
editor components (`field_defaults.richtext` in `assets/admin/config.yml`).
Pictures go in a news item's gallery or a concert's poster. A button comes
back once the site styles what it makes: quotes need a block-quote style in
the graphical profile first. Allowing everything and styling it later was
rejected, since editors would produce text the site shows badly.
