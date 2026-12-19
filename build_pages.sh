#!/usr/bin/env bash
# Cloudflare Pages build: publish ONLY the built pages, never the source.
# Pages settings: build command "bash build_pages.sh", output directory "public".
# index.html and staging/index.html are built and committed by CI (ci.yml, staging.yml).
set -euo pipefail
cd "$(dirname "$0")"
rm -rf public && mkdir -p public/staging
cp index.html public/index.html
cp staging/index.html public/staging/index.html
cp roadmap.html public/roadmap.html
# a refresh must pick up a new build
printf '/*\n  Cache-Control: no-cache\n  X-Content-Type-Options: nosniff\n' > public/_headers
# old GitHub Pages paths (alampluz.github.io/DONE/...) keep working on the new domain
printf '/DONE /  302\n/DONE/* /:splat  302\n' > public/_redirects
echo "published: $(ls public | tr '\n' ' ')"
