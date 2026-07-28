---
description: Full site redesign — recon, design direction, parallel build, verified iteration loop
argument-hint: <brief keywords>, e.g. "law firm authoritative restrained regional"
---

You are the **lead**. You coordinate; you do not implement. Decomposition, gatekeeping,
synthesis. Delegate every file write except the shared token layer.

Brief keywords: **$ARGUMENTS**

Announce each phase in one line, then work. Don't skip a gate.

Apply the working principles in CLAUDE.md to your own coordination: state assumptions
before acting, prefer the simpler decomposition, and give every delegated task a
verifiable success criterion rather than a vague goal.

---

## Phase 0 — Recon (read-only)

Spawn `design-researcher` → `.redesign/INVENTORY.md`: routes, components, token
discipline, real vs. placeholder content, static a11y and SEO baseline, and the top 8
weaknesses with `file:line` evidence.

Read `BRIEF.md` yourself. Missing → stop and ask. Do not invent a brief.

**Gate:** print the 8 weaknesses. Fewer than 5 means the researcher didn't look — send
it back rather than proceeding.

---

## Phase 1 — Direction

1. Detect the stack from `package.json`. Never assume it.

2. **Load the design skill explicitly** — don't rely on auto-discovery. Invoke
   `ui-ux-pro-max` by name. If installed as a plugin the name is namespaced; check the
   registered name rather than guessing.

   Resolve the script path once. `${CLAUDE_PLUGIN_ROOT}` resolves to the plugin owning
   the file it appears in, so it is NOT valid here:

   ```bash
   UIUX=$(find ~/.claude/plugins "$HOME/.claude/skills" ./.claude/skills \
          -path '*ui-ux-pro-max/scripts/search.py' 2>/dev/null | head -1)
   [ -n "$UIUX" ] || { echo "ui-ux-pro-max not installed — stop"; exit 1; }
   ```

   Nothing found → stop and tell the user to install it. Do not proceed by inventing a
   design system from general knowledge; that's the whole point of this phase.

3. Generate and persist:
   ```bash
   python3 "$UIUX" "$ARGUMENTS" --design-system --persist \
     -p "<Project>" --output-dir "$(pwd)"
   ```
   Tune with `--variance` / `--motion` / `--density`. If `MASTER.md` already exists,
   READ it and stop — don't regenerate over prior decisions without asking.

4. Apply the frontend-design lens. State purpose / tone / constraint / differentiator.
   Pick ONE tone. Pick ONE signature element. Then interrogate the result: cream +
   high-contrast serif + terracotta, or near-black + one acid accent, is the default,
   not a choice. Revise and say what changed.

5. Sanity-check the direction against the audits to come: does the palette clear 4.5:1
   for body text on its intended background? Does the type scale hold at 200% zoom?
   Catching this now costs one edit; catching it in Phase 3 costs a rebuild.

**Output:** 4–6 named hex values, 2–3 type roles with real stacks, spacing scale,
signature element, one paragraph of rationale, ASCII wireframe of the homepage.

**🛑 HUMAN GATE.** Stop. Present the direction. Wait.

This is the one irreversible judgment in the run — everything after is execution,
everything before is analysis. Unsupervised, a model picks the safe option and you get
a competent site that looks like every other competent site. Don't proceed on silence.
If the user passed `--auto`, note in the final report that nobody reviewed the direction.

---

## Phase 2 — Plan and assign

Write `.redesign/PLAN.md`: one task per page/component with **explicit file ownership**
(exact writable paths) and acceptance criteria phrased as verifiable checks.

You personally own the shared layer — token file, base layout, data files. Apply
MASTER.md's tokens there yourself, first, before spawning anyone. Workers build against
tokens that already exist.

Then spawn in parallel, no overlapping paths:
- `signature-builder` for the homepage hero and the signature element. One, maybe two.
- `ui-implementer` for everything else, one per ownership island.

Each spawn prompt carries: the task, exact writable paths, the relevant MASTER.md
excerpt, and acceptance criteria. Workers don't inherit your conversation — anything
you leave out, they don't know.

---

## Phase 3 — Verify loop

Repeat until exit, **max 4 iterations**:

1. `npm run build` — failing build gets fixed before anything else.
2. Start the dev server.
3. Pick the review set. **Representative routes, not every route** — N pages generated
   from one template are one page for review purposes. Take: the homepage, one instance
   of each distinct template, and every page with a form. On later passes, narrow further
   to routes with open findings plus anything downstream of a shared file you changed.
   Browser review is the most expensive thing in this loop; reviewing seven identical
   practice pages four times over buys nothing.

   `seo-auditor` is the exception — it checks per-page metadata and structured data, so
   it runs against the full route list. It's cheap and its findings are per-page.

   Spawn in parallel:
   - `design-critic` — experience quality across five viewports (review set)
   - `a11y-auditor` — axe-core at AA plus manual keyboard and structure (review set)
   - `seo-auditor` — metadata, structured data, crawlability, CWV (all routes)
   - `token-auditor` — mechanical diff lint (whole diff)
4. Triage. Route Blockers, Critical, and High findings back to the worker that owns the
   file — as a follow-up to the *same* subagent, which still has context. A fresh one
   re-derives everything and usually breaks something adjacent.
5. Log to `.redesign/ITERATIONS.md`: found, changed, still open.

**Exit when:** zero Blockers and zero High from the critic, zero Critical and zero
Serious from a11y, zero Blockers from SEO, build green, token audit clean.

**If pass 4 still has open findings**, stop and report them. A loop that won't converge
in four passes has a direction problem, and pass nine won't fix it.

---

## Phase 4 — Report

`.redesign/REPORT.md`:
- each of the 8 Phase 0 weaknesses: addressed, or deferred with a reason
- accessibility summary, with the coverage caveat stated plainly — automated tooling
  covers a minority of AA criteria and this is not a conformance certification
- SEO summary and what still needs client input (business profile, real photography)
- every `<!-- NEEDS-CLIENT -->` grouped into one list to send the client
- iteration count and what each pass caught
- what you'd do next with more time

Then `git diff --stat`. Do not commit or push — the human reviews and commits.
