# 0029. Editors publish content through pull requests

Status: Superseded by [0030](0030-editors-commit-directly.md) · 2026-12-21

## Context

CMS editors sign in with GitHub and need the Write role, which lets them
change code, workflows and the deploy setup as well as content. GitHub can't
limit Write to some folders on our plan: the push rule that restricts file
paths exists only for private repositories on paid plans, and rules apply to
everyone except those allowed to bypass them. Sveltia can't limit an editor
to some collections either. The Cloudflare API token was a repository
secret, so a workflow pushed to any branch could read it.

## Decision

`main` takes changes only through pull requests, and a code owner must
review any change outside the content. A ruleset on `main` requires a pull
request with no approvals and a code owner's review; repository admins
always bypass it, so maintainers and their agents still push directly.
`.github/CODEOWNERS` owns everything except `content/` and the CMS image
folders, so a pull request that only changes content needs no review.
Sveltia uses the editorial workflow: each entry is saved as a pull request,
and the editor's Publish merges it. The Cloudflare token is a secret of the
`production` environment, which only `main` can deploy to.

Editors keep Write and can still open pull requests that change code, but
those can't reach `main` without a maintainer; publishing takes one more
click than before. Rejected: open authoring (editors work in forks, so every
change waits for a maintainer and they can't upload images), a separate
content repository (real enforcement, but splits the build and the agents'
work across two repositories), and a deploy check that skips non-content
changes (an editor with Write can change the check).
