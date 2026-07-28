# Third-party attribution

## ui-ux-pro-max-skill

Copyright (c) 2024 Next Level Builder — MIT License
https://github.com/nextlevelbuilder/ui-ux-pro-max-skill

This kit **depends on** that project at runtime; it is not bundled or vendored here.
`.claude/commands/redesign.md` invokes its `search.py` from wherever the skill is
installed, and `.claude-plugin/marketplace.json` pins the version.

One file is **derived** from that project and carries its MIT terms:

| This repo | Derived from | What changed |
|---|---|---|
| `.claude/agents/design-critic.md` | `stack/.claude/agents/design-review.md` | Renamed to avoid collision when both are installed; retargeted at the redesign verify loop; accessibility phases moved out to a dedicated `a11y-auditor`; Playwright declared inline rather than assumed; report format kept substantially as-is |

### MIT License (ui-ux-pro-max-skill)

Permission is hereby granted, free of charge, to any person obtaining a copy of this
software and associated documentation files (the "Software"), to deal in the Software
without restriction, including without limitation the rights to use, copy, modify,
merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to the following
conditions: the above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED.

---

## andrej-karpathy-skills

https://github.com/multica-ai/andrej-karpathy-skills

The four working principles in `CLAUDE.md` — think before coding, simplicity first,
surgical changes, goal-driven execution — are adapted from that repository's
`CLAUDE.md`, condensed and re-scoped for redesign work. Check that repo for its
current license terms before redistributing this file.

---

Everything else in this repo — the phase machine in `redesign.md`, the researcher /
signature-builder / implementer / a11y / SEO / token agents, `install.sh`, and
`set-profile.sh` — is original.
