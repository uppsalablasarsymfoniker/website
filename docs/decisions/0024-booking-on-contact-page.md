# 0024. Booking as a section of the contact page

Status: Accepted · 2026-12-20

## Context

Once Filmklipp joined the main menu ([0023](0023-videos-in-menu-and-play-control.md)),
the eight Swedish items no longer fitted beside the logo on desktop. The
header shrank the logo from 72px to about 54px high.

## Decision

Booking the orchestra is a kind of contact. The booking text becomes a
section (`#boka-oss`, `#book-us`) on the contact page, with its own email
button. The home page's booking box links to that section. Nothing else linked
the booking page yet, so its old address is not redirected. The menu has
seven items: Konserter, Nyheter, Tävlingar, Filmklipp, Om oss, Bli medlem,
Kontakt.

We rejected folding Tävlingar into Nyheter, because the competition
results are one of the orchestra's strongest calling cards. We rejected a
combined "Engagera dig" page for joining and booking, because the two
audiences have little in common. We rejected putting the menu on its own
row, or shrinking the logo, to keep the header as the profile describes
it.
