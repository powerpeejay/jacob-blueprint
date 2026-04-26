# jacob-init.ps1 -- scaffold a new Jacob Digital client website project (Windows-native)
#
# Usage:
#   .\jacob-init.ps1 <client-slug> ["Client Display Name"]
#
# Blueprint location:
#   Defaults to the directory containing this script.
#   Override: $env:JACOB_BLUEPRINT_DIR = "C:\path\to\blueprint"
#
# Equivalent of jacob-init.sh -- uses junctions (no Developer Mode needed)
# and writes generated files as UTF-8 no-BOM so Node parses them cleanly.
#
# Note: this script itself is ASCII-only on purpose -- PowerShell 5.1 reads
# UTF-8-without-BOM source files as Windows-1252, which mangles Unicode
# arrows like "->" and trips the parser. Keep it ASCII to stay portable.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Slug,

    [Parameter(Position = 1)]
    [string]$Name
)

$ErrorActionPreference = 'Stop'

if (-not $Name) { $Name = $Slug }

$ProjectDir   = Join-Path $env:USERPROFILE "Desktop\$Slug"
$BlueprintDir = if ($env:JACOB_BLUEPRINT_DIR) { $env:JACOB_BLUEPRINT_DIR } else { $PSScriptRoot }

# ---- guards ----
if (-not (Test-Path -PathType Container -Path $BlueprintDir)) {
    Write-Host "[x] Blueprint directory not found: $BlueprintDir"
    Write-Host "    Set `$env:JACOB_BLUEPRINT_DIR or run this script from the blueprint folder."
    exit 1
}

if (-not (Test-Path -PathType Leaf -Path (Join-Path $BlueprintDir 'CLAUDE.md'))) {
    Write-Host "[x] Blueprint missing CLAUDE.md at $BlueprintDir"
    exit 1
}

if (Test-Path -Path $ProjectDir) {
    Write-Host "[x] Project folder already exists: $ProjectDir"
    Write-Host "    Pick a different slug or remove the existing folder."
    exit 1
}

