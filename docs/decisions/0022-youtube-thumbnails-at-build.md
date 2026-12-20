# 0022. Clip thumbnails downloaded from YouTube by the build

Status: Superseded by [0023](0023-videos-in-menu-and-play-control.md) · 2026-12-20

## Context

Under 0021 every clip needed a still uploaded by an editor, and most of
those stills were copies of YouTube's own thumbnail. Letting the YouTube
player draw the thumbnail would load YouTube's scripts on every visit.
Linking the thumbnail from YouTube would send every visitor's address to
Google just for viewing a page.

## Decision

The rest of 0021 stands: clips are a collection, listed on `/filmklipp/`,
on their news items and on the home page, and a `youtube-nocookie.com`
player loads only when someone presses play.

What changes is the thumbnail. The build downloads YouTube's largest
thumbnail for each clip, crops it to 16:9, and publishes it with its
smaller copies, so visitors still never contact YouTube before pressing
play. Each thumbnail is fetched once and kept in the image cache, which CI
keeps between runs. A failed download doesn't fail the build: that clip
shows its play button without a picture until a later build gets the
thumbnail. An editor uploads a still only when YouTube's thumbnail is a
title card or otherwise unsuitable, and that still replaces it.

We accept that a build without a cached thumbnail depends on YouTube being
reachable, in return for editors only pasting the address.
