# 0033. Editors sign in through Sveltia CMS Additions

Status: Accepted · 2026-12-29 · Supersedes [0007](0007-sign-in-with-github.md)

## Context

With "Sign in with GitHub" ([0007](0007-sign-in-with-github.md)), every
editor needs a GitHub account and an invitation to the organisation, which
board members find a hurdle. API keys for Sveltia's AI translation and other
integrations live in each editor's browser, so every editor has to enter
their own, and enter them again after signing out. Nothing stops two editors
from changing the same entry at once.

## Decision

Sign-in goes through Sveltia CMS Additions, a free open-source Worker that
runs in UBS's Cloudflare account (`workers/cms-additions/`) on the Workers
Free plan, with a SQLite Durable Object for its data. Editors get an account
with a username and password, and a role (admin, editor or viewer). Members
of the GitHub organisation can still sign in with GitHub and commit as
themselves. Additions also adds entry locks, comments on entries, and API
keys that an admin enters once for everyone. Others' saves are committed
through the GitHub App Additions creates, in the editor's name.

We give up some simplicity: the service stores accounts, comments and
encrypted keys, which UBS is responsible for, and the admin secret has to be
kept safe in a password manager. Anyone who can sign in can read the shared
keys, so they should have spending limits. The free plan's daily limits are
far above what a handful of editors use; reaching one stops sign-in until
midnight UTC, and is never billed.

We rejected staying with `sveltia-cms-auth`, because it can't give editors
without GitHub accounts access or share keys, and personal access tokens,
which are worse for editors than either.
