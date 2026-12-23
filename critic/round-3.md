# NEO menu: critic round 3

**Verdict: FAIL** (Motion 6; Typography, Hierarchy, Spacing, Consistency, Legibility at 720p and Polish 7)

Judged on the r3 captures: 13 screens at 1080p and 720p, five at 2160p (the files are 3840x2130),
four screens each at 21:9, 4:3 and 16:10, the main-to-servers motion run (r3m2) and the hub hover
run (r3m3). Pixel values were measured on crops in `critic3\`.

| Criterion | Score | Note |
|---|---|---|
| Typography | 7 | NeoArc is a real voice and the three faces pair well. The name separator draws as a capital I, word spaces collapse at 720p, and sibling blocks use mixed value styles. |
| Hierarchy | 7 | Titles, headers and the main nav read at once. The detail panels lose it: an empty map banner, a weak match lockup, repeated demo data. |
| Spacing and grid | 7 | Margins and columns hold on every aspect ratio. Panel heights jump between tabs, keycaps leave a ragged right edge, and swatches scatter at 21:9. |
| Colour | 8 | Signal is kept to its two jobs, ping colours do real work, and the aurora is tasteful. The dark mid-field stays slightly flat. |
| Originality | 8 | No ties to any shipped game. The arc motif, the arena plan and the outline numerals are its own. The data screens lean on stock dark-dashboard conventions. |
| Motion | 6 | Good ideas (the ring travels the arc, the title wipes in, the sheen) undercut by a long double-exposure view change, a primary hover that darkens, and a row hover that grows into the selected state. |
| Consistency | 7 | Focus is invisible on Servers > BROWSE but shown everywhere else. Panel heights, tile styles and detail-grid styles differ between siblings. |
| Legibility 720p | 7 | Clamped sizes hold, but "LoopbackArena" (word space lost) and the 10 px Smoke mono kickers are at the edge. |
| Legibility 1080p | 8 | Clean. The pipe that reads as I is the main misread. |
| Legibility 2160p | 9 | 1:1 atlases pay off: every glyph, keycap and icon is crisp. |
| Polish | 7 | Most single frames are close to shippable. Transitions, hover states and empty states are not yet. |

## Flaws, by impact

### 1. The view change is a long double exposure (Motion, Polish)
**Screens:** r3m2_p1_01 to _08 (main to Servers, 1080p).
**What is wrong:** The old view barely leaves before the new one arrives. Brightness of the old SERVERS nav word, measured against its idle value: 97 % in frame 01, 75 % in 02, 30 % in 03. By frame 02 the new list is already drawn under it. In frames 02 and 03 two dense layouts share the screen: nav words lie over server rows, the search pill sits on the SERVERS ONLINE tile, and the hero and his ring ghost through the detail panel and JOIN. JOIN passes through a muddy olive (`#596925` in 03, `#9ABA36` in 04) because Signal is alpha-blended over near-black. Assuming the stated 0.25 s spacing, JOIN and the hint bar settle only at frames 07–08 (about 1.8 s). The art direction's target is 600 ms, and best-in-class front-ends switch in 250–400 ms.
**Fix:** Start the exit at t = 0 with no hold: quad-in to 0 over 160–200 ms while drifting 16 du. Keep the incoming panels at 0 until the outgoing alpha is below 0.15, then rise with expo-out over 300 ms and a 30 ms stagger. Fade or clip the 3D hero and ring with their view; never draw them under the next view's panels. Reveal JOIN with a clip wipe, or fade its fill from Slab to Signal, so no olive mid-state shows. Everything, hint bar included, settled within 600 ms.

### 2. Hover states go the wrong way (Motion, Consistency)
**Screens:** r3m3_p1_00 to _08 (WATCH hover), r3m3_p0_00 to _06 (row hover), Hub at 1080p.
**What is wrong:** On hover the WATCH button lifts 3 px, but its fill drops from `#C6F23E` to about `#B5DF38` (8 % darker), and the band below it does not change, so the "glow grows" is not there. The primary action looks pressed or disabled exactly when the cursor invites it. The row hover wash keeps climbing until it equals the selected row: hovered row RGB (35,32,45), selected row (35,33,45) in p0_06. Hovered and selected rows then differ only by the 3 du rail.
**Fix:** Hover the primary by brightening it (a white overlay of about 10 %, or `#D4FF55`), keeping the 2 du lift, and growing a soft Signal glow under it (24 du blur, 0 → 35 % over 120 ms). Cap row hover at 3.5 % so it never reaches the 7 % selection. Optionally lift the hovered row's text from Ash to Bone.

