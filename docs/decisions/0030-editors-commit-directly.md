# 0030. Editors commit content directly to main

Status: Accepted · 2026-12-21 · Supersedes [0029](0029-editors-publish-through-pull-requests.md)

## Context

[0029](0029-editors-publish-through-pull-requests.md) sent editors' changes
through pull requests, enforced by a ruleset on `main`. Sveltia's editorial
workflow doesn't cover everything an editor does: moving and renaming files
and folders in the Asset Library, bulk edits and reordering still commit
straight to the branch, and the ruleset made them fail. Sveltia has no
option to turn off only those actions.

## Decision

Editors keep the Write role and Sveltia commits straight to `main`, as
before: no ruleset on `main`, no `CODEOWNERS`, no editorial workflow. We
accept that an editor can change code as well as content; the git history
shows who changed what, and a change can be reverted. The `production`
environment stays limited to `main`.

Rejected: keeping the pull requests (editors lose actions they need) and a
separate content repository that editors alone can write to (real
enforcement, but it splits the build and the agents' work across two
repositories for a risk we accept).
