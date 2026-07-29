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

## Phase −1 — Preflight (30 seconds, before anything else)

Run this first. Every failure here invalidates work you would otherwise pay for.

```bash
node --version; npm --version            # toolchain
python3 --version || py --version        # ui-ux-pro-max needs it
ls node_modules >/dev/null 2>&1 || npm install
echo "${CLAUDE_CODE_SUBAGENT_MODEL:-unset}"   # MUST print: unset
find ~/.claude/plugins "$HOME/.claude/skills" ./.claude/skills \
     -path '*ui-ux-pro-max/scripts/search.py' 2>/dev/null | head -1
npm run build                            # baseline: is it green BEFORE you touch it?
```

**Stop and ask if any of these fail.** Without Node the entire Phase 3 verify loop
cannot run, and "I wrote the code" is explicitly not this workflow's definition of
done. Discovering this at the Phase 1 gate — after recon has already spent an agent —
is a near-miss for a whole run that produces unverifiable output.

If `CLAUDE_CODE_SUBAGENT_MODEL` is set, every agent runs on that one model regardless
of its frontmatter and nothing warns you. You will see the cost, not the cause.

**Record the PATH prefix once.** If a tool was installed after this session started,
subagents inherit the stale environment and will report it missing. Put the exact
prefix in `.redesign/PLAN.md` and paste it into every worker prompt, e.g.
`$env:Path = "C:\Program Files\nodejs;" + $env:Path`. Restarting the session once is
cleaner than repeating the workaround eight times — prefer it if the user is willing.

---

## Phase 0 — Recon (read-only)

Spawn `design-researcher` → `.redesign/INVENTORY.md`: routes, components, token
discipline, real vs. placeholder content, static a11y and SEO baseline, and the top 8
weaknesses with `file:line` evidence.

Read `BRIEF.md` yourself. Missing → stop and ask. Do not invent a brief.

**Check which fields are unanswered, and say so before Phase 1 — not after.** Five
fields determine whether the output is specific or generic:

| Field | Without it |
|---|---|
| Tone (exactly one) | you pick it, at the irreversible gate, on the user's behalf |
| The visitor and their emotional state | copy defaults to describing the business, not helping the reader |
| The single action the site exists to produce | no way to rank anything on the page |
| Positioning vs. the nearest competitors | you produce a competent site that looks like every other competent site |
| What the site must NOT feel like | the strongest steer available, and the cheapest to give |

If any are `NEEDS-CLIENT`, **tell the user at the Phase 0 gate** that you will
otherwise assume defaults at the one irreversible decision, and offer them the chance
to fill those five in first. Thirty minutes on the brief beats any amount of workflow
tuning downstream — the template says so itself, and it is right.

Proceed on their answer. If they decline, state each assumption explicitly at the
Phase 1 gate so it is reviewable rather than buried.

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

3. **Query the database by domain first — then generate.** `--design-system` on a
   vague keyword string routinely mis-resolves the product type and buries the right
   answer. One run asking for a *law firm* got green-on-dark SaaS with an "Enterprise
   Gateway / Contact Sales" pattern, its own note reading "Code green + difficulty
   amber on dark." Querying `--domain product` directly returned the actual **Legal
   Services** row: "Trust & Authority + Minimal, Navy + Gold + White." The database
   had it the whole time.

   ```bash
   python3 "$UIUX" "<domain> <product noun>" --domain product -n 4 --full
   python3 "$UIUX" "<domain> mood words"     --domain typography -n 6 --full
   python3 "$UIUX" "<domain> mood words"     --domain color -n 6 --full
   ```

   Read the row whose **Product Type** actually matches. If the color domain returns
   nothing for your sector, say so — that is a real finding that justifies keeping or
   adapting an existing palette rather than importing a wrong-domain one.

   Then generate and persist, and treat the output as a draft to interrogate:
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

   **The database outranks your taste.** You may depart from the domain row it returns,
   but only with a reason tied to `BRIEF.md` — not to your own sense of what is
   overused. "Navy and gold is the predictable law-firm choice" is a taste claim; "the
   brief says approachable-not-corporate and names the marble-lobby look as the thing
   to avoid" is a brief claim. **Only the second justifies overriding the data.**

   A run that ignored this replaced a coherent navy/brass identity on the strength of
   "it's the default" plus a contrast failure that could have been fixed by darkening
   one token. The result was worse than what it replaced, and the human could not tell
   until the whole run was finished. If your argument for a change is analytical rather
   than visual, that is a signal you are about to do this.

   **Never redesign an existing coherent identity as a side effect of fixing a defect.**
   Separate the two and price them separately for the human:
   - *defect fixes* — contrast failures, fabricated content, missing metadata: do these
     regardless, they are not aesthetic questions
   - *identity change* — palette, typeface, layout system: a distinct proposal the
     human accepts or declines on its own merits

   Present them as separate decisions. Bundling them means a human who wants the fixes
   is forced to accept the restyle.

   **You cannot judge a palette from hex codes, and neither can the user.** A table of
   contrast ratios looks like analysis but offers no comparison — ten rows of numbers
   read as choices when they are actually one option. If you are proposing an identity
   change, render something: two or three palettes applied to the same real page,
   side by side. Ratios go in the appendix, not in place of the thing itself.

