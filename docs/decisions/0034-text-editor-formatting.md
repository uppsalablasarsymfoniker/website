# 0034. The text editor offers only what the site styles

Status: Accepted · 2026-12-31

## Context

Sveltia's rich-text editor offers Heading 1, code, block quotes and images in
the text by default. The page title is the only Heading 1 a page should have,
the `prose` style in `src/app.css` has no rule for code, and an image placed
in the text skips the resized copies the build makes for posters and news
pictures. No content uses Heading 1, code or images in the text. Quoting a
review or a judge is common in concert texts, but the site had no style for
quotes, so they showed as plain paragraphs.

## Decision

The editor offers bold, italic, links, headings 2 and 3, lists and quotes,
and no editor components (`field_defaults.richtext` in
`assets/admin/config.yml`). Pictures go in a news item's gallery or a
concert's poster. Allowing everything and styling it later was rejected,
since editors would produce text the site shows badly.

A quote is upright body text with a 4px Warm Brass line on its left and 16px
before the text (graphical profile 1.12, §03). Rejected: italics, which
already mark titles of works and would be a faked slant without an italic
font file; a UBS Red line, since red marks what can be clicked; and a filled
panel, which reads as a card.
