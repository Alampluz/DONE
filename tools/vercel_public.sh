#!/usr/bin/env bash
# Assembles what Vercel serves: ONLY the built pages, never the source.
#   public/index.html          the app (built and tested by ci.yml)
#   public/staging/index.html  the staging preview (built and tested by staging.yml)
#   public/roadmap.html
#   public/vercel.json         headers and redirects for the deployment
# Used by .github/workflows/vercel.yml, which uploads public/ with the Vercel CLI.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/public"
rm -rf "$out" && mkdir -p "$out/staging"
cp "$root/index.html"         "$out/index.html"
cp "$root/staging/index.html" "$out/staging/index.html"
cp "$root/roadmap.html"       "$out/roadmap.html"
cat > "$out/vercel.json" <<'JSON'
{
  "$schema": "https://openapi.vercel.sh/vercel.json",
  "framework": null,
  "trailingSlash": false,
  "redirects": [
    { "source": "/DONE", "destination": "/", "permanent": false },
    { "source": "/DONE/staging", "destination": "/staging", "permanent": false },
    { "source": "/DONE/:path*", "destination": "/:path*", "permanent": false }
  ],
  "headers": [
    { "source": "/(.*)", "headers": [
      { "key": "Cache-Control", "value": "no-cache" },
      { "key": "X-Content-Type-Options", "value": "nosniff" }
    ] }
  ]
}
JSON
echo "public/: $(cd "$out" && find . -type f | sort | tr '\n' ' ')"
