# Fussy Tech Ltd Website — Design Spec

**Date:** 2026-08-11
**Status:** Approved, ready for implementation planning
**Repo:** `fussytech/fussywebsite` (private, created 2026-08-11; `SYKindaCodes` has write)
**Code:** `SYCodes/fussywebsite/`

## Purpose

Turn the existing Fussy Tech design-canvas prototype into a real, deployable static
website for the company domain `fussytech.com`.

The prototype is a Claude design-canvas artifact (`Fussy Tech.dc.html`). It renders
only through a runtime that fetches React from unpkg at page load, routes between
pages via JavaScript state rather than URLs, and carries a contact form whose submit
handler does nothing but flip a boolean. It is a good design and unusable as a website.

## Starting state

| Thing | State as of 2026-08-11 |
|---|---|
| Domain | `fussytech.com`, registrar Squarespace Domains, **expires 17 Apr 2027** |
| Nameservers | Google Cloud DNS (`ns-cloud-b{1..4}.googledomains.com`) |
| Email | Google Workspace, `MX → smtp.google.com`. `sales@fussytech.com` is live |
| Website | A records point at Squarespace hosting; `www.fussytech.com` returns 404 — nothing published |
| `fussytech.co.uk` | **Not registered.** The prototype's `hello@fussytech.co.uk` address does not exist |
| Repo | `fussytech/fussywebsite`, private, empty. `fussytech` is a **personal user account**, not an organisation |
| Obsidian | No Fussy Tech folder under `2 - Life Segments/Entrepreneurship/` |

Nothing is live, so there is nothing to break by deploying.

## Approach

Plain static HTML, no build step. Four hand-written pages, the Broadsheet stylesheet
carried over, fonts self-hosted, zero JavaScript. Served by Cloudflare Pages directly
from the repo with no build command.

Rejected: **Astro** and **Eleventy**. Both solve nav/footer duplication with templating,
but cost an npm dependency tree and a build step to produce four static pages whose
content changes quarterly. Revisit if the site grows a blog or case studies — migrating
four HTML files is a couple of hours' work.

Accepted trade-off: nav and footer are duplicated across four files. Changing the nav
means editing four places.

## Site structure

```
fussy-tech-website/
├── README.md
├── DESIGN.md
├── .gitignore                      .DS_Store, .thumbnail, editor cruft
├── src/                            ← Cloudflare Pages output directory
│   ├── index.html                  Home
│   ├── services/index.html         Services
│   ├── contact/index.html          Contact
│   ├── privacy/index.html          Privacy notice
│   ├── assets/
│   │   ├── styles.css              Broadsheet, trimmed
│   │   └── fonts/                  self-hosted Source Serif 4 (woff2)
│   ├── favicon.svg
│   ├── robots.txt
│   └── sitemap.xml
└── design/
    └── prototype/                  original .dc.html + full untrimmed design system
```

Directory-based URLs (`/services/`, not `/services.html`).

## Conversion work

**Remove the runtime.** Delete `support.js`, `image-slot.js` and `_ds_bundle.js`.
Resolve `<x-dc>`, `<sc-if>`, `<sc-for>` and every `{{ }}` binding at authoring time —
the five services become five written-out HTML blocks.

**Real navigation.** Replace JS state routing with `<a href>` links, so the back button
works and the site is crawlable.

**Page metadata.** The prototype has none. Each page gets a `<title>`, meta description,
and Open Graph tags. Add `favicon.svg`, `robots.txt`, `sitemap.xml`.

**Self-host fonts.** The stylesheet currently `@import`s Source Serif 4 from
`fonts.googleapis.com`, which discloses every visitor's IP to Google — the pattern a
German court found in breach of GDPR in 2022 (LG München I, 3 O 17493/20). Self-hosted
woff2 is faster and removes the third party.

