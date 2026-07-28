# Example: Kagasoff Law Firm

A worked example on a real repo (`rizgosla/Kagasoff`), so the generic template has
something concrete to point at.

## CLAUDE.md — Project block

```md
## Project

- **Repo:** Kagasoff — marketing site for Kagasoff Law Firm, A.P.C. (Westminster, CA).
  Its job is to convert a stressed person searching for a lawyer into a consultation call.
- **Stack:** Astro 5.6 (static), Tailwind CSS v4 via `@tailwindcss/vite`. No UI library.
- **Dev server:** `npm run dev` → http://localhost:4321
- **Build gate:** `npm run build` passes clean
- **Jurisdiction:** California. The Unruh Civil Rights Act attaches statutory damages
  to ADA violations, and web accessibility suits against small professional firms are
  routine here. Treat the AA floor as a real requirement, not a nice-to-have.

## Repo-specific rules

- Tokens live in `src/styles/global.css` under `@theme`, surfacing as Tailwind
  utilities (`bg-navy`, `text-brass`, `font-serif`). **Lead-only file.**
- `src/data/practiceAreas.ts` drives the home list, footer, Services menu, contact
  dropdown, and every `/practice/<slug>` page. Adding an object must be enough to
  produce a new page. **Lead-only file.**
- `src/layouts/BaseLayout.astro` owns `<head>`, fonts, and per-page metadata.
  **Lead-only file.**
- `Placeholder.astro` renders striped boxes where photography goes. Preserve the
  swap-in seam; don't bake in stock images.
- The contact form validates client-side and delivers nowhere. Don't wire it to a
  third-party endpoint without asking — that decision has privacy implications for
  people typing legal problems into a text box.
```

## What the audits will find first

From reading the current repo, before running anything:

- **Eight raw hex values** in components and helper classes, outside the `@theme`
  block — the striped placeholder gradient and its label color among them. The token
  auditor will flag every one.
- **Contrast is the open question.** `--color-ink: #5b5446` on `--color-paper:
  #faf8f3`, and `--color-slate: #8493ab` on navy, both need measuring rather than
  eyeballing. Footer text on a dark ground is where these palettes usually fail AA.
- **Seven practice pages from one template** means seven near-identical `<title>`
  and meta descriptions unless `[slug].astro` generates them per-area. That's the
  single highest-value SEO fix in the repo.
- **No structured data.** A law firm with a physical office and seven services is
  the textbook case for `LegalService` + `PostalAddress` + per-page `Service`.
  Also: the NAP has to be in crawlable text, identical to the Google Business Profile.
- **Placeholder photography** is a `<!-- NEEDS-CLIENT -->` item, not a design problem
  to solve with stock images.

## BRIEF.md — the fields that matter most here

- **The visitor's emotional state.** Someone facing a DUI, someone facing a licensing
  board hearing, and someone in a custody dispute are three different visitors with
  three different first questions. The current site treats them as one.
- **What it must not feel like.** Regional legal sites converge hard: gavel imagery,
  stock handshake photos, a shouting phone number, five badge logos above the fold.
  Naming that explicitly is what steers away from it.
- **Real credentials and process.** Bar admissions, the actual consultation flow,
  real hours. Absent → `<!-- NEEDS-CLIENT -->` rather than an invented claim. Invented
  legal credentials or case results are a bar compliance problem, not a copy problem.
- **Exact NAP.** Must match the Google Business Profile character for character.

## One observation before you run it

The current direction is navy `#16243d` + paper `#faf8f3` + brass `#9c7a3c`, with
Cormorant Garamond over Libre Franklin. Competent and safe — and also almost exactly
where AI-generated design converges right now: warm cream ground, high-contrast serif
display, warm metallic accent. It reads as "law firm" because it reads as *every* law
firm.

So be suspicious if Phase 1 hands you that same shape back. The interesting question
isn't "what says trustworthy attorney." It's what's specific to *this* practice: seven
areas spanning criminal defense to real estate is an unusual range, and a firm handling
both a professional license hearing and a boundary dispute has a positioning story
generic prestige-serif doesn't tell.

That's what the Phase 1 human gate is for.

## Review set

Seven practice pages come from one `[slug].astro` template, so the browser review set is
four routes, not ten: `/` (hero and practice index), `/about`, `/contact` (the form), and
one practice page as the template instance. The SEO auditor still runs across all ten,
since titles and structured data are genuinely per-page.

## Run

```bash
cd ~/code/Kagasoff
~/tools/claude-redesign-kit/install.sh
# fill BRIEF.md and the Project block
./set-profile.sh balanced
echo "${CLAUDE_CODE_SUBAGENT_MODEL:-unset}"   # unset
claude --model opus
```
```
/redesign law firm Southern California multi-practice restrained regional
          approachable-not-corporate
```
