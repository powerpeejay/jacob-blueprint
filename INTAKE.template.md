# INTAKE.md — [CLIENT_NAME]

> Phase 0 output. Filled by Claude Code during the discovery conversation.
> Confirmed by Peter before Phase 1 (Three Directions) begins.

---

## 1. Client

- **Name:** [legal name + display name if different]
- **Business type (matrix row):** [e.g. "Café / Bakery / Bistro"]
- **Location:** [city, region]
- **Website (if exists):** [URL]
- **Languages:** [DE / DE+EN / DE+EN+other]
- **Decision-maker:** [name, role — who signs off on directions]

## 2. Audience

- **Primary:** [one sentence — who, where they come from, what brought them]
- **Secondary:** [if relevant]
- **Not the audience:** [explicit exclusion if useful]

## 3. Primary user goal

The ONE thing a visitor must be able to do when they land:

- [e.g. "Reserve a table for tonight"]

Secondary actions (nice-to-have, never compete with primary):

- [e.g. "View the menu", "Find opening hours"]

## 4. Old website analysis

> Filled if URL was provided. `web_fetch` results + screenshot review.

**Currently in use:**
- Direction (felt): [e.g. "generic Wix template, mid-2010s SaaS feel"]
- Color palette: [hex values found in CSS or sampled from screenshot]
- Typography: [families, weights]
- Photography style: [stock / authentic / mixed / none]
- Copy tone: [e.g. "third-person formal", "warm first-person plural"]
- Page structure: [list of pages]

**What works (preserve):**
- [bullet 1]
- [bullet 2]

**What fails (replace):**
- [bullet 1]
- [bullet 2]

**What's missing (add):**
- [bullet 1]
- [bullet 2]

## 5. Brand assets present

> Inventory of `brand_assets/` folder.

- [ ] Logo (SVG)
- [ ] Logo (raster fallback)
- [ ] Defined brand colors
- [ ] Defined typography
- [ ] Photography library
- [ ] Existing brand guidelines doc

**Photo source plan** (pick one — see DESIGN.md §10 Photography for details):

- [ ] Client liefert eigene Bilder — wieviele, welche Themen, wann?
- [ ] Photoshooting eingeplant — Photographer? Termin? Budget?
- [ ] **Pexels-Stock als Default** (DSGVO-clean self-hosted, Phase 3 `node fetch-photos.mjs`, queries aus INSPIRATION.md §6)
- [ ] Hybrid — Pexels für Hero/Content + Client-Photos für Referenzen

**Logo state:**

- [ ] Client hat fertiges Logo (SVG/PNG vorliegend in `brand_assets/`)
- [ ] Client hat altes Logo, will Update (Foto-Brief / Designer-Brief)
- [ ] Kein Logo → typografisches Wordmark als Default (siehe DESIGN.md §10 Logo)

**Favicon decision:**

- [ ] Auto-SVG aus Wordmark + Akzent (`node generate-favicon.mjs`, Default)
- [ ] Client liefert eigenes Asset
- [ ] Canva-Craft post-Sign (Upgrade-Path via Canva → realfavicongenerator.net)

**Gaps to flag with client:** [list]

## 6. Hard constraints

**Must keep:**
- [e.g. "the existing logo — client just rebranded six months ago"]

**Must avoid:**
- [e.g. "any reference to a former competitor brand color"]
- [e.g. "stock photography — they have a house photographer"]

**Compliance flags:**
- [e.g. "regulated industry, advertising claims need legal review"]

## 7. Scope

- **Page count:** [e.g. 5: Home, Menu, Reservierung, Über uns, Kontakt]
- **Forms:** [reservation? contact? newsletter?]
- **Integrations:** [e.g. OpenTable, Calendly, n8n webhook]
- **CMS need:** [none / static / lightweight]
- **Hosting target:** [e.g. Hetzner VPS + Cloudflare]
- **Deadline:** [date]
- **Budget context:** [optional, useful for scope cuts]

## 8. Recommended Direction (matrix)

- **Matrix row matched:** [e.g. "Café / Bakery / Bistro"]
- **Primary direction (Phase 1 → A):** [e.g. "warm-organic"]
- **Secondary (Phase 1 → B):** [e.g. "editorial"]
- **Bold candidate (Phase 1 → C):** [direction that respects the "Banned" column but pushes harder — e.g. "exaggerated-minimalism with editorial-magazine influence"]

**Reasoning (2–3 sentences):** [why these three specifically, given the client's audience and goal]

---

## Sign-off

- **Filled:** [date, by Claude Code]
- **Confirmed by Peter:** [ ] Yes — proceed to Phase 1