# ---- helpers ----
function Write-Utf8NoBom {
    param([string]$Path, [string]$Content)
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

# ---- scaffold ----
Write-Host "-> Creating $ProjectDir"
$folders = @(
    'brand_assets',
    'reference',
    'fonts',
    'directions\previews',
    'directions\_archive',
    'design-system\pages',
    'css',
    'js',
    'assets\img'
)
foreach ($f in $folders) {
    New-Item -ItemType Directory -Force -Path (Join-Path $ProjectDir $f) | Out-Null
}
# Keep assets/img/ in git even when empty
Set-Content -Path (Join-Path $ProjectDir 'assets\img\.gitkeep') -Value '' -Encoding utf8

Write-Host "-> Copying blueprint files"
Copy-Item (Join-Path $BlueprintDir 'CLAUDE.md')             (Join-Path $ProjectDir 'CLAUDE.md')
Copy-Item (Join-Path $BlueprintDir 'INSPIRATION.md')        (Join-Path $ProjectDir 'INSPIRATION.md')
Copy-Item (Join-Path $BlueprintDir 'INTAKE.template.md')    (Join-Path $ProjectDir 'INTAKE.md')
Copy-Item (Join-Path $BlueprintDir 'DIRECTION.template.md') (Join-Path $ProjectDir 'directions\_template.md')
Copy-Item (Join-Path $BlueprintDir 'DESIGN.md')             (Join-Path $ProjectDir 'DESIGN.md.template')

# Optional helpers if present
foreach ($helper in @('serve.mjs', 'screenshot.mjs', 'fetch-photos.mjs', 'generate-favicon.mjs', 'pexels-config.json')) {
    $src = Join-Path $BlueprintDir $helper
    if (Test-Path -PathType Leaf -Path $src) {
        Copy-Item $src (Join-Path $ProjectDir $helper)
    }
}

# .env.example for Pexels API key (real .env stays gitignored)
Write-Utf8NoBom -Path (Join-Path $ProjectDir '.env.example') -Content @'
# Copy to .env and fill in. Or set globally via OS env vars (preferred).
# Get key: https://www.pexels.com/api/
PEXELS_API_KEY=
'@

# Replace placeholder in INTAKE.md (string .Replace, no regex escaping needed).
# Note we read with ReadAllText to keep file as-is, write with our UTF-8 no-BOM helper.
$intakePath = Join-Path $ProjectDir 'INTAKE.md'
$intake = [System.IO.File]::ReadAllText($intakePath).Replace('[CLIENT_NAME]', $Name)
Write-Utf8NoBom -Path $intakePath -Content $intake

# package.json
$packageJson = @"
{
  "name": "$Slug-site",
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
"@
Write-Utf8NoBom -Path (Join-Path $ProjectDir 'package.json') -Content $packageJson

# Junction to blueprint's shared node_modules (no Developer Mode required)
$sharedDepsOk = $false
$blueprintNodeModules = Join-Path $BlueprintDir 'node_modules'
if (Test-Path -PathType Container -Path (Join-Path $blueprintNodeModules 'playwright')) {
    New-Item -ItemType Junction `
        -Path   (Join-Path $ProjectDir 'node_modules') `
        -Target $blueprintNodeModules | Out-Null
    $sharedDepsOk = $true
    Write-Host "-> Linked shared node_modules from blueprint (junction)"
} else {
    Write-Host "!  Blueprint has no node_modules yet -- see 'one-time setup' below"
}

# Starter EXTERNAL_ASSETS.md (output uses em dash -- it's UTF-8 no-BOM, Node/MD readers handle it fine)
$externalAssets = @"
# EXTERNAL_ASSETS.md -- $Name

Every third-party request the production site makes. DSGVO accountability.

| URL / domain | Purpose | Justification | DSGVO note |
|---|---|---|---|
| (none yet) | | | |

**Rule:** if it's not on this list, it doesn't load.
"@
Write-Utf8NoBom -Path (Join-Path $ProjectDir 'EXTERNAL_ASSETS.md') -Content $externalAssets

# Starter index.html (placeholder, will be replaced in Phase 3)
$indexHtml = @"
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$Name -- placeholder</title>
</head>
<body>
  <p>Phase 0 / 1 / 2 not yet complete. See CLAUDE.md.</p>
</body>
</html>
"@
Write-Utf8NoBom -Path (Join-Path $ProjectDir 'index.html') -Content $indexHtml

# .gitignore (literal -- no interpolation)
$gitignore = @'
.DS_Store
node_modules
node_modules/
.cache/
.parcel-cache/
screenshots/
*.log
.env
.env.local
'@
Write-Utf8NoBom -Path (Join-Path $ProjectDir '.gitignore') -Content $gitignore

# ---- git (best-effort) ----
Write-Host "-> Initializing git"
Push-Location $ProjectDir
try {
    $gitAvailable = $null -ne (Get-Command git -ErrorAction SilentlyContinue)
    if (-not $gitAvailable) {
        Write-Host "   (git not found on PATH -- skipping repo init)"
    } else {
        & git init -q
        if ($LASTEXITCODE -ne 0) { Write-Host "   (git init failed -- non-fatal)" }

        & git add -A
        # commit may fail if user.email/user.name aren't configured -- that's fine
        & git commit -q -m "Initial scaffold from jacob-blueprint"
        if ($LASTEXITCODE -ne 0) {
            Write-Host "   (skipped initial commit -- set git config user.email and run 'git commit' manually)"
        }
    }
} finally {
    Pop-Location
}

# ---- next steps ----
Write-Host ""
Write-Host "[ok] Project scaffolded: $ProjectDir"
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. cd `"$ProjectDir`""
Write-Host "  2. Drop client material into:"
Write-Host "       reference/      (screenshots of old site, audit docs)"
Write-Host "       brand_assets/   (logo, photography, brand docs -- if client has them)"
Write-Host "       fonts/          (woff2 files when known)"
Write-Host "  3. code .            # opens in VS Code"
Write-Host "  4. Start Claude Code session in this folder."
Write-Host "  5. Say: `"new client, let's start`" -- Claude Code will run Phase 0."
Write-Host ""
Write-Host "Phase-3 build tooling (already scaffolded):"
Write-Host "  npm run favicon          # generate favicon.svg from DESIGN.md tokens"
Write-Host "  npm run fetch:photos     # download Pexels photos per pexels-config.json (needs `$env:PEXELS_API_KEY)"
Write-Host ""

if ($sharedDepsOk) {
    Write-Host "Build-loop tools (ready, shared from blueprint):"
    Write-Host "  npm run serve         # http://localhost:3000"
    Write-Host "  npm run shoot:all     # screenshot all 4 breakpoints"
    Write-Host ""
} else {
    Write-Host "One-time setup (run once, all future projects share):"
    Write-Host "  cd `"$BlueprintDir`""
    Write-Host "  npm init -y"
    Write-Host "  npm install -D playwright"
    Write-Host "  npx playwright install chromium"
    Write-Host ""
    Write-Host "Then re-run jacob-init.ps1 for this project to get the junction,"
    Write-Host "or manually:"
    Write-Host "  New-Item -ItemType Junction -Path `"$ProjectDir\node_modules`" -Target `"$blueprintNodeModules`""
    Write-Host ""
}
