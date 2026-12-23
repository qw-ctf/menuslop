# NEO menu — critic round 7

Judged from the r7 captures only, against the brief and `ART_DIRECTION.md` (v2).
Crops are in `C:\Users\dsven\AppData\Local\Temp\claude\s\744873496657\scratchpad\neo\critic7\`
(named below by file name). Coordinates are in the capture's own pixels; 1080 unless stated.

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 9 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 7 |
| 4 | Colour | 9 |
| 5 | Originality | 9 |
| 6 | Motion | 8 |
| 7 | Consistency | 7 |
| 8 | Legibility at 720p | 8 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at the large size | 9 |
| 11 | Polish | 8 |

**Verdict: FAIL** (Spacing and grid 7, Consistency 7).

This is a confident, coherent system and close to the bar. It fails on details that the art
direction itself rules on: one chip shape, one jump-arc shape, a shared column line, even stacking.
Measured slips like these keep the work from reading as finished.

## Flaws, by impact

### 1. Hub match lockup: VS is jammed between the cards
- Screens: r7_1080_hub, r7m3_p0_06 (VESPER vs QUILL), r7_720_hub, r7_43_hub, r7_219_hub.
- Crops: hub_lockup.png, hub_lockup_vesper.png, 720_hub_detail.png.
- Wrong: the two cards are 8 px apart (x 1529 → 1537). The ~40 px VS pill overlaps both cards and
  reads as a hole punched through them. VESPER ends at x 1503, about 10 px from the pill. The pill is
  centred on the card (y 462), but the names' optical centre is y 443, so VS hangs 19 px low between
  the name and the score dash. This lockup is the Hub's centrepiece.
- Fix: open the gutter to 32 du and set VS inside it, centred on the names' cap-height line. Cap
  names at 72 % of the card width, so a six-letter name keeps 24 du clear of the gutter. Or drop VS
  under the lockup, between the two score slots.

### 2. Demos library histogram reads as broken
- Screens: r7_1080_demos, r7_720_demos. Crop: demos_hist.png.
- Wrong: the bars float about 8 px above the axis (bar bottoms y 632, axis y 640). The art
  direction asks for marks standing on the axis. Bar fill is L≈53 on a panel of L≈29, about
  1.5:1. The gathered "Before Dec 2025" bin is 154 px tall and squashes every other bin into a 2–6 px
  pill. The selected demo's bin, the one fact the chart exists to show, is a 6×10 px Bone pill in the
  bottom-right corner. The detail slab's largest object carries almost no information.
- Fix: stand the bars on the axis and scale height by square root, with a 4 du minimum for any
  non-empty bin. Draw idle bars in Ash 45 % (at least 3:1). Light this demo's bin in full Bone with
  a mono `THIS DEMO` label over it. Cap the gathered first bin and mark the cut with a break.

### 3. The jump arc changes shape with the aspect ratio
- Screens: r7_43_play0, r7_1080_play0, r7_219_play0; also the main arc on r7_43_main and
  r7_219_main. Crop: arcs_by_aspect.png (4:3 top, 16:9 middle, 21:9 bottom).
- Wrong: the rise follows card height and the run follows card width. EASY's height-to-width ratio
  goes from 0.62 at 4:3 to 0.34 at 16:9 and 0.23 at 21:9. NIGHTMARE goes from 1.56 to 0.85 to
  0.58. At 21:9 every jump is a flat hump; at 4:3 NIGHTMARE is a spike. The main arc drifts the same
  way (0.89 / 0.72 / 0.52). Yet the menu's About slab tells the player the arc has one proportion.
  The motif is the menu's identity, and its physics should not depend on the monitor.
- Fix: give each jump a fixed aspect, fitted by height and centred in its card, and turn spare
  width into margin. Clamp the main arc to within ±15 % of its 16:9 ratio.

### 4. The colour chip comes in four shapes
- Screens: r7_1080_servers1 / servers0 roster (10×16), main top bar (12×20), main YOU tile
  (16×46), settings3 AS OTHERS SEE YOU (28×28 square with a frag digit). Crop: chips_four_shapes.png.
- Wrong: the art direction says "one shape everywhere, a 10×16 two-tone bar". The numbered
  square also quotes the game's own scoreboard frag box, the one spot where the menu borrows the
  game's look.
- Fix: use one bar on a fixed ladder (10×16 in rows and chips, 14×22 in tiles). In the scoreboard
  row, put the frags in mono beside the bar.

### 5. About: uneven typeface stack and an off-centre lit hop
- Screens: r7_1080_about (r7_720_about). Crops: about_typefaces.png, about_arc.png.
- Wrong: the gap from NeoArc's licence line to the Manrope heading is 52 px (y 431 → 483). From
  Manrope's licence to the JetBrains heading it is 23 px (557 → 580). The entries sit on fixed slots
  rather than stacking by content. The closing note ("The licences are in fonts/…", y 667) is 14 px
  under JetBrains' licence at body leading, so it reads as part of that credit. THE ARC has eight
  hops, so it has no middle hop: the lit one starts at the row's centre (x 1130) and sits half a hop
  right.
- Fix: stack the entries with one 24 du gap. Set the note after 24 du and a hairline, or move it
  into the left card. Use 7 or 9 hops so the lit hop is truly centred.

### 6. The detail slabs' second column sits on two different lines
- Screens: r7_1080_servers0 / servers1 vs demos vs hub. Crop: detail_column_split.png (magenta line
  at x 1533).
- Wrong: on Servers, PLAYERS starts at x 1588. On Demos and Hub, FORMAT and MAP start at 1533, the
  slab's content mid-line. Flip between views and the second column jumps 55 px.
- Fix: put Servers' PLAYERS (label and NeoArc value) on x 1533.

### 7. Hub list: a dead band between MAP and SCORE
- Screens: r7_1080_hub, r7_219_hub, r7_1610_hub. Crops: hub_dead_band_1080.png,
  hub_dead_band_219.png.
- Wrong: MAP values end near x 980 and the SCORE dashes sit at 1190–1203, leaving about 210 px of
  nothing on every row. At 21:9 the gap is about 570 px (MAP ends near 1044, SCORE at 1617). Extra
  width goes into the hole, not into MATCH, and the eye loses the row before reaching the score
  (the thing S reveals).
- Fix: let MATCH flex. Pin MAP in a fixed column just left of SCORE, so the right block holds
  map and score together.

### 8. The primary button moves against the menu's motion language
- Frames: r7m3_p1_00–08 (hover on WATCH), r7m2_p1_03 (view entry). Crops: m3p1_watch.png,
  m3p1_05_sheen.png, m2p1_03_joinwipe.png.
- Wrong:
  - The sheen is a "\" band, top-left to bottom-right, about 65° from vertical. In r7m3_p1_05 it
    runs from x 1391 at y 884 to x 1480 at y 926. Every other moving edge (nav fill, title wipe)
    leans 12° forward with the type ("/").
  - The light under the hovered button is effectively missing: +7 green levels over about 6 px
    (x 1400, y 932–938, frame 08 vs 00), against the ~24 du the art direction specifies. Hover
    reads as a colour change plus a 3 px lift. Those two are clean, but the "grows a light" beat
    never lands.
  - On view entry (0.15 s), the JOIN block is about 90 % wiped in at full Signal while its slab's
    text is still at 45 % (heading L 115 of 238). Its wipe front is a hard vertical cut with square
    corners, unlike the title's leaning, feathered wipe. A lime brick pops before its panel exists.
- Fix:
  - Run the sheen parallel to the type: 12° from vertical, "/", 18–24 du wide.
  - Either make the light real (12–16 % lime, additive, 20 du falloff, 4 du from the bottom edge)
    or drop it from the spec.
  - Clip the button wipe with the same 12° feathered mask, and start it once its slab is at
    least 80 % in.

### 9. A seam on the title wipe's leading edge
- Frame: r7m2_p1_02. Crop: m2p1_02_titlewipe.png.
- Wrong: the feather steps in 2 px bands (123/123, 85/84, 47/47) instead of a ramp. On rows
  158–166 a 1 px column at L 200 sits against the glyph body's L 160 (x 329), a bright stripe from
  overlapping clip slices. It lasts about one frame, but it is the first thing the eye catches on
  every view entry.
- Fix: draw the feather as non-overlapping 1 px slices, or as one alpha-ramped sub-picture.

### 10. The view-entry jump trace cannot be seen on data screens
- Frames: r7m2_p1_06–14.
- Wrong: the trace that "draws itself across the plan each time a view opens" is masked above
  y 274 and runs under 92–94 % slabs below y 282. From frame 12 to frame 14 the only changes are
  6 levels or fewer, in the 24 du gutter and the header strip. The motif's signature motion is
  effectively off on six of the seven views.
- Fix: route the entry trace through the visible band right of the title (y 200–274, x 700–1400,
  clear of the outline numeral) at 16 % while it draws, settling to 10 %.

### 11. The sort arrow overhangs its column on Servers
- Screens: r7_1080_servers0 (also 720, 2160) vs r7_1080_demos. Crop: sort_arrow_overhang.png.
- Wrong: "PING ▲" ends at x 1215 while the ping values end at 1201, 14 px into the slab padding.
  On Demos, "RECORDED ▼" ends at 1202, on its values' edge.
- Fix: right-align the label and arrow to the values' edge, as Demos does.

### 12. Controls: "or" belongs to neither key
- Screens: r7_1080_settings2, r7_720_settings2. Crop: keycaps.png.
- Wrong: "or" sits 4–10 px after the first key and 63–110 px before the second ("W or ↑": "or"
  ends at x 1068, ↑ starts at 1171). The pair reads as two columns with a stray word between them.
  The "or" baseline also sits 1 px above the keycap labels.
- Fix: keep the fixed slots, but left-align the second key in its slot 12 du after "or", and
  centre "or" on the keycap labels' x-height.

### 13. Focused secondary buttons get a double ring
- Screens: r7_1080_play1 (NEW GAME), r7_1080_main0quit (STAY). Crop: play1_btn.png.
- Wrong: a 2 du Signal ring, a dark gap, then the button's own Bone hairline at about 60 %. Two
  concentric outlines, lime and white. Every other focus state (skill card, TEAM field) is a
  single 2 du Signal edge.
- Fix: while the Signal ring is on, drop the hairline, or put the Signal edge in its place.

### 14. The help pane's read-out outranks the page
- Screen: r7_1080_settings0. Crop: settings_value_vs_title.png.
- Wrong: VALUE "120" is NeoArc at 37 px cap height, the same as the SETTINGS title (36 px). With
  the slider under it, the right pane pulls harder than the focused row.
- Fix: step the read-out to NeoArc 36, the size of the MAP and PLAYERS values on Servers.

### 15. 720p specifics
- Screens: r7_720_hub, r7_720_main. Crops: 720_hub_rows.png, 720_main_nav.png.
- Wrong: MODE (small Manrope 750 caps, grown to the 12 px floor) now weighs the same as the MATCH
  text, so the row loses its one emphasis. The "02" index crowds the larger Signal marker: about
  4 px of gap at 720 vs 9 px at 1080.
- Fix: set MODE in mono like WHEN and MAP; mono's 11 px floor keeps it under MATCH. Space each
  nav index from the marker's ring, not from the idle dot.

### 16. The mark does not read at top-bar size
- Every screen. Crops: 1080_topbar_left.png, k4_topbar_left.png.
- Wrong: at about 30 px the hoop is a narrow upright loop and the arc a hook. Next to "QUAKEWORLD"
  it reads as a second Q (or a stethoscope), not "an arc through a hoop".
- Fix: lay the hoop flat (about a 3:1 ellipse, like the landing marker), lengthen the arc's run,
  and draw the launch dot at 1.5× the stroke.

### 17. Small items
- r7_1080_play1: the empty-state arc has a launch ⊙ but no landing + (the skill cards have both).
  Its ground line also runs through the button's centre line.
- r7_1610_main: the description breaks as "…players. Join / or watch." Prefer the sentence break,
  as at 4:3.
- One datum, two faces: "Cobalt 13" is Manrope 750 in the main callout and mono on Settings > Player.
- r7_1080_servers1: the selected roster row's wash extends 11 px past the content edge, while
  list rows extend 16 px.

## Keep
- The jump arc as the one idea, used everywhere: nav words stepping along the rising branch with
  the traversed dots lit, the skill-card jump family with the spark at the focused apex, the
  player-preview arc landing on the ring, the About hop diagram.
- Palette discipline: Signal only on focus and the primary action (two objects per view at most,
  measured), ping colours that mean something, and aurora atmosphere that never sits under text.
- The type system: sheared NeoArc for display, Manrope for UI and JetBrains Mono for data. Text is
  pixel-snapped and crisp at 720, 1080 and 4K, and player counts align on the slash.
- One data-screen template across six views: kicker, title, mono statistic on the baseline, outline
  numeral, tab underline, search pill on the tab line, slabs from y 282 to 965, hint bar.
- Motion that respects the clock:
  - The nav fill's leaning, feathered edge. The marker travels the arc and settles by 0.2 s.
  - The description slot never stacks two texts.
  - On view change, the old view is under 1 % by 0.10 s (the drifted ghost measures 0.9 %),
    panels settle by about 0.30 s and the numeral by about 0.55 s, and the toast waits.
  - Row hover is exactly to spec: 3.5 % wash and a Bone 30 % rail in 120 ms, out in about 180 ms.
  - WATCH lifts 3 px and brightens to #D2FC56, and the sheen waits until the hover settles.
- Lists that scroll show the next row at 35 % under the padding (PLAYERS, Demos, Controls).
- The Settings help pane draws each value out: an OFF/ON switch, a slider with ends and a default
  tick, and the default and cvar pinned to the bottom.
- The Quit modal dims the page to about 89 % Void. QUIT keeps its Ember edge and icon; STAY is the
  default.
- An empty tile says so in Ash ("Not checked yet / Enter to look"), never with a bare dash.
- The Hub's time chips wrap to their own row at 4:3, as specified.
