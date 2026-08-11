# Deploying fussytech.com

Cloudflare Pages, connected to `fussytech/fussywebsite`. No build command,
output directory `src`. Every push to `main` publishes.

## Starting state (11 Aug 2026)

- Registrar: Squarespace Domains. **Domain expires 17 Apr 2027.**
- Nameservers: Google Cloud DNS (`ns-cloud-b{1..4}.googledomains.com`)
- Email: Google Workspace, `MX → smtp.google.com`. Live and in use.
- Website: A records point at Squarespace; `www` returns 404. Nothing published.

## The risk

Moving nameservers to Cloudflare moves the **whole zone, including MX**. If
the MX record does not come across, `sales@fussytech.com` stops receiving
mail — and that address is the site's only contact route. Do these in order.

- [ ] 1. Cloudflare → Add a site → `fussytech.com`. Let it import records.
- [ ] 2. **Verify the imported zone lists `MX → smtp.google.com`.** If it does
       not, add it manually before going further. Do not skip this.
- [ ] 3. Pages → Connect to Git → `fussytech/fussywebsite`. Build command:
       none. Output directory: `src`. Deploy.
       Build output directory is src — everything above it (README, DESIGN.md, DEPLOY.md, scripts/, design/) stays out of the published site.
- [ ] 4. Confirm the site is correct on the `*.pages.dev` URL — all four
       pages, fonts loading, no console errors.
- [ ] 5. Squarespace → Domains → change nameservers to the two Cloudflare
       gave you. Propagation is usually minutes, up to 24h.
- [ ] 6. Verify email survived:
       ```bash
       dig +short fussytech.com MX     # expect: 1 smtp.google.com.
       ```
       Then send a real test email to `sales@fussytech.com` and confirm it
       arrives.
- [ ] 7. Pages → Custom domains → add `fussytech.com` and `www.fussytech.com`.
       Wait for the TLS certificate to issue.
- [ ] 8. Confirm both resolve over HTTPS:
       ```bash
       curl -sSI https://fussytech.com | head -1
       curl -sSI https://www.fussytech.com | head -1
       ```
- [ ] 9. Set a calendar reminder for **March 2027** to renew the domain.

## Rollback

Nothing is currently published at fussytech.com, so there is no live site to
lose. If email breaks, revert the nameservers at Squarespace to the Google
Cloud DNS ones and mail flow returns.

## Before you deploy

`./scripts/verify.sh` must exit 0. It checks that no design-canvas template
syntax survived, that the site makes no external network requests, that every
internal link resolves, that each page carries its metadata and the statutory
company disclosure, and that no response-time promise crept back in.

One thing it cannot check: how the site actually looks. The CMYK plate heading
on the home page has never been rendered in a browser during development. Open
all four pages and look at them before pointing a domain at this:

```bash
python3 -m http.server 8000 --directory src
# then visit http://localhost:8000/
```
