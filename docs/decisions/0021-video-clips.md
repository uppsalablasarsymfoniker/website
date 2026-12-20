# 0021. Video clips as a collection, played on request

Status: Superseded by [0022](0022-youtube-thumbnails-at-build.md) · 2026-12-20

## Context

The current site lists 19 YouTube recordings, most of them from
competitions that are now news items. An embedded YouTube player loads
scripts from Google on every page view, even from `youtube-nocookie.com`,
and nineteen players on one page are heavy.

## Decision

Each clip is a file in `content/videos/` with its YouTube ID, title,
composer, date, ensemble, an optional news item it belongs to, our own
thumbnail, and whether it is featured. Clips are listed by year on
`/filmklipp/`. Each news item shows its own clips, and the newest featured
clip is shown on the home page. A clip shows only our thumbnail and a play
button. Pressing it swaps in a `youtube-nocookie.com` player, so nothing
is loaded from YouTube until then; without JavaScript the link opens
YouTube. Filmklipp is not in the main menu: the home page and the news
items link to it.

We rejected fetching thumbnails from YouTube at build time, because a
build would then depend on YouTube. An editor uploads a still instead, and
a clip without one shows only the play button. We also rejected embedding
players straight away, for the privacy and weight reasons above.