5. **Validate every token against the smallest text it will realistically carry — not
   its nominal role.** Write the ratios down; do not eyeball them.

   ```python
   def lin(c):
       c = c/255
       return c/12.92 if c <= 0.03928 else ((c+0.055)/1.055)**2.4
   def L(h):
       h = h.lstrip('#'); r,g,b = (int(h[i:i+2],16) for i in (0,2,4))
       return 0.2126*lin(r)+0.7152*lin(g)+0.0722*lin(b)
   def ratio(a,b):
       la,lb = L(a),L(b); hi,lo = max(la,lb),min(la,lb)
       return (hi+0.05)/(lo+0.05)
   ```

   An accent specced "on dark, large text only" at 4.15:1 **will** end up on a 12px
   eyebrow, because the signature element is an eyebrow. In one run two workers hit
   that independently and solved it two different ways before the lead fixed the token.
   For every accent, ask: what is the smallest text that will wear this? If the answer
   is 12px, it needs 4.5:1 — so **lighten the token now** rather than shipping a
   size restriction every worker must remember.

   A palette where every pairing clears the body floor has one fewer rule than a
   palette with an exception, and rules with exceptions get broken by parallel workers.

   Also check: does the type scale hold at 200% zoom? Any token whose *name* collides
   with a framework scale (see the Tailwind traps in Phase 2)?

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

### The token layer must be COMPLETE, not just started

**If a worker can reach for a value, a token must already exist for it.** Before
freezing, grep the *old* stylesheet for every **category** of hardcoded value — not
just the ones you thought of — and make sure each has a token:

```bash
grep -oE '#[0-9a-fA-F]{3,8}' src/**/*.css | sort -u        # colour
grep -oE '[0-9]+px' src/**/*.{css,astro} | sort -u | head  # spacing, type, radii
grep -oE 'max-w-\[[^]]+\]|w-\[[^]]+\]' -r src              # LAYOUT — the one always missed
```

Colour, type and spacing get remembered. **Container width does not.** In one run
three workers independently hardcoded `max-w-[1180px]` because no layout token
existed — 12 defects and an entire extra fix round, all avoidable by adding one token
up front.

### Verify tokens COMPILE to what you intended

Build, then read the **compiled CSS**. A token that silently resolves wrong is paid
for by every worker and every auditor downstream.

```bash
npm run build
grep -ohE '\.(max-w|text|p|gap)-[a-z0-9-]+\{[^}]*\}' dist/**/*.css | sort -u | head -40
```

Two real Tailwind v4 traps found this way, both after workers had already built against them:

- **Namespace shadowing.** `--spacing-3xl: 96px` makes `max-w-3xl` compile to
  `max-width: 96px`, because `max-w-<name>` resolves against *spacing* first. It
  collapsed a legal disclaimer to one word per line. Adding `--container-3xl` does
  **not** win it back. If your spacing tokens use `sm/md/lg/xl/2xl/3xl` names, those
  `max-w-*` utilities are booby-trapped — document it or rename.
- **Built-ins that ignore your theme.** `max-w-prose` is hardcoded to 65ch and does
  not read `--container-prose`. The token is accepted and silently ignored.

### Check the base layer for unlayered CSS

Any bare element rule (`a { … }`, `button { … }`) **outside `@layer base`** beats
every framework utility regardless of specificity. In one run an inherited
`a { color: inherit }` killed every `text-*` utility on every anchor sitewide, and the
homepage's primary CTA rendered ink-on-ink at **1.00:1** — an invisible conversion
button that only a browser-based critic caught, three expensive agents later.

If the old stylesheet contains a workaround class whose comment explains it exists to
"force" a colour over a utility, that comment is evidence of this bug. Fix the cause;
don't inherit the workaround.

Then spawn in parallel, no overlapping paths:
- `signature-builder` for the homepage hero and the signature element. One, maybe two.
- `ui-implementer` for everything else, one per ownership island.

Each spawn prompt carries: the task, exact writable paths, a *pointer* to MASTER.md
(not a long pasted excerpt — they read it from disk), and acceptance criteria. Workers
don't inherit your conversation — anything you leave out, they don't know.