### 3. Servers > BROWSE lands with no visible focus (Consistency, Hierarchy)
**Screens:** r3_1080_servers0, r3_720_servers0, r3_2160_servers0, r3m2_p1_14.
**What is wrong:** After entering Servers, the selected row's rail is Bone, the tab underline is Bone, and the search pill shows no Signal edge or caret. Nothing on screen says where the keyboard is. On PLAYERS, Demos and Hub the same list shows a Signal rail on entry, so this screen breaks the menu's own rule.
**Fix:** Land focus on the list with the Signal rail, as on Demos and Hub. If focus starts in the search pill instead, draw its 2 du Signal edge and caret.

### 4. The map banner is an empty box (Hierarchy, Polish)
**Screens:** Servers BROWSE and PLAYERS at every resolution, for example r3_2160_servers0 (detail slab, y 280–470 at 2160).
**What is wrong:** The banner is the only picture in the most important panel of the menu, yet it shows the word MAP, "dm3", two or three hairlines and stray plan annotations ("T+0.47", a lone circle). It reads as a placeholder or a failed texture, not as a map.
**Fix:** Give the banner a real image. Either draw the map's own plan crop at 30–40 % with 2 du Bone lines under a left-to-right fade mask, set "dm3" in NeoArc 40 with the map's full title in Small under it, and strip all plan labels from the crop; or drop the banner and give its 100 du to the roster.

### 5. Glyph and spacing faults in names (Typography, Legibility)
**Screens:** all Servers captures ("Loopback Arena I Duel"); r3_720_servers0 detail title ("LoopbackArena I 4on4 #1").
**What is wrong:** The separator in server names draws as a cap-height bar sitting on the baseline, which reads as a capital I. If the hostname character is `|`, the atlas is drawing the wrong shape. At 720p the Manrope 750 heading loses its word space after pen snapping: "Loopback" and "Arena" sit about 1–2 px apart, while the word gaps in the same string are clearly wider at 1080p and 2160p.
**Fix:** Draw `|` as the font's full ascender-to-descender bar with 0.2 em side bearings, or show it as a spaced "·" in names. When snapping pens, round space advances up, never down, with a floor of 0.25 em (at least 4 px at 720p).

### 6. Main screen: tiles and description slot are inconsistent (Typography, Polish)
**Screens:** r3_1080_main and r3_2160_main (tiles); r3_1080_main0quit (the SERVERS ONLINE tile after the query); r3m2_p0_00 (PLAY focused).
**What is wrong:** The three sibling tiles use three value styles: Ash Manrope 18 ("Open Servers to look for games"), Bone Manrope 600 18 ("fps5.mvd"), and Bone Manrope 750 24 ("Player"). The first tile switches to a NeoArc numeral ("18 ON 8 SERVERS") once the masters answer. A tile headed SERVERS ONLINE whose body is an instruction is filler. With PLAY focused, the description slot by the launch point is blank (measured empty in p0_00). It fills only after the first focus move.
**Fix:** Use one tile anatomy for all three: kicker, value (Manrope 750 20, Bone), Small line (Ash). Keep SERVERS ONLINE in its numeral layout in every state: "—" with "Not checked · → to look" until data arrives, or query the masters when the menu opens. Draw PLAY's description on the first frame.

