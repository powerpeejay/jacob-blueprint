#!/usr/bin/env bash
# jacob-init.sh — scaffold a new Jacob Digital client website project
#
# Usage:
#   ./jacob-init.sh <client-slug> ["Client Display Name"]
#
# Blueprint location:
#   Defaults to the directory containing this script (so the blueprint folder
#   and jacob-init.sh travel together). Override with:
#     JACOB_BLUEPRINT_DIR=/path/to/blueprint ./jacob-init.sh client-slug
#
# One-time setup:
#   chmod +x jacob-init.sh
#   Optionally: ln -s "$(pwd)/jacob-init.sh" /usr/local/bin/jacob-init

set -euo pipefail

# ---- args ----
if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <client-slug> [\"Client Display Name\"]"
  echo "Example: $0 cafe-jacob \"Chez Jacob\""
  exit 1
fi

SLUG="$1"
NAME="${2:-$1}"
PROJECT_DIR="$HOME/Desktop/$SLUG"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BLUEPRINT_DIR="${JACOB_BLUEPRINT_DIR:-$SCRIPT_DIR}"

# ---- guards ----
if [[ ! -d "$BLUEPRINT_DIR" ]]; then
  echo "✗ Blueprint directory not found: $BLUEPRINT_DIR"
  echo "  Set JACOB_BLUEPRINT_DIR env var or run from the blueprint folder."
  exit 1
fi

if [[ ! -f "$BLUEPRINT_DIR/CLAUDE.md" ]]; then
  echo "✗ Blueprint missing CLAUDE.md at $BLUEPRINT_DIR"
  exit 1
fi

if [[ -d "$PROJECT_DIR" ]]; then
  echo "✗ Project folder already exists: $PROJECT_DIR"
  echo "  Pick a different slug or remove the existing folder."
  exit 1
fi

# ---- scaffold ----
echo "→ Creating $PROJECT_DIR"
mkdir -p "$PROJECT_DIR"/{brand_assets,reference,fonts,directions/previews,directions/_archive,design-system/pages,css,js,assets/img}
touch "$PROJECT_DIR/assets/img/.gitkeep"

echo "→ Copying blueprint files"
cp "$BLUEPRINT_DIR/CLAUDE.md"             "$PROJECT_DIR/CLAUDE.md"
cp "$BLUEPRINT_DIR/INSPIRATION.md"        "$PROJECT_DIR/INSPIRATION.md"
cp "$BLUEPRINT_DIR/INTAKE.template.md"    "$PROJECT_DIR/INTAKE.md"
cp "$BLUEPRINT_DIR/DIRECTION.template.md" "$PROJECT_DIR/directions/_template.md"
cp "$BLUEPRINT_DIR/DESIGN.md"             "$PROJECT_DIR/DESIGN.md.template"

# Optional helpers if present
[[ -f "$BLUEPRINT_DIR/serve.mjs" ]]            && cp "$BLUEPRINT_DIR/serve.mjs"            "$PROJECT_DIR/serve.mjs"
[[ -f "$BLUEPRINT_DIR/screenshot.mjs" ]]       && cp "$BLUEPRINT_DIR/screenshot.mjs"       "$PROJECT_DIR/screenshot.mjs"
[[ -f "$BLUEPRINT_DIR/fetch-photos.mjs" ]]     && cp "$BLUEPRINT_DIR/fetch-photos.mjs"     "$PROJECT_DIR/fetch-photos.mjs"
[[ -f "$BLUEPRINT_DIR/generate-favicon.mjs" ]] && cp "$BLUEPRINT_DIR/generate-favicon.mjs" "$PROJECT_DIR/generate-favicon.mjs"
[[ -f "$BLUEPRINT_DIR/pexels-config.json" ]]   && cp "$BLUEPRINT_DIR/pexels-config.json"   "$PROJECT_DIR/pexels-config.json"

# .env.example for Pexels API key (real .env stays gitignored)
cat > "$PROJECT_DIR/.env.example" <<'EOF'
# Copy to .env and fill in. Or set globally via OS env vars (preferred).
# Get key: https://www.pexels.com/api/
PEXELS_API_KEY=
EOF

# Replace placeholder in INTAKE
if command -v sed >/dev/null 2>&1; then
  sed -i.bak "s/\[CLIENT_NAME\]/$NAME/g" "$PROJECT_DIR/INTAKE.md" && rm "$PROJECT_DIR/INTAKE.md.bak"
fi

# package.json (so `npm run serve` etc. work)
cat > "$PROJECT_DIR/package.json" <<EOF
{
  "name": "${SLUG}-site",
  "version": "0.1.0",
  "type": "module",
  "private": true,
  "scripts": {
    "serve": "node serve.mjs",
    "shoot": "node screenshot.mjs",
    "shoot:all": "node screenshot.mjs --viewport=all",
    "shoot:mobile": "node screenshot.mjs --viewport=mobile",
    "shoot:full": "node screenshot.mjs --full-page",
    "shoot:dark": "node screenshot.mjs --dark",
    "shoot:rm": "node screenshot.mjs --reduced-motion",
    "fetch:photos": "node fetch-photos.mjs",
    "fetch:photos:dry": "node fetch-photos.mjs --dry-run",
    "favicon": "node generate-favicon.mjs"
  }
}
EOF

# Link to blueprint's shared node_modules (one install, all projects share)
SHARED_DEPS_OK=false
if [[ -d "$BLUEPRINT_DIR/node_modules/playwright" ]]; then
  ln -s "$BLUEPRINT_DIR/node_modules" "$PROJECT_DIR/node_modules"
  SHARED_DEPS_OK=true
  echo "→ Linked shared node_modules from blueprint"
else
  echo "⚠ Blueprint has no node_modules yet — see 'one-time setup' below"
fi

# Starter EXTERNAL_ASSETS.md
cat > "$PROJECT_DIR/EXTERNAL_ASSETS.md" <<EOF
# EXTERNAL_ASSETS.md — $NAME

Every third-party request the production site makes. DSGVO accountability.

| URL / domain | Purpose | Justification | DSGVO note |
|---|---|---|---|
| (none yet) | | | |

**Rule:** if it's not on this list, it doesn't load.
EOF

# Starter index.html (placeholder, will be replaced in Phase 3)
cat > "$PROJECT_DIR/index.html" <<EOF
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$NAME — placeholder</title>
</head>
<body>
  <p>Phase 0 / 1 / 2 not yet complete. See CLAUDE.md.</p>
</body>
</html>
EOF

# ---- git ----
echo "→ Initializing git"
cd "$PROJECT_DIR"
git init -q || echo "  (git init failed — non-fatal)"
cat > .gitignore <<'EOF'
.DS_Store
node_modules
node_modules/
.cache/
.parcel-cache/
screenshots/
*.log
.env
.env.local
EOF
# Initial commit is best-effort; missing global git config shouldn't kill scaffolding
git add -A 2>/dev/null || true
git commit -q -m "Initial scaffold from jacob-blueprint" 2>/dev/null \
  || echo "  (skipped initial commit — set git config user.email and run 'git commit' manually)"

# ---- next steps ----
echo ""
echo "✓ Project scaffolded: $PROJECT_DIR"
echo ""
echo "Next steps:"
echo "  1. cd \"$PROJECT_DIR\""
echo "  2. Drop client material into:"
echo "       reference/      (screenshots of old site, audit docs)"
echo "       brand_assets/   (logo, photography, brand docs — if client has them)"
echo "       fonts/          (woff2 files when known)"
echo "  3. code .            # opens in VS Code"
echo "  4. Start Claude Code session in this folder."
echo "  5. Say: \"new client, let's start\" — Claude Code will run Phase 0."
echo ""
echo "Phase-3 build tooling (already scaffolded):"
echo "  npm run favicon          # generate favicon.svg from DESIGN.md tokens"
echo "  npm run fetch:photos     # download Pexels photos per pexels-config.json (needs PEXELS_API_KEY env)"
echo ""

if $SHARED_DEPS_OK; then
  echo "Build-loop tools (ready, shared from blueprint):"
  echo "  npm run serve         # http://localhost:3000"
  echo "  npm run shoot:all     # screenshot all 4 breakpoints"
  echo ""
else
  echo "One-time setup (run once, all future projects share):"
  echo "  cd \"$BLUEPRINT_DIR\""
  echo "  npm init -y"
  echo "  npm install -D playwright"
  echo "  npx playwright install chromium"
  echo ""
  echo "Then re-run jacob-init for this project to get the symlink,"
  echo "or manually: ln -s \"$BLUEPRINT_DIR/node_modules\" \"$PROJECT_DIR/node_modules\""
  echo ""
fi
