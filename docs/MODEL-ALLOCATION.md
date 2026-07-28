# Model allocation

## Does the boss have to be Fable?

No. Opus works as the lead. The question is what the lead's job actually is.

The lead does three things: decompose the work, gate the direction, synthesize the
results. That's low token volume and high judgment concentration — the opposite of the
workers, which are high volume and (once MASTER.md is frozen) low judgment. So the
principle is a **gradient**, not a specific model:

> The lead should be the most capable model you're willing to run. Workers should be
> the cheapest model that does their job well. What you must avoid is lead and workers
> being the same model — then you've paid for orchestration overhead and bought no
> specialization.

**The default lead is Opus.** It costs less and loses surprisingly little, because
MASTER.md and the audit agents absorb much of what would otherwise ride on the lead's
judgment. Fable at the top buys sharper decomposition and better taste at the Phase 1
gate, but that's an opt-in upgrade, not the baseline — it lives in the `max` profile.

Note that Fable ships with conservative safeguards that route a small share of queries
to Opus, so some turns are answered by Opus regardless of what you launched with. How
either model draws against your particular plan's limits is worth checking against
current docs rather than assumed.

## Set the lead

```bash
claude --model opus     # default — cheaper, ~as good once the brief is detailed
claude --model fable    # opt-in: sharpest decomposition and direction judgment
```

The lead's model comes from the launch flag or the `model` key in
`.claude/settings.json`; the CLI flag wins if both are set.

## Set the workers

```bash
./set-profile.sh balanced   # default
./set-profile.sh max
./set-profile.sh budget
```

It rewrites the `model:` line in each agent file. Commit the result so the whole repo
runs the same profile.

## The profiles

| Agent | budget | **balanced** | max | Why |
|---|---|---|---|---|
| *lead* | opus | **opus** | fable | One irreversible call: the direction |
| `design-researcher` | haiku | **sonnet** | opus | Reading and summarizing; the lead reviews the output anyway |
| `signature-builder` | sonnet | **opus** | fable | The hero decides whether the site reads as considered or generic |
| `ui-implementer` | sonnet | **sonnet** | opus | Highest volume; the spec is already decided, so it's execution |
| `design-critic` | sonnet | **opus** | opus | Quality gate — severity calls need judgment, and a soft critic makes the loop worthless |
| `a11y-auditor` | sonnet | **sonnet** | sonnet | WCAG criteria are objective; the tooling does the finding |
| `seo-auditor` | sonnet | **sonnet** | sonnet | Same — checklist against built output |
| `token-auditor` | haiku | **haiku** | haiku | Grep with a report format. Opus adds nothing but cost |

The two places not to economize are `signature-builder` and `design-critic`. Everything
else is either mechanical or reviewed downstream; those two are where quality is
created and where it's caught.

## Where the cost actually is

If you're minimizing spend, the lead is the wrong place to look. It's a handful of
turns across the whole run — decompose, gate, triage, report. Downgrading it saves
very little and costs you judgment on the one irreversible decision.

The real consumer is `design-critic`. It runs on every reviewed route, on every verify
pass, and each run drives a browser and returns screenshots — image tokens, not just
text. Four passes across eight routes is 32 Opus browser sessions, which will dwarf
everything else in the run including the lead and the signature builder combined.

Two ways to cut it that don't cost you the quality gate:

1. **Review representative routes, not every route.** Seven pages generated from one
   template are one page for review purposes. Pick the homepage, one instance of each
   distinct template, and any page with a form. `redesign.md` does this by default.
2. **Narrow later passes.** Pass 1 reviews the representative set; passes 2-4 review
   only routes with open findings. A page that came back clean doesn't need re-reviewing
   unless a shared file changed underneath it.

Downgrading the critic to Sonnet is the last resort, not the first. A critic that
misses failures or inflates preferences into blockers makes the entire loop untrustworthy
— and then you're paying for iterations that verify nothing.

## The one thing that silently breaks all of this

`CLAUDE_CODE_SUBAGENT_MODEL` sits at the top of the resolution order — above the
per-invocation parameter and above frontmatter. If it's set anywhere in your
environment, every agent in this kit runs on that one model no matter what its file
says, and nothing warns you. You'll see the cost, not the cause.

```bash
echo "${CLAUDE_CODE_SUBAGENT_MODEL:-unset}"   # must print: unset
```

Subagent model routing has also had recurring bugs across versions. Verify once at the
start of a run — ask a worker what model it's on — rather than trusting the frontmatter
took.

## Concurrency

`.claude/settings.json` caps concurrent subagents at 6. Four auditors run in parallel
each verify pass, so leaving headroom above four keeps a stalled auditor from blocking
the loop. Raise it if you're fanning out across many pages, but note that every
returning subagent's report lands in the lead's context — twelve parallel workers will
compact the lead mid-run and you'll lose the plan.