### 7. Demos detail: mixed value styles and repeated data (Hierarchy, Consistency)
**Screens:** r3_1080_demos, r3_720_demos.
**What is wrong:** In one 2×2 grid, SIZE and RECORDED values are Manrope 750 about 20 du, while FORMAT and DATE values are Manrope 600 about 15 du. The Hub's equivalent grid uses one style. FILE repeats the title verbatim, and RECORDED ("11 days ago") repeats DATE ("9 Dec 2026, 22:45"). About 150 du of dead space sits between FILE and PLAY DEMO.
**Fix:** One value style for every field (the Hub's). Merge RECORDED and DATE into one field ("9 Dec 2026, 22:45 · 11 days ago"), and drop FILE or show the full path. Spend the freed space on useful data: map, players and duration if the header has them, or a taller library timeline.

### 8. Empty and short states are left as dead boxes (Spacing, Polish)
**Screens:** r3_1080_servers2 and r3_720_servers2 (FILTERS), r3_1080_about, r3_1080_play1 and r3_720_play1 (LOAD).
**What is wrong:** On FILTERS both slabs stop at y 747, while BROWSE and PLAYERS reach y 965. Switching tabs makes the slabs jump in height and leaves a 220 du void, against the art direction's "all content panels reach the bottom margin". About's lower slab stops at 923. LOAD with no saves says so in one line, then still shows 12 "Empty" slabs and focuses slot 05 with a Signal border, inviting Enter on nothing. On NEW GAME the cards' middle third (y 470–650) is empty above faint dotted arcs.
**Fix:** Keep every slab at full height. Use FILTERS' right pane for a live "hidden by these filters" list under SHOWING. LOAD with no saves: one empty-state slab (icon, the line, a secondary "NEW GAME" button) taking focus; or dim the slots to 40 % and make them unfocusable. Skill cards: scale the arc up so its apex sits about 48 du under the description, and lift the arc dots from Ash to Bone at 35 % on the focused card.

### 9. The Hub's match lockup is under-scaled (Hierarchy, Spacing)
**Screens:** r3_1080_hub, r3_2160_hub, r3_43_hub, r3_219_hub.
**What is wrong:** The lockup is the panel's headline, yet each side gets a 40×4 du colour tick and a NeoArc name about 32 du. That is smaller in visual weight than the six-field metadata grid below. "Scores hidden" sits in a gap of about 90 du, so the lockup will change shape when S reveals the scores. Two chips are both labelled ALL (mode and time). At 4:3 the mode and time chip groups nearly touch (CTF to 24H is about 30 px) and read as one row.
**Fix:** Give each side a block: a 6 du bar as wide as its name, a 10 % side-colour wash behind each half, and names at NeoArc 40–48. Reserve score slots under the names (mono "–" at score size) so revealing them only swaps the glyphs. Rename the time chip "ANY TIME". Below 1500 du of list width, wrap the time chips to their own row.

### 10. Control rows do not share a right edge; swatches scatter at 21:9 (Spacing)
**Screens:** r3_1080_settings2, r3_2160_settings2, r3_219_settings3, r3_1080_settings3.
**What is wrong:** Sliders, values and toggles end at x 1199 (1080p), but keycap pairs are centred on "or" at about x 1040. Their right edges land anywhere from 1087 to 1162, so the value column is ragged. At 21:9 the 14 swatches are justified across the widened column on an 82 px pitch for 32 px chips, so the palette reads as scattered dots. In AS OTHERS SEE YOU a lone "–" floats mid-row with no label.
**Fix:** Right-align each keycap pair to the value column's edge, with "or" between the pair. Put swatches on a fixed pitch (32 + 12 du), left-aligned at every aspect ratio, with the colour name immediately right of the row. Replace the "–" with "NO TEAM" in Smoke, or remove it.

## Keep

- **NeoArc Display**: the nav, the titles and the card numerals are confident, distinctive and pin-sharp at every size; at 2160p the 1:1 atlases look excellent.
- **The main screen's arc**: the nav on the rising branch, the Signal ring travelling the arc between dots, and the left-to-right Bone fill on focus are a real signature (r3m2_p0_01).
- **Signal discipline**: one focus mark and one primary action per view; lime on violet-black reads instantly and never shouts.
- **Server table craft**: mono numerals, player counts aligned on the slash, capacity bars, three-bar ping in Tide, Amber and Ember, and the roster grouped by team with totals.
- **Settings help pane**: the value drawn out (large numeral, range with a default tick, OFF/ON segment) with the default and the cvar as a footer.
- **Player page**: two-tone swatches with a Bone ring and Void gap, and a live preview on the ring.
- **Small craft**: the clip-wipe title entrance, the outline view numeral, the single sheen on the primary button, and consistent keycap hints on every screen.
- **Aspect ratios**: 21:9, 4:3 and 16:10 keep their margins and composition. Only the items above (Hub chips at 4:3, swatches at 21:9) need care.