**Require a demo block from every worker.** Add this to each spawn prompt verbatim:

> End your report with a `## DEMO` section, written for a non-technical reader:
> - **Routes to look at** — exact URLs on the dev server, in the order they should be
>   viewed, and what to notice on each.
> - **Before → after** in one line per significant change. Plain language, no file
>   paths, no class names.
> - **Decisions I made that you might not want** — anything where you chose between
>   defensible options, phrased as a question the human can answer yes/no to.
> - **What I could not do and why** — blocked, missing content, or out of scope.

---

## 🛑 Phase 2.5 — BUILD REVIEW GATE (human)

Workers have built. Do **not** enter the verify loop before the human has seen it.
Auditors are expensive; discovering at Phase 3 that the human dislikes a layout means
you paid to audit something that's about to be rewritten.

1. `npm run build`, then start the dev server and leave it running.
2. Collect every worker's `## DEMO` block and **synthesize one walkthrough** — do not
   paste four reports at the user. Organize by *what they'll see*, not by which agent
   made it:
   - a numbered click-through: "open `/`, then `/about/`, then `/contact/` and submit
     the empty form"
   - before → after, grouped by page
   - screenshots if you can produce them cheaply; otherwise the URL is the demo
3. Surface **every** decision workers flagged, plus every deviation from MASTER.md
   they reported, as a short numbered list the human can answer in one message.
4. Ask directly: *what looks wrong, what's missing, what should change before I spend
   the audit budget?*

Wait for the answer. Route the feedback to the owning worker as **one** consolidated
follow-up each, then re-present if the changes were substantial.

This gate is cheap and catches the expensive class of mistake: work that is
technically correct and not what the person wanted.

---

## Phase 3 — Verify loop

Repeat until exit, **max 4 iterations**:

1. `npm run build` — failing build gets fixed before anything else.

2. **Run the mechanical gate yourself, in the shell, before spawning any agent.**
   This is grep. It costs nothing, it takes a second, and every defect it catches is
   one that three expensive browser agents would otherwise each rediscover and report
   independently.

   ```bash
   grep -rnE '#[0-9a-fA-F]{3,8}' src/components src/pages src/layouts   # raw hex
   grep -rnE 'max-w-\[|w-\[|h-\[[0-9]' src/components src/pages         # arbitrary values
   grep -rniE 'OLD_TOKEN_NAMES_HERE' src --include=*.astro              # dead tokens
   grep -rn 'NEEDS-CLIENT' src                                          # marker inventory
   ```

   **Spacing check — run this EVERY pass.** Spacing is the thing that degrades
   silently: every individual value looks defensible and only the *relationships* are
   wrong, so it never trips a token audit and a critic reports it as "Medium" and moves
   on. Check the relationships mechanically:

   ```bash
   # 1. One container width, used everywhere. More than one distinct value = a defect.
   grep -rhoE 'max-w-[a-z0-9-]+|max-w-\[[^]]+\]' src/components src/pages | sort | uniq -c | sort -rn

   # 2. Section rhythm: vertical padding should come from a small set, not be improvised.
   grep -rhoE '\bp[ytb]?-[a-z0-9]+' src/components src/pages | sort | uniq -c | sort -rn | head -20

   # 3. Gaps likewise.
   grep -rhoE '\bgap-[a-z0-9]+' src/components src/pages | sort | uniq -c | sort -rn
   ```

   A long tail of one-off values is the signal. If `max-w-*` shows more than one
   container value, page content and the footer will visibly misalign — in one run the
   footer sat 14px wider on each side than the content above it at every viewport
   ≥1180, because three workers each picked their own width.

   Then confirm it in the **rendered** output, which is where relationships actually
   live — measure the left edge of the main content container on three different pages
   and assert they are identical. Equal numbers in the source can still render
   differently.

   Fix everything it finds **first**. In one run four auditors were spawned against
   code still carrying 12 `max-w-[1180px]` instances and a broken anchor rule; the
   Haiku token-auditor found them by grep while three browser agents spent far more
   reporting the same thing.

   Better still: give workers this exact grep as a **pre-report check** in their spawn
   prompt, so defects never reach an auditor at all. Reserve agents for judgment —
   design critique, a11y semantics, SEO strategy — and script everything with a
   deterministic answer.

3. Start the dev server. **Record its PID and kill it when the pass ends** —
   auditors that start their own servers rarely stop them, and stopping an agent does
   not reap its children. Sweep at the end of Phase 3:
   ```bash
   # any stray dev servers still holding the port?
   ```

