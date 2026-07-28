# claude-redesign-kit

A portable Claude Code setup for redesigning an existing site: one command, a phased
loop, a tiered set of workers under a single lead, and a verify loop that runs against
a real browser until visual quality, WCAG 2.1 AA, and technical SEO all come back clean.

Drop it into any repo. It carries no project-specific knowledge — that lives in
`BRIEF.md` and the Project block of `CLAUDE.md`.

## Quick start

```bash
git clone https://github.com/rizgosla/claude-redesign-kit ~/tools/claude-redesign-kit
cd /path/to/target-repo
~/tools/claude-redesign-kit/install.sh

# fill in BRIEF.md and the Project block in CLAUDE.md
./set-profile.sh balanced
echo "${CLAUDE_CODE_SUBAGENT_MODEL:-unset}"   # must print: unset

claude --model opus           # fable only in the 'max' profile
```
```
/redesign law firm authoritative restrained regional not-corporate-generic
```

Later, to re-check without redoing the redesign:
```
/redesign-verify /about /practice/family-law
```

## What runs, and on what

The lead is set at launch; workers come from `set-profile.sh`. The principle is a
gradient — the lead is the most capable model you'll run, workers are the cheapest that
do their job, and the thing to avoid is lead and workers being the same model.

| Agent | balanced | Role |
|---|---|---|
| *lead* | opus | Decompose, gate the direction, synthesize |
| `design-researcher` | sonnet | Read-only recon → `INVENTORY.md` |
| `signature-builder` | opus | Hero and signature element |
| `ui-implementer` | sonnet | Everything else, in parallel |
| `design-critic` | opus | Browser review across five viewports |
| `a11y-auditor` | sonnet | axe-core at AA + manual keyboard/structure |
| `seo-auditor` | sonnet | Metadata, structured data, crawlability, CWV |
| `token-auditor` | haiku | Mechanical diff lint |

**The lead is Opus by default; Fable is opt-in via the `max` profile.** Downgrading
the lead saves very little — it's a handful of turns per run. The real cost centre is
`design-critic`, which drives a browser and returns screenshots on every reviewed route
every pass, so the loop reviews *representative* routes rather than all of them. See
`docs/MODEL-ALLOCATION.md` for the profiles, the cost breakdown, and the one environment
variable that silently overrides every model choice here.

## Accessibility and SEO

Both are enforced in two places: as floors in `CLAUDE.md` that every builder works
against, and as dedicated auditors that gate the loop. Building them in is much cheaper
than retrofitting — a contrast failure caught in Phase 1 is one token edit; caught after
the build it's a rebuild.

`a11y-auditor` runs axe-core at WCAG 2.1 AA and then does the manual passes tooling
can't: keyboard traversal, focus order, heading structure, accessible names, form error
association, measured contrast, 200% zoom and 320px reflow.

**On claiming compliance:** the agent is instructed never to report that a site "is ADA
compliant." Automated tooling catches roughly a third of WCAG criteria, so a clean axe
run is evidence, not a conformance certification. Overstating it in a report a client
forwards is its own exposure — and neither the tool nor the developer is offering a
legal conclusion. If a client needs an actual conformance claim, that's a specialist
audit and a VPAT, not a subagent.

`seo-auditor` covers crawlability, per-page metadata, heading semantics, JSON-LD
structured data validity, local signals (NAP consistency, `PostalAddress`, service
area), and Core Web Vitals signals like the LCP element and CLS-causing images.

## How the upstream skills get used

Three mechanisms, descending reliability:

1. **Auto-discovery** — Claude matches a skill's description to the task. Convenient,
   but a per-turn judgment call. Never assume it fired.
2. **`skills:` frontmatter** — the strong lever. `signature-builder` and
   `ui-implementer` preload `ui-ux-pro-max` (and `ui-styling` for the former), which
   injects the *full* skill text at startup. Subagents don't inherit your conversation,
   so a worker that doesn't preload has no idea the design database exists.
3. **Direct `search.py` execution** — Phase 1, which produces `MASTER.md`.

⚠️ Don't write `${CLAUDE_PLUGIN_ROOT}/...search.py` in this repo. That variable resolves
to the plugin owning the file it appears in — correct inside upstream's SKILL.md, wrong
inside yours. `redesign.md` resolves the path with `find` and hard-stops if it's
missing, because the silent failure is worse than the loud one: without the stop, Claude
invents a design system from general knowledge and the run looks completely normal.

## Relationship to ui-ux-pro-max-skill

A **consumer**, not a fork. It pins upstream at a tag and calls its script; it doesn't
vendor 7 MB of design databases or track their release cadence. One file
(`design-critic.md`) is adapted from theirs under MIT — see `NOTICE.md`.

Fork upstream only when you want to change *their* thing, e.g. contributing an
Astro-specific stack file. That's a PR, and a separate repo from this one.

Full setup — pinning, attribution, path resolution — in `docs/REFERENCING-UPSTREAM.md`.

## Files

```
.claude-plugin/
  plugin.json                Plugin manifest
  marketplace.json           Catalogs this kit + pinned upstream skill
agents/                      The seven workers (plugin root — required location)
commands/
  redesign.md                The phase machine — this is the "one prompt"
  redesign-verify.md         Re-run the verify loop only
.mcp.json                    Playwright, shipped with the plugin
CLAUDE.md                    Copy into the target repo. Working principles + rules.
BRIEF.template.md            Copy in as BRIEF.md. Fill before running.
settings.json.template       Optional project settings (concurrency, permissions)
setup.ps1 / set-profile.ps1  Windows
set-profile.sh               macOS / Linux
docs/                        MODEL-ALLOCATION.md, REFERENCING-UPSTREAM.md
examples/kagasoff.md         A worked example on a real repo
```

Directory layout is not a preference: `agents/`, `commands/`, and `.mcp.json` must sit
at the plugin root. Nested under `.claude/`, the marketplace installs the plugin and
discovers nothing. `CLAUDE.md` at a plugin root is not loaded as project context
either, which is why `setup.ps1` copies it into the target repo instead.

## What it writes into the target repo

```
.redesign/
  INVENTORY.md     current-state audit + ranked weaknesses
  PLAN.md          tasks, file ownership, acceptance criteria
  ITERATIONS.md    what each verify pass caught
  REPORT.md        before/after, open items, client asks
design-system/<slug>/
  MASTER.md        the frozen design system
  pages/*.md       per-page overrides
```

## Two things worth knowing before you trust it

**The human gate in Phase 1 is load-bearing.** Everything after it is execution;
everything before it is analysis. The direction is the one irreversible call, and an
unsupervised model picks the safe option — you get a competent site that looks like
every other competent site. Ten minutes there beats any number of iterations after.

**The loop caps at four passes.** Not for cost — a loop still finding blockers on pass
five has a direction problem that implementation can't fix. It stops and reports
instead of grinding.
