# NEO menu, critic round 11

Captures: `r11_*`, `r11m2_*`, `r11m3_*`. Crops: `scratchpad\neo\critic11\`.
Positions are in physical pixels of the named capture. At 1080 that equals du; at 720 1 px = 1.5 du; at 2160 (3840×2130) 1 px ≈ 0.51 du.

## Scores

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 8 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 8 |
| 4 | Colour | 8 |
| 5 | Originality | 8 |
| 6 | Motion | 7 |
| 7 | Consistency | 8 |
| 8 | Legibility at 720p | 7 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at 2160 | 9 |
| 11 | Polish | 7 |

**Verdict: FAIL.** Motion, 720p legibility and Polish score 7.

The system is disciplined. The type pairing works, Signal appears at most twice per view, the jump motif carries from the mark to the help pane, and text at 1080 and 2160 is crisp. Three things fail it. The view change passes through an empty frame. Hovering a list row shows nothing. At 720 the play and film icons turn into blobs inside the primary buttons. Hairline-level slips make up the rest.

## Flaws, by impact

### 1. The view change passes through an empty frame (Motion, Polish)
Screens: `r11m2_p1_00..06`. Crops: `m2p1_01_full.png`, `m2p1_02_plan_flash.png`, `m2p1_join_entry_strip.png`.

| Time | Old view | New view |
|---|---|---|
| 50 ms | ~72 % (peak luminance 176 against 238 at rest) | not started |
| 100 ms | gone (list region peaks at 26, background ≈ 20) | no panels and no hint bar |
| 150 ms | gone | list text at ~68 % (peak 169); slab top at y 289–290, 8 du short of its rest at 282 |

- At 100 ms the screen shows only the top bar, the kicker, the tabs and the search pill. The arena plan is the only image.
- The 150 ms numbers fit an expo-out start at about 100 ms, so the panels start 50 ms later than the "new view starts at 50 ms" rule.
- The hint bar first appears at 200 ms (luminance 32 at 150 ms, 115 at 200 ms).
- At 60 fps this is 2–3 frames of near-black between two full screens, which reads as a blink.

**Fix:** start the panels and the hint bar at 50 ms, keeping the 25 ms stagger and the 24 du rise. The list is then about 66 % in at 100 ms, under the last 30 ms of the old view's fade. The title can keep its 100 ms start after the word.

### 2. The play and film icons collapse at 720 (720p legibility, Polish)
Screens: `r11_720_hub` (WATCH), `r11_720_demos` (PLAY DEMO and the list), `r11_720_main` (LATEST DEMO tile).
Crops: `play_icons_720.png`, `tile_icons_720_vs_1080.png`, `icons_720_misc.png`.

- **Play triangle.** At 12 px the outlined triangle becomes a 2 px vertical bar with a 3 px stub: WATCH at x 1046–1056, y 601–611; PLAY DEMO at x 1062–1072.
  - Next to the caps labels it reads as a letter: "WATCH D", "PLAY DEMO D".
  - The same glyph at 1080 (x 1560–1584, y 896–922) is a clean outline.
- **Film strip** (Demos list, x 96–110, y 238–252): the sprocket holes vanish and it becomes a grey rounded block.
- The person and arrow icons are hand-set at this size and hold up. Play and film are not hand-set.

**Fix:** hand-set play and film at 12 and 13 px.
- Play: a 1 px outline triangle 8 × 9 px with an open counter of at least 3 px, the apex on a whole pixel. Or switch to a filled triangle at 13 px and below.
- Film: a 10 × 12 frame, one 1 px hole column each side with 1 px holes on a 3 px pitch, all on whole pixels.

### 3. Hovering a Hub row shows nothing (Motion)
Screens: `r11m3_p0_00..06`. Crops: `m3p0_rowhover_strip.png`, `m3p0_pointer_rowbounds.png`.

- The pointer tip is at (576, 512).
- The rows are y 421–465 (selected), 467–511 and 513–557, so the tip lies on the 2 du seam at y 512.
- Over 240 ms neither neighbouring row changes:
  - the wash at x 800 stays (21, 18, 31), where the selected row's 7 % wash is (39, 36, 49);
  - the rail columns x 126–133 stay at or below (24, 21, 34), with no Bone 30 % preview.
- Either the seam is a dead zone, or row hover is not drawn. Either way, a pointer crossing the list blinks out between rows.

**Fix:** hit-test rows on the full 46 du pitch (row box from its top − 1 to top + 45 du), so every pointer y belongs to a row. Check that the 3.5 % wash and the 2 du Bone 30 % rail appear within 120 ms.

### 4. Seam inside the Hub team cards at 1080 (Polish, Consistency)
Screens: `r11_1080_hub` (RED/BLUE), `r11m3_p0_00` (VESPER/QUILL).
Crops: `hub_card_topedge_1080.png`, `hub_card_seam_y390_1080.png`, `hub_lockup_red_blue_1080.png`, `hub_lockup_vesper_quill_1080.png`.

- The 1 du top edge is at y 380, but a second full-width 1 px line runs at y 390, 10 du under the top. It spans both cards:

  | Card | Seam row y 390 | Rows above and below |
  |---|---|---|
  | RED | (65, 35, 44) | (48, 29, 40) |
  | BLUE | (37, 45, 77) | (31, 35, 61) |
  | VESPER | (69, 48, 43) | (50, 36, 40) |

- It does not appear at 720 (single edge at y 254), 1610 (y 370), 2560×1080 (y 381) or 2160. The cause is a sub-pixel overlap where the corner band meets the body fill when the card's top lands on a fractional row.

**Fix:** snap the card's top to a whole pixel before building it, and start the body at exactly top + radius (whole px), so the bands meet without overlap. Alternatively, draw the lit gradient once and cut the corners with the corner discs.

### 5. Help-pane end labels sit off their markers (Spacing, Consistency)
Screens: `r11_1080_settings0`, `r11_1080_settings2`. Crops: `settings0_helppane_range_1080.png`, `settings2_helppane_toggle_1080.png`.

| Label | Label centre x | Marker centre x | Offset |
|---|---|---|---|
| "30" (slider) | 1298 | 1314.5 (launch ring) | 16.5 du left |
| "120" (slider) | 1764 | 1751.5 (spark) | 12.5 du right |
| "100" (default tick) | 1654.5 | 1655 (tick) | centred |
| "OFF" (toggle) | 1303.5 | 1318 (ring) | 14.5 du left |
| "ON" (toggle) | 1767 | 1751.5 (spark) | 15.5 du right |

The end labels hug the content edges while the markers are inset by their radius, so the end labels sit between markers rather than under them, unlike the middle one.

**Fix:** centre every label on its marker (x 1314 and 1752 at 1080). Clamp to the 1291/1776 edges only when the label would cross them; none of these four would.

### 6. The Hub MATCH column gap changes with size, and MODE outweighs the row at 720 (Spacing, Hierarchy)
Screens: `r11_1080_hub`, `r11_2160_hub`, `r11_219_hub`, `r11_720_hub`. Crops: `1080_hub_mode_col.png`, `720_hub_list.png`.

| Capture | WIPEOUT ink, x | MATCH starts, x | Gap |
|---|---|---|---|
| 1080 | 342–408 | 452 | 44 du |
| 2560×1080 | 662–728 | 772 | 44 du |
| 2160 | 701–834 px | 919 px | 43 du |
| 720 | 228–289 px | 306 px | 25 du |

- The column is placed from the 720 width; the rule is "24 du after the widest mode as drawn".
- At 720 the MODE text grows to 12 px: its cap height is about 13.5 du against 9 du at 1080. It becomes the boldest element of the row, louder than WHEN and nearly level with MATCH.

**Fix:**
- Compute MATCH x from the drawn width at the current scale: 342 + 66 + 24 = 432 du at 1080.
- At 720, draw MODE in Smoke rather than Ash, so the 12 px floor does not promote it.

### 7. The primary button's sheen arrives late (Motion)
Screens: `r11m2_p1_04..12`. Crops: `m2p1_join_entry_strip.png`, `m3p1_watch_strip.png`.

- JOIN's wipe begins about 190 ms after Enter (a sliver at 200 ms), is about 95 % across at 300 ms and complete at 350 ms.
- There is no sheen at 450 ms. The sheen crosses only at 500–550 ms, about 170 ms after the button settled.
- The rule is that the sheen crosses as the wipe ends. As drawn it is a second, detached beat, and it fires after the eye has moved to the list.
- The hover sheen (`m3p1_watch_strip.png`, 160–280 ms) is well timed. Only the entry pairing is off.

**Fix:** launch the entry sheen at wipe end (≈ 330 ms), 180 ms across, finished by ≈ 510 ms.

### 8. On Main, the idle destinations are the dimmest text on screen (Hierarchy)
Screen: `r11_1080_main`. Crops: `main_nav_levels_1080.png`, `main_desc_slot_1080.png`.

| Element | Peak colour |
|---|---|
| Focused SERVERS | (242, 237, 230) |
| Description | (224, 216, 209) |
| ABOUT stop | (180, 174, 192) |
| Indices ("01") | (162, 157, 175) |
| Idle PLAY / DEMOS / HUB / SETTINGS / QUIT | (134, 130, 146) |

- The five primary choices are the darkest text on the screen and read as disabled.
- The tertiary ABOUT stop outshines them by 46 levels.
- The 13 du indices outshine the words they number.

**Fix:**
- Draw ABOUT at the idle words' level.
- Drop the indices to Smoke (≈ 138), so no small label is brighter than an idle 48 du word.
- Optionally lift the idle words to Ash 80 % (≈ 148). Focus still reads clearly at 242.

### 9. The header jump's ring sits on the tab rule (Spacing)
Screens: `r11_1080_play0`, `r11_1080_servers0` and every tabbed data screen. Crop: `play0_numeral_ring_rule_1080.png`.

- The launch ring spans y 238–249 and the tab rule is at y 251: 1 px apart.
- The landing cross (x 1410–1439, y 238–251) touches the rule.
- At this distance the ring looks like it slipped onto the line, not like it was placed.

**Fix:** raise the jump's floor so the ring and cross end 8 du above the rule (bottom at y 243 or above, the apex adjusted to keep y 104). Or centre the ring on the rule so it is threaded on purpose.

### 10. Plan debris in the channel under the tabs (Polish)
Screens: `r11_1080_servers0`, `play0`, `hub`, `settings0`, `about`, `demos` (the same positions on each).
Crops: `servers0_header_band_1080.png`, `servers0_header_band_1080_x3bright.png`.

- Between the tab rule (y 251) and the slab tops (y 282) the plan leaves:
  - a dotted cluster at x 940–1020, y 253–272;
  - a tick at (663, 258);
  - a vertical stroke at x 980, y 253–260.
- On Servers there is also a faint room label near (990, 242).
- Each is about 10 levels over the ground: faint, but it is the only texture in an otherwise clean 31 du channel, and it repeats identically on every view.
- The art direction keeps the trace below y 274 here. These marks sit 2–21 du above that.

**Fix:** extend the plan's mask on data screens to cover y 226 down to the slab top (282), as a ramp ending at 226 and solid below it, so the channel under the tabs is clean.

### 11. About: the hop row is unanchored and the mouse note floats (Spacing)
Screen: `r11_1080_about`. Crops: `about_arc_slab_1080.png`, `about_keys_block_1080.png`.

- **Hop row.** THE ARC's hops span x 543–1714. That is 109 du after the text block (which ends at 434) and 62 du short of the content edge (1776). The row neither centres in the free span (centre 1105 against the row's 1128.5) nor ends on the edge.
- **Mouse note.** "The mouse works everywhere." (y 555–568, x 360) sits on the ↑ key's line, directly above ENTER/ESC/TAB, and reads as their heading.

**Fix:**
- Start the row 48 du after the text (x 482) and end it on 1776, or centre it in 458–1776.
- Set the mouse note on the keycap row, vertically centred on the caps (y 624), 32 du after TAB (x 694).
