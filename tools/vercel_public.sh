#!/usr/bin/env bash
# Assembles what Vercel serves: ONLY the built pages, never the source.
#   public/index.html          the app (built and tested by ci.yml)
#   public/staging/index.html  the staging preview (built and tested by staging.yml)
#   public/roadmap.html
#   public/vercel.json         headers and redirects for the deployment
#   public/desktop/            the Windows app's installer and update feed (latest.yml), when
#                              desktop-dist/ holds them (vercel.yml fetches the latest release)
# Used by .github/workflows/vercel.yml, which uploads public/ with the Vercel CLI.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/public"
rm -rf "$out" && mkdir -p "$out/staging"
cp "$root/index.html"         "$out/index.html"
cp "$root/staging/index.html" "$out/staging/index.html"
cp "$root/roadmap.html"       "$out/roadmap.html"
if [ -f "$root/desktop-dist/latest.yml" ]; then
  mkdir -p "$out/desktop"
  cp "$root"/desktop-dist/latest.yml "$root"/desktop-dist/*.exe "$root"/desktop-dist/*.blockmap "$out/desktop/"
  # a stable download link for staff: always the newest installer
  exe=$(ls "$out"/desktop/DONE-Setup-*.exe | sort -V | tail -1)
  cp "$exe" "$out/desktop/DONE-Setup.exe"
fi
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
