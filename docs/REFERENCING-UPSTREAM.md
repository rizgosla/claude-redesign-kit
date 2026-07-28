# Referencing ui-ux-pro-max-skill from this repo

Four things to get right: **don't copy it**, **pin it**, **attribute the one derived
file**, and **make the runtime path resolve**.

## 1. Depend, don't vendor — and don't fork

You call their `search.py` and read their databases unchanged. That's consumption, not
divergence, so:

- **Don't fork.** A fork says "I've diverged and may send changes back." You'd be
  merging upstream churn forever for changes that don't affect you, and every consumer
  would clone ~7 MB of CSV design databases they already have installed as a plugin.
- **Don't vendor.** Copying their `.claude/skills/` into this repo gives you two skill
  trees and a `design-critic` sitting next to their `design-review`, with no clear
  answer about which Claude delegates to. It also freezes you at whatever version you
  copied, silently.
- **Don't submodule.** It technically works and it pins cleanly, but it means every
  consumer needs `--recurse-submodules` and you've coupled checkout mechanics to a
  dependency the plugin system already knows how to install.

**Fork them only when you want to change their thing** — e.g. contributing an
Astro-specific file to their `stack/` directory. That's a fork plus a PR, and it stays
a separate repo from this kit.

## 2. Pin it in your marketplace

`.claude-plugin/marketplace.json` catalogs both this kit and upstream, so one
marketplace install gets a user both:

```json
{
  "name": "redesign-kit",
  "source": "./"
},
{
  "name": "ui-ux-pro-max",
  "source": {
    "source": "github",
    "repo": "nextlevelbuilder/ui-ux-pro-max-skill",
    "ref": "v2.11.3"
  }
}
```

A marketplace entry's `source` can point at an external GitHub repo, so your catalog
and their code stay in separate repos with an explicit version between them.

**Pin to a tag, not `main`.** They're on semantic-release, so `main` moves without
telling you, and a change to their CSV schema or CLI flags breaks your Phase 1 silently
— the run continues and just produces a worse design system. Bump the `ref`
deliberately, run one redesign against it, then commit the bump.

Users install with:

```bash
/plugin marketplace add rizgosla/claude-redesign-kit
/plugin install redesign-kit
/plugin install ui-ux-pro-max
```

Or automatically per project, in the target repo's `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "redesign-kit": {
      "source": { "source": "github", "repo": "rizgosla/claude-redesign-kit" }
    }
  }
}
```

## 3. Attribute the derived file

Their license is MIT, which permits copying and adapting as long as the copyright
notice travels with it. Exactly one file here is derived —
`.claude/agents/design-critic.md`, adapted from their
`stack/.claude/agents/design-review.md`. `NOTICE.md` names it, says what changed, and
carries their copyright line. Link their repo from your README too; attribution that
only lives in a file nobody opens is technically compliant and practically rude.

Everything else in this kit is original, so the repo's own LICENSE covers it normally.

## 4. Make the path resolve at runtime

This is the part that actually breaks.

`${CLAUDE_PLUGIN_ROOT}` resolves to **the plugin that owns the file it appears in**.
It's correct inside upstream's `SKILL.md`. Inside your `redesign.md` it points at *your*
kit — or at nothing, if you installed via `install.sh` as plain project files. Copying
their invocation line verbatim gives you a path that silently doesn't exist.

`redesign.md` discovers it instead, and hard-stops if it can't:

```bash
UIUX=$(find ~/.claude/plugins "$HOME/.claude/skills" ./.claude/skills \
       -path '*ui-ux-pro-max/scripts/search.py' 2>/dev/null | head -1)
[ -n "$UIUX" ] || { echo "ui-ux-pro-max not installed — stop"; exit 1; }
```

The hard stop matters more than the resolver. Without it, a missing skill doesn't error
— Claude just invents a design system from general knowledge and the run looks
completely normal. You'd get a finished redesign that never touched their database.

## Skills: three ways they get used

| Mechanism | Reliability | Where |
|---|---|---|
| Auto-discovery by description | Per-turn judgment call | Anywhere |
| `skills:` frontmatter preload | Guaranteed — full text injected at startup | `signature-builder`, `ui-implementer` |
| Direct `search.py` execution | Guaranteed if the path resolves | Phase 1 |

The `skills:` field is the important one for workers. Subagents don't inherit your
conversation, so a worker that doesn't preload has no idea the design database exists.
Preloading costs context in every worker that declares it, which is why only the two
building agents do it — the auditors carry their own rubrics.

If a preload doesn't take, the likely cause is namespacing: plugin skills register
under a scoped name. Check the registered name and update the frontmatter to match.
