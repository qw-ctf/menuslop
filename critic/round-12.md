# Critic round 12

Captures: `r12_*` (1080, 720, 2160 = 3840x2130, 21:9, 4:3, 16:10) and the motion sets
`r12m2_p0`, `r12m2_p1`, `r12m3_p0`, `r12m3_p1`. Every crop cited below is in
`C:\Users\dsven\AppData\Local\Temp\claude\s\744873496657\scratchpad\neo\critic12\`.
Positions are 1080p pixels (= du) unless marked otherwise.

## Scores

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 8 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 7 |
| 4 | Colour | 8 |
| 5 | Originality | 8 |
| 6 | Motion | 8 |
| 7 | Consistency | 8 |
| 8 | Legibility at 720p | 8 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at 2160 | 9 |
| 11 | Polish | 7 |

**Verdict: FAIL** (Spacing and grid 7, Polish 7).

The system is coherent and well made. The arc as the main screen's layout, the
skill-card jump family and the help-pane range jump are original. Type is crisp
1:1 at every size, and Signal is rationed. What keeps it from shipping is a set of
small, measurable defects: grid breaks on the Hub and in the Settings help pane, a
lockup that changes type size between its two halves, a header numeral that
reads as a slashed zero, and an entry transition that shows the unmasked plan for
150 ms.

## Flaws, by impact

### 1. Hub lockup: the two names are set at different sizes, and "vs" is lowercase
Screens: `r12m3_p0_06` (VESPER vs QUILL) and `r12_1080_hub`. Crops:
`hub_lockup_vesper_quill.png`, `hub_lockup.png`.
- In `r12m3_p0_06`, VESPER's caps are 21 px tall (y 437–457) and QUILL's are 33 px
  (y 427–459). The two halves of one lockup sit at two different sizes, so it looks
  unbalanced and unfinished. The skill cards already follow the right rule: one
  shared size.
- The gutter word is set lowercase "vs" in NeoArc with a 16 px x-height
  (1517–1550, 436–451). The direction asks for VS in NeoArc 20, Bone 60 %.
- Fix: set both names at one size, the largest step of 40/34/30/24 at which both
  fit 80 % of their cards (here VESPER's step, about 30 du). Set VS in caps,
  NeoArc 20, Bone 60 %, centred in the 48 du gutter on the names' cap-height
  midline.

### 2. Hub chip toolbar sits at 24 du padding, not 32
Screens: `r12_1080_hub`, `r12_720_hub`, `r12_219_hub`, `r12_1610_hub`. Crops:
`hub_chips_left_edge_x3.png`, `hub_chips_right_edge_x3.png`,
`k720_hub_chips_left_x3.png`.
- The slab edge is at x 112 and 1234. The ALL chip's outline starts at x 136 and
  the ANY TIME chip's ends at x 1210. The rule under the chips, the WHEN head and
  the row text start at 144, and the SCORE head and dashes end at 1201. The
  toolbar overhangs the text column by 8 du on both sides, so the slab's strongest
  vertical edge breaks right under its first row. The vertical metrics are correct:
  chips at y 313–347, rule at y 364 (16 du under), heads 24 du under the rule.
- Fix: inset both chip groups to the 32 du padding. The left group starts at
  x 144 and the right group ends at x 1202, flush with the rule and the columns.
  At 4:3, where the time chips wrap, end that row at x 1202 too.

### 3. Settings help pane: the range jump crowds the pinned footer
Screens: `r12_1080_settings0`, `r12_1080_settings2`, `r12_720_settings2`,
`r12_720_settings0`. Crops: `set0_help_jump.png`, `set2_help_jump.png`,
`k720_help_jump.png`.
- settings0: there are 87 du of empty space between the value read-out (bottom
  y 579) and the apex (y 666). The end labels (bottom y 856) sit only 29 du above
  DEFAULT 100 (top y 885).
- settings2: the gap above the jump is 109 du (switch bottom 565, apex 674), and
  the gap below its labels is 21 du (OFF/ON bottom 864, DEFAULT OFF top 885).
- At 720 the gap below the labels is 13 px (20 du), so the "OFF" axis label sits
  directly over "DEFAULT OFF" and reads as one stacked list: OFF / DEFAULT OFF /
  m_pitch.
- Fix: keep at least 48 du between the end labels and the footer's first line.
  Raise the floor 32 du (settings2: floor 835 to 803), or cap the jump at 128 du
  instead of 160 when the pane is shorter than 690 du. Either way the jump
  centres between the read-out and the footer, with about 77 du above and 53 du
  below.

### 4. The header numeral reads as a slashed zero on every data screen
Screens: all data screens (`r12_1080_play0`, `servers*`, `demos`, `hub`,
`settings*`, `about`; also at 2160). Crops: `srv0_numeral.png`,
`play0_numeral.png`, `hub_numeral.png`, `k2160_play_numeral.png`.
- Every numeral starts with "0". The view's jump is a 2 du Bone 18 % stroke, 3x
  the numeral's 6 % outline. It rises from the ring at (1072, 236) to the apex at
  (1250, 103) and cuts the 0 diagonally through its counter, entering at about
  (1098, 210) and leaving at (1235, 105). The result is an "Ø", the null sign, in
  the middle of every header. The dotted fall then runs through the second digit,
  so the band holds four overlapping hairline systems: outline, stroke, beads and
  ring/cross.
- Fix: draw the rising branch as beads, like the fall, and keep only the last
  48 du before the apex solid, so it reads as a trajectory rather than a slash.
  Knock the numeral's outline out 4 du either side of each crossing so the jump
  passes in front cleanly. Alternatively, launch the ring 48 du left of the 0's
  left extent at Bone 10 %.

### 5. View entry shows the unmasked plan and traces for 150 ms, then they pop out
Screens: `r12m2_p1_02` to `_05` (100–250 ms after Enter), clean from `_06`
(300 ms). Crops: `m2p1_header_plan_frames_x2.5.png`,
`plan_label_r12m2_p1_04_x3.png` (against `plan_label_r12m2_p1_00_x3.png` and
`plan_label_r12_1080_servers0_x3.png`), `gutter_trace_p1_03_x2.5.png` (against
`gutter_trace_p1_14_x2.5.png`).
- While the title wipes in, the following show:
  - plan walls at x 920 and 980 through the header band (y 90–290);
  - a room label "H204" with its square at (988, 241);
  - a dotted trace at (930–1030, 250–262), above the 274 limit and over the tab
    rule;
  - in the 24 du gutter between the slabs, a plan cross and ring at
    (1240–1252, 725–765).

  The label region differs from the settled frame by up to 36 levels at 200 ms.
  At 300 ms it all vanishes in one frame. The direction requires the header to be
  clean above y 226 and the gutters to be free of plan, and the new view's first
  frames break both rules.
- Fix: apply the header-band and slab-gutter masks to the plan and the entry trace
  from the data view's first frame (50 ms). Cross-fade the main plan into the data
  plan under that mask, and start the entry trace's clip below y 274.

### 6. The detail slabs have no display-scale moment
Screens: `r12_1080_servers0`, `r12_1080_demos`, `r12_1080_hub`. Crops:
`srv0_detail_top.png`, `hub_detail_grid.png`.
- Apart from the 6 % numeral, the art on the data screens lives in the background
  at 6–10 %. The detail slabs are kicker / Manrope 26 / mono rows / NeoArc 36. The
  servers detail has 8 small mono kickers, and the hub detail has 7 (SELECTED
  MATCH, 4ON4 · DM3, WHEN … DEMO ID). Next to the main screen, these views read as
  a well-made dashboard rather than "very artsy".
- Fix: give each detail slab one band at display scale: the selected map's name
  (Servers, Hub) or the demo's map (Demos) in NeoArc 64, in a 152 du band at the
  top of the slab. Draw the view's own jump across the band (Bone 14 %, ring under
  the first letter's foot, cross 32 du inside the slab's right edge). Move the
  kicker rows under it.

### 7. The quit modal's hop is flat
Screens: `r12_1080_main0quit`, `r12_720_main0quit`. Crops: `quit_hop.png`,
`quit_modal.png`.
- The ring is at (744, 451) and the cross at (1224, 451), with the apex at
  y ≈ 417: a 34 du rise over a 480 du run (0.07). Every other jump in the system
  rises 0.34–0.85 of its run (skill cards, help pane, About row). This one reads
  as a sagging dotted rule, so the menu's one motif loses its shape exactly where
  the user leaves.
- Fix: raise the modal's top padding from 48 to 80 du. Use a hop with a 160 du run
  (cross 160 du right of the ring, ending over "LEAVE") and an apex 56 du above
  the kicker line (0.35, EASY's proportion).

### 8. The quit backdrop dims to about 80 %, not 90 %
Screen: `r12_1080_main0quit`. Crop: `quit_backdrop_nav.png`.
- The SERVERS nav word peaks at (242, 237, 230) on main and (51, 47, 59) behind
  the modal: 21 % left. With the specified 90 % Void wash it would be about
  (31, 30, 31). Behind the modal, the whole nav column, the tiles ("18 players on
  8 servers") and the hint bar stay readable and compete with a 640 du modal.
- Fix: dim the backdrop to 90 % Void as specified.

### 9. The primary button's hover light is a narrow spot, not a lift light
Screens: `r12m3_p1_00` to `_08`. Crops: `m3p1_watch_hover_frames.png`,
`watch_light_p1_08_x3bright.png`.
- The lift (3 du, y 883 to 880), the brightening (#C6F23E to #D3FD56) and the sheen
  all work. The added light, though, peaks at G 68 (base 18) just under the edge.
  Its full width at half maximum is about 122 du of the 485 du WATCH button (25 %),
  and it is back to the base level by about 14 du below the button. It reads as a
  glint under the cursor.
- Fix: as specified, make the light 70 % of the button's width (340 du on WATCH),
  24 du deep, with its peak near 28 % about 4 du under the edge, centred on the
  button rather than the pointer.

### 10. A hidden score looks like a loading bar
Screens: `r12_1080_hub`, `r12_720_hub`, `r12_43_hub`. Crops: `hub_lockup.png`,
`k43_hub_lockup_tall.png`.
- The "en dash" in each card's score slot is drawn as a 22×5 px rounded grey bar
  (1389–1411, 505–510, rgb 74, 68, 80). Under a 40 du name it reads as a progress
  bar or an empty slider, not as "hidden".
- Fix: put a 24 du eye-off line icon (Ash 45 %) in the score slot, centred on the
  slot's 40 du line, and keep the single "Scores hidden. Press S" line under the
  lockup.

### 11. The ← MAIN back link sits 6 du below the kicker line
Screens: every data screen at every size. Crop:
`hdr_kicker_vs_main_baselines_x4.png`.
- The kicker caps (MULTIPLAYER, CAMPAIGN, …) run y 118–127 with the baseline at
  127. The MAIN caps run y 123–133 with the baseline at 133. Of the two top-corner
  labels, neither shares a top, a centre or a baseline with the other (720:
  kicker 77–84, MAIN 80–88).
- Fix: put MAIN's baseline on the kicker's baseline (y 127; move it up 6 du).

### 12. The list-end fall starts at an arbitrary x
Screens: `r12_1080_servers0`, `r12_1080_settings0`. Crops:
`srv0_listend_ring.png`, `set0_listend_ring.png`.
- On Servers the ring sits at (800, 723), 43 du inside the MAP column (x 757); on
  Settings it sits at (805, 728), 30 du left of the slider column (x 835). The x
  comes from the run = 2 × drop rule, so the ornament anchors to nothing in the
  list above it.
- Fix: anchor the ring to the nearest column edge (Servers x 757, Settings x 835).
  Let the run-to-drop ratio flex between 1.8 and 2.2; on Servers, a run of 446
  over a drop of 204 is 2.19.

### 13. Load empty state: the copy runs to within 20 du of the arc
Screen: `r12_1080_play1`. Crops: `play1_arc_text_left.png`,
`play1_arc_text_right.png`, `play1_group.png`.
- "Saves appear here. Save from the SAVE tab during a single player game." spans
  x 651–1268 at y 645–660. The arc's beads at that height are at x ≈ 630 and
  x ≈ 1290, so the line is fenced in with about 21 du either side.
- Fix: widen the arc's floor by 60 du each side (ring at x 480, cross at x 1440,
  keeping the apex height) so the copy clears the beads by at least 48 du.

### 14. 4:3 Play: a 124 du gap under the tab rule detaches the header
Screen: `r12_43_play0`. Crop: `k43_play_gap_under_tabs.png`.
- The tab rule is at y 201 px and the cards start at about y 300 px. At du 0.8
  that is 124 du, against 29 du on every other data screen (rule 252, content 281).
  The cards and START are centred in the page, so on tall screens the header
  floats away from its content.
- Fix: keep the cards at the shared content start (y 281). Give the spare height
  to the cards' jump-family area, then to the space under START, so the header
  keeps its 29 du relation.

### 15. 4:3 Hub: tall lockup cards are 70 % empty
Screen: `r12_43_hub`. Crop: `k43_hub_lockup_tall.png`.
- The cards stretch to about 284 du (y 305–532 px). Their content (bar, name,
  score slot) is an 84 du group in the middle, so two tall tinted panes hold three
  small marks.
- Fix: size the cards to their content plus 40 du top and bottom (about 170 du).
  Give the spare height to the space under "Scores hidden", or to WHEN … DEMO ID.

### 16. Main screen: the Ember glow behind the description is rust, not ember
Screen: `r12_1080_main`. Crop: `main_ember_glow.png`.
- At (300, 1000) it reads rgb (39, 17, 17), hue 0°, and at (40, 900) rgb
  (26, 13, 14), hue 355°. That is a dull dried-blood brown under the Bone
  description. The data screens get this right (hue 340–345°, e.g. play0
  (57, 21, 31)).
- Fix: on main as well, give the Ember orb's dim end the data screens' warm
  magenta, hue about 340°, about rgb (45, 17, 28) at (300, 1000).