4. Pick the review set. **Representative routes, not every route** — N pages generated
   from one template are one page for review purposes. Take: the homepage, one instance
   of each distinct template, and every page with a form. On later passes, narrow further
   to routes with open findings plus anything downstream of a shared file you changed.
   Browser review is the most expensive thing in this loop; reviewing seven identical
   practice pages four times over buys nothing.

   `seo-auditor` is the exception — it checks per-page metadata and structured data, so
   it runs against the full route list. It's cheap and its findings are per-page.

   Spawn in parallel, **only after step 2's grep gate is clean**:
   - `design-critic` — experience quality across five viewports (review set)
   - `seo-auditor` — metadata, structured data, crawlability, CWV (all routes)
   - `token-auditor` — mechanical diff lint (whole diff) — **skip it entirely if you
     ran the greps yourself and the diff is small.** It is a linter; you are holding
     a shell.

   **`a11y-auditor` is NOT part of this loop.** Accessibility matters, but it is built
   in by the workers, not audited into existence — every builder prompt already carries
   the three failure classes (contrast, accessible names, keyboard). Run the auditor
   **once, near the end**, as a fast spot check on those three. Running a deep a11y
   audit every pass re-checks work that hasn't changed and is where this kit has
   historically burned the most for the least.

   `design-critic` is the most expensive agent in the kit — it drives a browser and
   returns screenshots, so image tokens, not just text. Consider skipping it on pass 1,
   whose findings are dominated by mechanical defects, and spending it on a near-final
   build where its judgment earns the cost.

   `design-critic` is the most expensive agent in the kit — it drives a browser and
   returns screenshots, so image tokens, not just text. Consider skipping it on pass 1,
   whose findings are dominated by mechanical defects, and spending it on a near-final
   build where its judgment earns the cost.

5. Triage. Route Blockers, Critical, and High findings back to the worker that owns the
   file — as a follow-up to the *same* subagent, which still has context. A fresh one
   re-derives everything and usually breaks something adjacent.

   **Batch every finding for a worker into ONE follow-up.** Each resume re-derives repo
   context and is paid for again. A worker resumed more than twice means the triage was
   split when it should have been consolidated. Wait for all auditors, then dispatch
   one consolidated list per owner.

6. Log to `.redesign/ITERATIONS.md`: found, changed, still open.

### Agent lifecycle rules

- **Never respawn an auditor that has not returned.** Either wait, or stop it
  explicitly — never both. A slow agent is not a dead agent. One run spawned a
  duplicate a11y auditor on the assumption the first had hung; the first returned a
  complete report having re-verified against final state, and the duplicate was about
  to reinstall a browser driver when it was killed. That is a large bill for nothing.
- **Trust the disk, not the notification.** A "failed / terminated early" status does
  **not** mean no work landed. In one run a worker reported failure while its file sat
  complete and correct on disk; another reported failure and then completed on retry.
  Always `git status` and read the file before redoing anything — including after your
  own subagents report.
- **Stagger a wide fan-out.** Four workers at ~100–135k tokens each, running at once,
  can exhaust a spend limit and kill agents mid-task. Two at a time is safer.
- **Reference the spec, don't paste it.** Workers read `MASTER.md` from disk anyway;
  duplicating long excerpts into every prompt is paid per agent. Keep the *task*,
  *exact writable paths*, and *acceptance criteria* inline — point to the file for
  everything else.

**Exit when:** zero Blockers and zero High from the critic, zero Blockers from SEO,
build green, token audit clean.

**Then, once, before Phase 4:** run `a11y-auditor` as a final spot check on contrast,
accessible names, and keyboard. Fix Critical and Serious findings; route them to the
owning worker as one consolidated follow-up. Everything else goes in the report as a
known gap.

**If pass 4 still has open findings**, stop and report them. A loop that won't converge
in four passes has a direction problem, and pass nine won't fix it.

---

## 🛑 Phase 3.5 — FINAL WALKTHROUGH GATE (human)

Before writing the report, present the finished site the same way you presented the
build — a numbered click-through on the running dev server, page by page, in the order
a real visitor would meet them.

Include:
- **What changed since the Phase 2.5 gate**, so the human can see their feedback landed
- **Every judgment call you made during triage** — anything you cut, overruled an
  auditor on, or decided yourself. State it plainly and invite reversal.
- **The `NEEDS-CLIENT` list**, since that's the human's homework
- **Anything you'd flag as still weak**, honestly. A gate where you claim everything is
  fine is a gate that buys nothing.

Ask whether to proceed to the report, revise, or run another pass. Wait.

**Do not skip a human gate because the work looks good to you.** There are three:
Phase 1 (direction), Phase 2.5 (build), Phase 3.5 (final). The first is irreversible,
and the other two are where taste enters — the parts a model reliably gets locally
right and globally wrong.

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
