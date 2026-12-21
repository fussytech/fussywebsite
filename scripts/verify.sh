#!/usr/bin/env bash
# Structural checks for the Fussy Tech static site. No dependencies.
#
# NOTE: every check assigns grep output to a variable first and then loops
# over it. Do NOT refactor these into `grep ... | while read`: a pipeline
# runs the loop body in a subshell, so `fail=1` would be discarded and the
# script would exit 0 while reporting failures.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
err() { printf '  FAIL: %s\n' "$1"; fail=1; }
ok()  { printf '  ok:   %s\n' "$1"; }

PAGES=(docs/index.html docs/services/index.html docs/contact/index.html docs/privacy/index.html
       docs/cabseyes/privacy/index.html docs/cabseyes/support/index.html)

echo "== pages exist =="
for p in "${PAGES[@]}"; do
  if [ -f "$p" ]; then ok "$p"; else err "$p missing"; fi
done

# Nothing below can run meaningfully without the pages.
if [ $fail -ne 0 ]; then echo; echo "FAIL (pages missing)"; exit 1; fi

echo "== no design-canvas syntax survived =="
hits=$(grep -rlE '<x-dc|<sc-if|<sc-for|<helmet|\{\{|onClick=' docs/ 2>/dev/null || true)
if [ -n "$hits" ]; then
  for f in $hits; do err "template syntax in $f"; done
else ok "clean"; fi

echo "== zero JavaScript =="
hits=$(grep -rl '<script' docs/ 2>/dev/null || true)
if [ -n "$hits" ]; then
  for f in $hits; do err "script tag in $f"; done
else ok "no script tags"; fi

echo "== no external hosts =="
# Only HTML and CSS can trigger a runtime fetch in a static site (markup and
# stylesheets are what browsers parse for requests), so this check is scoped
# to *.html/*.css. Text assets such as the font licence are deliberately out
# of scope even though they contain URLs as prose.
hits=$(grep -rhoE --include='*.html' --include='*.css' 'https?://[a-zA-Z0-9.-]+' docs/ 2>/dev/null \
       | grep -vE '^https?://(fussytech\.com|www\.fussytech\.com|www\.sitemaps\.org|www\.w3\.org)$' \
       | sort -u || true)
if [ -n "$hits" ]; then
  for h in $hits; do err "external ref $h"; done
else ok "self-contained"; fi

echo "== correct contact address =="
if grep -rq 'fussytech\.co\.uk' docs/; then err "stale .co.uk address present"; else ok "no .co.uk"; fi
if grep -rq 'sales@fussytech\.com' docs/; then ok "sales@ present"; else err "sales@fussytech.com missing"; fi

echo "== no response-time promise =="
if grep -riq 'same working day' docs/; then err "reply-time promise present"; else ok "no promise"; fi

echo "== statutory disclosure on every page =="
for p in "${PAGES[@]}"; do
  if grep -q '17271275' "$p" && grep -q 'James Carter Road' "$p"; then
    ok "disclosure in $p"
  else err "disclosure missing in $p"; fi
done

echo "== page metadata =="
meta_fail=0
for p in "${PAGES[@]}"; do
  for tag in '<title>' 'name="description"' 'property="og:title"' 'rel="canonical"'; do
    if ! grep -q "$tag" "$p"; then err "$p missing $tag"; meta_fail=1; fi
  done
done
[ $meta_fail -eq 0 ] && ok "metadata complete"

echo "== internal links resolve =="
links=$(grep -rhoE 'href="/[^"#]*"' docs/ | sed 's/href="//;s/"$//' | sort -u)
link_fail=0
for link in $links; do
  case "$link" in
    */) target="docs${link}index.html" ;;
    *)  target="docs${link}" ;;
  esac
  if [ ! -f "$target" ]; then err "broken link $link -> $target"; link_fail=1; fi
done
[ $link_fail -eq 0 ] && ok "all internal links resolve"

echo
if [ $fail -eq 0 ]; then echo "PASS"; exit 0; else echo "FAIL"; exit 1; fi
