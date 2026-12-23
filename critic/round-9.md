# NEO menu, critic round 9

Captures: r9_* and r9m2_* / r9m3_* in `scratchpad\neo\shots\`. Crops cited below are in
`scratchpad\neo\critic9\`. Positions are physical pixels of the named capture; fixes are in
du (1 du = 1 px at 1080p; 1 px at 720p = 1.5 du). The "2160" captures are 3840x2130
(du = 1.972), not 3840x2160.

## Scores

| # | Criterion | Score | Why, in one line |
|---|---|---|---|
| 1 | Typography | 8 | Strong trio and a real display cut, crisp 1:1 atlases; the modal has no rhythm and mono caps do too many jobs |
| 2 | Hierarchy | 8 | Title, tabs, content and the one accent read at once; rules line poses as a kicker, VS whispers, voids flatten the right panes |
| 3 | Spacing and grid | 7 | 8 du grid holds, but tangencies, a ragged keycap column, an off-centre empty state and 720p collisions |
| 4 | Colour | 8 | Disciplined Signal use, good aurora; Hub side washes go to brown and slate |
| 5 | Originality | 7 | The arc motif is a real idea on Main, Play and About; the data screens are a well-made generic dark dashboard |
| 6 | Motion | 7 | Staging and timing are right; every leaning wipe stairs with a dark seam, hover light is invisible, the word is on screen twice |
| 7 | Consistency | 8 | Headers, slabs, rows and hints are one system; a filled play glyph, mixed dot shapes, mixed right edges |
| 8 | Legibility at 720 | 7 | Contrast is fine everywhere (5.1 to 12.7:1), but grown text collides in three places and 12 px icons mush |
| 9 | Legibility at 1080 | 9 | Nothing to report |
| 10 | Legibility at 2160 | 9 | Crisp; one 1 px hairline among 2 px ones |
| 11 | Polish | 7 | Wipe seams, dot shapes, tangencies and a stalled busy icon add up |

**Verdict: FAIL** (Spacing and grid, Originality, Motion, Legibility at 720 and Polish are under 8).

## Flaws, by impact

### 1. Every leaning-edge wipe renders as a staircase with a 1 px dark seam
Screens: every view entry (title wipe), every primary button entry (JOIN, WATCH, START,
PLAY DEMO), nav focus fill.
Crops: `m_p1_join_wipe_edge_x8.png`, `m_p1_join_03-14.png`, `m_p1_02_title_wipe_edge_x8.png`,
`m_p0_01_navfill_edge_x8.png`.
- r9m2_p1_04 (JOIN wipe): at y 892-900 the solid lime ends at x 1320, x 1322 is background
  (21,18,31), and the ramp starts again at x 1324 (179,219,59) and 1326 (120,143,48). The
  edge steps in bands about 12 px tall, so the 12° lean reads as four stairs on a 52 px button.
  Visible for three frames (04-06).
- r9m2_p1_02 (title "SERVE…"): solid to x 329 at y 160-164, dark column at x 330, ramp at
  331-332; at y 176-180 the ramp is broken into every other pixel.
- r9m2_p0_01 (SERVERS fill): the same banded edge over the final "S".

Fix: start the first ramp slice on the solid part's last column (no 1 px gap). Step the lean
per physical row (1 px rows, offset = row × tan 12°, rounded), not in bands. Alternatively,
draw one pre-rendered 6 du feathered 12° edge mask at the wipe front, with drawsubpic,
at every scale.

### 2. The data screens lose the art: structural voids and a generic dashboard feel
Screens: settings0, settings2, servers0, hub, about. Crop: `1080_settings0_voids_half.png`.
- settings0: the last row (Reduce menu motion) ends at y ≈ 714. The list slab runs to 965,
  so 251 du (37 % of the slab) is empty. In the help pane, the slider labels end at y 660
  and DEFAULT starts at 885: a 225 du void. On settings2 the help pane's void runs from
  566 to 885 (319 du).
- servers0: the last row ends at y 711 (254 du empty); About's THE MENU slab is empty from
  550 to 722.
- Slabs cover 56 % of the canvas, so the aurora, plan and traces (the art) show only in the
  margins. The motif appears on these screens as a 6 % outline numeral and a 48 du trace
  band. Lime on violet-black with hairline slabs and pills is a familiar look. These
  screens read as a good dark web app, not "very artsy".

Fix:
- Help pane: grow the drawn value into the void. For sliders, draw the range as a 1 du
  dotted arc 160 du tall from min (launch ring) to max (landing cross), with the value as
  the spark on it and the default as a tick. For toggles, draw a one-hop arc whose landing
  lights when ON.
- Every list slab whose rows end more than 96 du above its bottom: close the list with a
  1 du dotted end-arc (Smoke 35 %) from the last row's rail (x 128) to the slab's
  bottom-right inner corner. It draws on with the entry trace (900 ms).
- Settings VIDEO and AUDIO: put a 2-row "preview" slab (screen-size frame, gamma ramp)
  under the rows, at 32 du padding, instead of leaving 251 du of slab.

### 3. At 720p, text grown to the 12 px minimum collides with fixed positions
Screens: hub, about, servers0 (720). Crops: `720_hub_table_x2.png`, `720_about_arc_labels_x4.png`,
`720_servers0_ping_arrow_x10.png`, `1080_servers0_ping_arrow_x8.png`.
- Hub: "WIPEOUT" spans x 228-289 and "dawn" starts at x 301, an 11 px (16 du) gap. At 1080
  the gap is 43 du.
- About, THE ARC: "LAUNCH" spans x 701-744 and "LANDING" 758-809, a 13 px (20 du) gap, so
  they read as one phrase. At 1080 the gap is 81 du. The hops shrink from 133 du to 92 du
  (13 hops instead of 9) while the labels grow.
- Servers: "PING" ends at x 790 and ▲ starts at 794, a 3 px gap. That is the same as the
  tracked letter gaps, so the arrow reads as a fifth letter. At 1080 the gap is 7 px.

Fix:
- Lay out columns from measured, grown label widths: MATCH x = MODE x + widest MODE label
  (physical px after growth, in du) + 24 du.
- About: choose the hop count so that hop width ≥ widest end label + 32 du at the drawn
  size (9 hops at 720 too).
- Sort-arrow gap: max(8 du, 6 px).

### 4. Play skill cards: the lower 60 % is faint stipple that knots at the ends
Screens: play0 (all sizes). Crops: `1080_play0_card_arcs_x2.png`, `1080_play0_card_normal_1to1.png`.
- Copy ends at y ≈ 462, the arc baseline is at 815 and the card ends at 870. That 350 du
  holds the family's dots at lum 48 on 21 (≈ 11 %) mid-card. At launch and landing all four
  families share end points and their dots pile up: 88 lit px in x 870-915, y 740-812,
  against 37 in an equal box mid-arc, peaking at 86. The only firm mark is the card's own
  2 du stroke; its dotted fall is as faint as the family. The three unfocused cards are about
  70 % near-black.

Fix:
- Leave out the other arcs' dots within 40 du of launch and landing.
- Draw the family as one 1 du dotted line at Bone 14 % with a 10 du pitch.
- Draw the card's own fall at Bone 45 %, so its arc reads end to end.
- Add a mono 13 Smoke read-out 12 du above the own apex (e.g. "APEX 0.34") to give the
  empty field a reason.

### 5. Hub lockup: muddy side washes, a whispered VS, empty card bottoms
Screens: hub (all sizes), r9m3. Crops: `1080_hub_lockup_1to1.png`, `1080_hub_lockup_vesper_quill_1to1.png`,
`720_hub_lockup_x3.png`.
- Card fills: RED (40,26,37), hue 313°, L 13 %, reads brown; BLUE (29,31,53). VESPER
  (40,29,35) and QUILL (29,36,41) read as grey-brown and slate. The bars are clean
  (222,95,85 / 101,140,240) but the fields under them are dull.
- VS is mono caps 9 px tall (x 1526-1541, y 438-446) between names with 30 px caps (RED:
  y 428-457). It does not hold the gutter.
- With scores hidden, each card's lower 40 % holds only a 36×4 du dash.

Fix:
- Wash: side colour at 14 % with a vertical falloff to 4 % over the card height, plus a
  1 du side-colour 35 % top edge, so the colour reads as light, not paint.
- VS: NeoArc 20, Bone 60 %, centred in the 32 du gutter on the names' line.
- Hidden score: a NeoArc 40 en dash at Ash 25 % in the score slot, so the slot keeps a
  score's scale.

### 6. View change shows the chosen word twice
Screens: r9m2_p1 frames 01-03. Crops: `m_p1_02_two_words_1to1.png`, `m_p1_marker_00-03.png`.
- At 100 ms (frame 02), the outgoing nav "SERVERS" (x 358-638, y 370-415) is still at 60 %
  (peak 141, against 236 at rest). The incoming title wipes in at full Bone at x 112-330,
  y 155-197. The two words are 220 du apart and the eye ping-pongs between them for three
  frames; nothing ties one to the other.

Fix: let the chosen word go first. Hold 40 ms, fade 60 ms, gone by 100 ms. Start the title
wipe at 100 ms instead of 50 ms. As the word fades, drift it 16 du up-left (toward where
the title lands), not straight left, so the motion points at the hand-off.

### 7. Servers detail: the rules line poses as a second kicker, and it is in the wrong place
Screens: servers0, servers1 (all sizes). Crops: `1080_servers0_rules_roster_x2.png`, `720_servers_detail_x2.png`.
- "TIMELIMIT 20 · QW" (mono caps, Ash, y 530-541) sits 23 px above "ROSTER" (mono caps,
  Smoke, y 564-573), between rules at 510 and 594. That is two tracked-caps lines stacked,
  and the first reads as a heading with nothing under it. At 720 the gap is 13 px. The
  design's order is name, address, rules line, then MAP/PLAYERS between rules. The capture
  puts the rules line after MAP/PLAYERS.

Fix: move the rules line 8 du under the address (y ≈ 404), in Manrope 600 Small 15 Ash,
sentence case ("Timelimit 20 · QW"). Under the second rule, ROSTER follows directly, 24 du
down.

### 8. Quit modal: one 24 du gap between everything, so nothing groups
Screens: main0quit (1080, 720). Crops: `1080_quit_modal_1to1.png`, `720_quit_modal_x2.png`.
- 1080: box y 399-678; kicker caps 447-458, title 482-513, body 538-555, buttons 579-630.
  Gaps are 24 / 25 / 24, with 48 padding top and bottom. The body floats between title and
  buttons instead of belonging to the title. 720 has the same proportions (22 / 25 / 25 du).

Fix: kicker→title 12 du, title→body 12 du, body→buttons 40 du; keep the 48 du padding.
Optional: one faint hop (1 du dotted, Bone 8 %) behind the title, launching at the kicker,
to bring the motif into the modal.

### 9. Search pill sits on the tab hairline
Screens: servers0/1/2 (all sizes). Crop: `1080_servers0_search_hairline_x2.png`.
- 1080: the pill spans y 210-249 and the tab hairline at y 251 runs under it (x 112-1808).
  The 1 px gap reads as a doubled bottom edge.
- 2160: the pill bottom is at 490-491 and the hairline at 494, and the hairline is 1 px
  while slab edges are 2-3 px.

Fix: end the hairline 24 du before the search column (x 1424 at 1080), and draw it at 1 du
(2 px at 2160) like every other hairline.

### 10. Controls: four right edges in one column
Screens: settings2 (all sizes). Crop: `1080_settings2_keycaps_x2.png`.
- 1080: slider values and toggles end at x 1199. The second keycaps end at 1124 (W/↑, S/↓,
  ,/A, ./D), 1164 (Pad RT, Pad LT) and 1199 (Wheel down). The pairs float mid-row against a
  column that is otherwise flush right.

Fix: right-align each pair as a group. The second key ends at the value column's edge,
`or` sits 12 du left of the second key, and the first key 12 du left of `or`. A flush value
edge outranks a fixed `or` axis.

### 11. Primary hover light is invisible
Screens: r9m3_p1 (WATCH). Crop: `m3_p1_watch_hover_00-08.png`.
- The button lifts 3 px (top 883→880) and its centre brightens from (198,242,62) to
  (211,253,87). Under it, the "light" adds about +6 levels over y 932-942 and +1 over
  944-950, on a background of (20,18,30). At 1:1 the hover is only a colour bump until the
  sheen crosses.

Fix: under-light 24 du deep, 70 % of the button width, peaking at 28 % (additive), fading
in over 120 ms. Where light is not additive, use the 1 du Signal 35 % ring.

### 12. Motif dots come in four shapes
Screens: main (all sizes). Crops: `1080_main_trace_dots_x8.png`, `1080_main_apex_x6.png`.
- r9_1080_main: near the launch (x 120-160, y 790-890) the arc's dots alternate between
  4×3 px rectangles and 4×4 round dots. Near the apex (x 565-700, y 170-200) they alternate
  2×3 vertical bars and 2×2 squares. The one motif reads as a dash-dot code, not an even
  dotted line.

Fix: snap each dot's centre to whole pixels and stamp one pre-rendered anti-aliased disc
(2.5 du) per scale. Never let sub-pixel rounding stretch the dot's quad.

### 13. Main: the arc's landing is too small to finish the story
Screens: main (all sizes). Crop: `1080_main_landing_x2.png`.
- The landing mark is 62×11 px (x 1121-1182, y 918-928) inside a 770×205 du ring under a
  490 du figure. The descending branch is at lum 80 (≈ 25 %) and goes behind the hero. It
  comes back only as three isolated specks between his boots (x 1130-1140, y 840-900).
  In a still, the arc seems to end in his back.

Fix: landing mark 120×30 du (same 2.5:1 foreshortening), dots at Tide 70 %, with a 1 du
Tide 25 % inner ellipse. Draw the arc's last 60 du over the figure at Bone 45 % so the line
visibly reaches the mark.

### 14. Icon family breaks
Screens: main tiles, hub WATCH, demos PLAY DEMO (all sizes). Crops: `1080_main_tile_icons_x8.png`, `720_main_tile_icons_x10.png`.
- The LATEST DEMO icon and the WATCH / PLAY DEMO arrows are a filled ▶ (main x 1770-1780,
  y 315-327), among line icons (→, person).
- At 720 (12 px), the → is a 3 px blob with a stub head, and the person's head merges into
  the shoulders.

Fix: an outlined play triangle at 1.9 units. For the 720 rung, use hand-hinted 12 px icons:
1 px strokes on whole pixels, a 4 px head with a 1 px gap to the shoulders, and a
2 px-thick arrow head.

### 15. The busy chip does not move
Screens: r9m2_p1 frames 05-14, servers0. Crop: `m_p1_toast_03-14.png`.
- In "Asking the masters for servers", the ↻ icon stays at one angle for 450 ms. A busy
  state at rest reads as stalled.

Fix: rotate the icon 360° per 1.2 s (linear) while asking; stop it, and swap to a check,
when the masters answer.

### 16. LOAD empty state sits high
Screens: play1. Crop: `1080_play1_emptystate_half.png`.
- The slab spans y 282-965 (centre 623). The arc group spans 389-753 (centre 571), so it
  sits 52 du high: 107 du above it, 212 du below. The icon-to-button block (472-716) centres
  at 594.

Fix: centre the arc group with an optical lift of at most 16 du: arc top 425, baseline 789.

### 17. 21:9 Hub rows are too long to track
Screens: r9_219_hub. Crop: `219_hub_row_tracking_1to1.png`.
- "Vesper vs Quill" ends at x 578 and its map "dm6" starts at x 1483: 905 px of empty row
  (≈ 476 at 1080).

Fix: cap MATCH→MAP. The MAP column's right edge = min(the slab's inner right − 120 du,
the MATCH column's left + 600 du). Give the width that frees to the detail slab (the
lockup grows), or to a PLAYERS count column.

### 18. Histogram break reads as a stacked bar
Screens: demos. Crop: `1080_demos_histogram_x2.png`.
- The cut first bar (x 1313-1327, y 487-640) has a flat 2 px gap at y 545. The bar at
  x 1572 is equally tall and unbroken. The gap reads as two segments, not "taller than
  shown".

Fix: cut it with two 12°-leaning slashes, 1 du wide and 4 du apart, in the inset's fill,
24 du below the bar's top.

### 19. Swatch selection ring overshoots the column edge
Screens: settings3 (all sizes). Crops: `1080_settings3_swatch_ring_x4.png`, `2160_settings3_swatches_1to1.png`.
- 1080: the read-out "Cobalt 13" ends at x 914, the name field at 915, and the selected
  swatch's ring at 920. 2160: the ring ends at 1839, the read-out at 1832.

Fix: inset the swatch row by 4 du at both ends (ring 2 + gap 2), so the ring, not the
fill, ends on the column edge.
