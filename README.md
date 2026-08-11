# Fussy Tech website

The marketing site for Fussy Tech Ltd — https://fussytech.com

Static HTML. No build step, no dependencies, no JavaScript. `src/` is the
document root; everything else is repo furniture that never ships.

## Run it locally

```bash
python3 -m http.server 8000 --directory src
# open http://localhost:8000
```

## Verify before pushing

```bash
./scripts/verify.sh
```

Checks that no design-canvas syntax survived the conversion, that nothing
reaches out to a third-party host at runtime, that every internal link
resolves, and that each page carries its metadata.

## Deploying

Cloudflare Pages, connected to this repo. No build command; output
directory `src`. Every push to `main` publishes. See `DEPLOY.md` for the
DNS cutover, which has a load-bearing step order.

## Where the design came from

`design/prototype/` holds the original Claude design-canvas artifact and
the full untrimmed Broadsheet design system. It does not ship. Consult it
when you need a component the live stylesheet no longer carries.