**Drop the image slot.** One unfilled placeholder on the home page ("Drop a photo of the
team or a screen") with no photo to fill it. The layout holds without it. Add later.

**Zero JavaScript.** `print-plates.js` only added a pointer-follow drift to the heading
plates and SVG filters for the `.cmyk` image treatment. The image treatment dies with the
image slot; the drift is decoration. The signature CMYK plate heading is pure CSS —
layered spans with `mix-blend-mode: multiply`, and `--press-nx/--press-ny` fall back to
`0` when no script runs.

**Trim the stylesheet.** ~46 rule blocks of 394 lines are unreachable on this site:
`.card`, `.table`, `.dialog`, `.seg`, `.elev-*`, `.hr`, `.halftone` (26, unused
components); `.cmyk` image treatment and `sep-*` filters (9, die with the image slot);
`.field`, `.input`, `.radio`, `.dot` (11, die with the form). The full sheet is preserved
in `design/prototype/` for later reuse.

## Content

Copy carries over verbatim from the prototype. Four changes:

1. `hello@fussytech.co.uk` → `sales@fussytech.com` in all three occurrences.
2. **Contact form removed**, replaced by the email address presented prominently.
   Decided against a form service: a `mailto:` costs nothing to run and adds no
   third-party dependency. Consequence accepted — a form converts better.
3. **The "Reply time — Same working day" row is removed.** No response-time promise.
4. Footer gains statutory trading disclosures (below).

Deliberately kept: "Discovery call: free", "Thirty minutes, no charge, no deck", and the
five "Typical shape —" lines quoting durations and the fixed-price audit arrangement.
These were reviewed and retained as offers that do real selling work.

## Legal

**Trading disclosures.** The Companies (Trading Disclosures) Regulations 2015 require a
UK limited company's website to state its registered name, company number, place of
registration and registered office address. The prototype gives only "Fussy Tech Ltd,
England & Wales". The footer becomes:

> Fussy Tech Ltd · Registered in England & Wales, company no. 17271275 ·
> Registered office: 82a James Carter Road, Mildenhall, IP28 7DE

**Open action:** these two values come from notes dated 2026-07-14 and must be confirmed
against the current Companies House record before the site is published.

**Privacy notice.** With no form, no cookies and no analytics, the site collects nothing.
The notice says exactly that, and gives a contact route for data questions.

## Deployment

**Host: Cloudflare Pages.** Free tier permits commercial use, unlimited bandwidth.
Vercel's Hobby tier forbids commercial use — a trading company would need Pro at
$20/month. Netlify's free tier permits commercial use but caps bandwidth at 100GB.
Configuration: connect the GitHub repo, no build command, output directory `src`.
Every push to `main` publishes.

**DNS cutover.** Moving nameservers to Cloudflare moves the entire zone, including the
MX record. If MX is not carried across, `sales@fussytech.com` stops receiving mail — and
that address is the site's only contact route. Order is therefore load-bearing:

1. Add the domain to Cloudflare; let it import the existing records.
2. **Verify the imported zone contains `MX → smtp.google.com`.** Do not proceed otherwise.
3. Deploy to the `*.pages.dev` URL and confirm the site is correct there.
4. Switch nameservers at Squarespace.
5. Re-verify MX resolves; send a live test email to `sales@fussytech.com`.
6. Attach the custom domain in Cloudflare Pages; wait for the TLS certificate.

Steps 1, 2, 4 and 6 require Sinan's logins and cannot be automated here.

## Verification

No unit tests — it is static HTML. The checks that matter:

- All four pages render standalone from `file://` and from a local server.
- **Zero external network requests** — no unpkg, no `fonts.googleapis.com`. This is the
  GDPR point and is confirmed from the browser network panel, not assumed.
- Every internal link resolves; no 404s between pages.
- Renders correctly at mobile, tablet and desktop widths.
- HTML validates; heading hierarchy is correct; the CMYK plate headings expose clean text
  to assistive technology (the `.paper` span carries the real text, `.plate` spans are
  `aria-hidden`).
- Visual comparison against the prototype to confirm the design did not drift.

## Migration of the existing folder

The prototype currently sits at `SYCodes/Fussy Tech Ltd website design/` (spaces in the
path), with a duplicate export `SYCodes/Fussy Tech Ltd website design.zip` (88 KB)
alongside it. The folder is copied into the new repo at `design/prototype/`; the original
is left in place untouched until the repo is pushed and verified, then removed. The `.zip`
is redundant once the files are in git and is not copied into the repo.

## Project admin

Per `CLAUDE.md`, a new project also needs a Notion project page in the Projects database
and an Obsidian folder under `2 - Life Segments/Entrepreneurship/Fussy Tech/`, with all
three locations cross-linked. Neither exists yet.

## Known future consideration

`fussytech` is a personal GitHub user account, so Musti can only ever be a collaborator on
this repo, not a co-owner — which sits awkwardly with the company's 50/50 ownership.
GitHub can convert a user account into an organisation, and doing so is cheapest while the
account holds little. Not blocking; worth revisiting before the repo accumulates history.

## Out of scope

Blog, case studies, an About/team page, a working contact form, analytics, the home-page
photograph, and `fussytech.co.uk` registration.
