# MasterWebsiteProject — Jacob Digital Website Blueprint

Source of truth for all Jacob Digital client website builds. Individual client projects scaffold from here.

---

## Files in this folder

| File | Purpose |
|---|---|
| `CLAUDE.md` | Workflow rules — Claude Code reads this at session start in every project |
| `INSPIRATION.md` | Curated reference catalog (Phase 1 mood refs, Phase 3 patterns) |
| `INTAKE.template.md` | Phase 0 discovery brief template |
| `DIRECTION.template.md` | Phase 1 direction spec (used 3× per project — A/B/C) |
| `DESIGN.md` | Phase 2 visual system template (Google Stitch format) |
| `serve.mjs` | Zero-dependency static dev server |
| `screenshot.mjs` | Multi-viewport Playwright capture |
| `fetch-photos.mjs` | Build-time Pexels fetcher → `assets/img/` (DSGVO-clean self-host) |
| `generate-favicon.mjs` | Auto-SVG favicon from DESIGN.md tokens (+ optional `.ico`/`apple-touch-icon` via `sharp`) |
| `pexels-config.json` | Per-project query config (template, filled in Phase 3) |
| `jacob-init.sh` | Project scaffolding script (Bash / Git Bash / WSL) |
| `jacob-init.ps1` | Project scaffolding script (Windows PowerShell, native) |

---

## The 4-phase workflow this blueprint enforces

```
Phase 0  Discovery        →  INTAKE.md          [GATE: confirm brief]
Phase 1  Three Directions →  directions/A,B,C   [GATE: pick A | B | C]
Phase 2  Expand winner    →  DESIGN.md          [GATE: confirm system]
Phase 3  Build            →  the actual site    [Lighthouse + checklist]
```

Each gate is a hard stop. No code before Phase 3.

---

## One-time setup (Windows)

**Install Playwright once, shared across all client projects:**

```powershell
cd $env:USERPROFILE\Desktop\MasterWebsiteProject
npm init -y
npm install -D --save-exact playwright
npx playwright install chromium
```

`--save-exact` pins Playwright to a single version in `package.json` (no caret). Reason: this `node_modules` is junctioned into every client project, so a silent minor bump would change rendering across all of them at once — and Playwright's browser binary needs a matching `npx playwright install` after every upgrade. Better to upgrade deliberately.

**Bumping Playwright (every 3–6 months, or when you need a new feature):**

```powershell
cd $env:USERPROFILE\Desktop\MasterWebsiteProject
npm install -D --save-exact playwright@latest
npx playwright install chromium
```

The chromium binary (~300 MB) caches at `%USERPROFILE%\AppData\Local\ms-playwright\` — once per machine, not per project. Each scaffolded client project links into this shared `node_modules` (junction on PowerShell, symlink on Bash) so installs aren't duplicated.

**No Developer Mode needed** if you use `jacob-init.ps1` — it uses junctions, which Windows allows for directories without elevated permissions. Symlinks (Bash path) still need Developer Mode on Windows.

**Optional: install `sharp` für vollen Favicon-Fallback-Set (.ico + apple-touch-icon.png):**

```powershell
cd $env:USERPROFILE\Desktop\MasterWebsiteProject
npm install -D --save-exact sharp
```

Ohne `sharp` produziert `generate-favicon.mjs` nur `favicon.svg` (88% Browser-Coverage — ausreichend für moderne Audiences). Mit `sharp` zusätzlich `favicon.ico` (32×32) + `apple-touch-icon.png` (180×180) für iOS Safari + Legacy-Browser → 99% Coverage.

---

## Pexels API setup (one-time per machine)

Photos werden zur Build-Zeit von Pexels gezogen und self-hosted in `assets/img/` (DSGVO-clean, analog zu Self-Hosted Fonts per CLAUDE.md §10).

1. **Account + Key besorgen:** https://www.pexels.com/api/ → "Get Started" → Email-Verifizierung → API-Key sofort sichtbar im Dashboard.

2. **Globale Env-Var setzen** (one-time, gilt für alle Client-Projekte):

   **PowerShell** (User-scope, persistent):
   ```powershell
   [Environment]::SetEnvironmentVariable("PEXELS_API_KEY", "<dein-key>", "User")
   ```
   Neue Terminals lesen die Variable danach automatisch.

   **Git Bash / WSL:**
   ```bash
   echo 'export PEXELS_API_KEY=<dein-key>' >> ~/.bashrc
   source ~/.bashrc
   ```

3. **Verifizieren:**
   ```powershell
   echo $env:PEXELS_API_KEY    # PowerShell
   echo $PEXELS_API_KEY        # Bash
   ```

4. **Per-Client-Workflow Phase 3:** in jedem Client-Folder `pexels-config.json` mit Queries aus `INSPIRATION.md §6` füllen, dann `npm run fetch:photos` (alias für `node fetch-photos.mjs`). Photos landen lokal, Attribution kommt automatisch in `EXTERNAL_ASSETS.md`.

Alternative: per-Projekt `.env` Datei mit `PEXELS_API_KEY=...` (gitignored). Globale Env ist aber weniger Reibung.

---

## Per-client workflow

**Windows PowerShell (native):**

```powershell
& $env:USERPROFILE\Desktop\MasterWebsiteProject\jacob-init.ps1 cafe-jacob "Chez Jacob"
cd $env:USERPROFILE\Desktop\cafe-jacob
code .
```

If PowerShell blocks the script with an execution-policy error, run once:
`Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`

**Git Bash / WSL / macOS / Linux:**

```bash
bash ~/Desktop/MasterWebsiteProject/jacob-init.sh cafe-jacob "Chez Jacob"
cd ~/Desktop/cafe-jacob
code .
```

Both scripts self-locate the blueprint from their own directory, so cloning the folder elsewhere just works. Override with `$env:JACOB_BLUEPRINT_DIR` (PS) or `JACOB_BLUEPRINT_DIR=…` (Bash) if you need to.

Then in Claude Code, say:

> *new client, let's start*

Claude Code reads `CLAUDE.md` and runs Phase 0 → Phase 3 with the gates.

---

## Resume prompt — paste this when starting Claude Code in this folder

> I'm working on the Jacob Digital website blueprint. This folder is the master / source of truth — individual client projects scaffold from here. Read `README.md`, `CLAUDE.md`, and `INSPIRATION.md` first. We may refine these files based on lessons from real projects, port `jacob-init.sh` to PowerShell, or seed `INSPIRATION.md §3 Personal Vault` with my saved references. Don't generate client work in this folder — this is the blueprint, not a project.

---

## Open TODOs

- [ ] **Seed Personal Vault:** add 5–10 reference sites to `INSPIRATION.md §3` from past Jacob Digital projects
- [ ] **End-to-end validation:** run one full cycle (Phase 0 → 3) on a real client to surface workflow gaps
- [ ] **Optional:** Lighthouse-CI runner that consumes `serve.mjs` + Playwright, outputs a markdown report for client handoff

---

## Origin

Designed in conversation with Claude (Opus 4.7) on 2026-04-26. Foundations:

- Anthropic's `frontend-design` skill (intentional aesthetic direction, distinctive type)
- `VoltAgent/awesome-design-md` (Google Stitch DESIGN.md format)
- `nextlevelbuilder/ui-ux-pro-max-skill` (industry-direction matching, pre-delivery checklist patterns)
- DACH-specific DSGVO and SEO defaults
