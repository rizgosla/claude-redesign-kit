---
description: Re-run the verification loop only, without touching direction or plan
argument-hint: [routes], e.g. "/ /about /practice/family-law" (default: all changed routes)
---

Run Phase 3 of the redesign against **$ARGUMENTS** (default: every route touched by the
current diff). Use this after hand-edits, before a commit, or to re-check a single page
without re-running the whole redesign.

Do not change the design direction. Do not regenerate MASTER.md. If you think the
direction is wrong, say so and stop — that's a Phase 1 decision with a human gate on it.

1. `npm run build`. Failing build → fix that first, nothing else.
2. Start the dev server.
3. In parallel: `design-critic`, `a11y-auditor`, `seo-auditor`, `token-auditor`.
4. Print findings grouped by severity across all four, deduplicated — the same missing
   `alt` will surface in three reports; report it once.
5. Ask before fixing. This command reports by default; the user decides what to route
   back to implementers.
