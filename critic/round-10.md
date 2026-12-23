# NEO menu, critic round 10

Captures: `r10_*`, `r10m2_*`, `r10m3_*` in `scratchpad\neo\shots\`.
Crops: `C:\Users\dsven\AppData\Local\Temp\claude\s\744873496657\scratchpad\neo\critic10\`.
Units: positions are capture pixels; fixes are in du (1 du = 1 px at 1080; 720p = 0.667 px/du,
1280x960 = 0.8, 3840x2130 = 1.972).

## Scores

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 8 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 7 |
| 4 | Colour | 8 |
| 5 | Originality | 8 |
| 6 | Motion | 8 |
| 7 | Consistency | 7 |
| 8 | Legibility at 720p | 8 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at 2160 | 9 |
| 11 | Polish | 7 |

**Verdict: FAIL** (Spacing and grid 7, Consistency 7, Polish 7).

What already works: the type system is excellent and pixel-crisp at every size (c17, c18); the
main screen's arc-as-layout is a real idea; the entry choreography (wipes, staggered slabs, the
primary button coming last with its sheen) and the primary hover (3 du lift, light, one sheen)
are top-tier. The failures are spacing and rendering defects plus layouts that do not adapt
past 16:9.

## Flaws, by impact

### 1. Hub: the chip row is jammed against the slab top and sits on its rule
Screens: hub at every size (1080, 720, 2160, 4:3, 21:9). Crop: `c06_hub_chips_left.png`.
At 1080 the slab top is at y 281 and the chip tops at y 303, so the padding is **22 du**. Every
other slab uses 32. The chips end at y 337 and the rule under them is at y 339, so the pills
**rest 2 du above a hairline**. At 4:3 the wrapped time-chip row does the same (chip bottom
307 px, rule 309 px). It reads as a collision on the screen that should be the richest.
Fix: chip tops at slab top + 32 (y 313); put the rule 16 du under the chips (y 363), or drop
the rule and leave a 24 du gap; column heads 24 du under the rule. The list moves down 24 du
and still clears the bottom padding (the last row ends at y 884 against an inner bottom of 933).

### 2. Main: the composition does not adapt to 21:9 or 4:3
Screens: `r10_219_main`, `r10_43_main`. Crops: `c43_219_main_overview.png`,
`c42_43_main_crowding.png`.
At 21:9 the arc keeps its run, so the hero's ring ends at x 1735 while the tiles stay pinned to
the right margin at x 2108–2448. That leaves a **373 × 480 du dead zone** (x 1735–2108,
y 520–1000) with only plan lines in it, and the screen reads left-heavy. At 4:3 (0.8 px/du) the
hero's shoulder pad ends at x 892 px and the YOU tile starts at x 918 px, a **32 du** gap. The
PANTS callout and the ring's right end pile up under the tile column.
Fix: lay the main composition out on a stage at most 1920 du wide, centred on the screen, with
extra width going equally to the outer margins (the aurora fills them). Below 1760 du of
canvas width, draw the hero at 440 du and the ring at 650 × 174 du about the landing point, and
keep at least 64 du between the hero's silhouette box and the tile column.

### 3. Hub at 21:9: the detail slab stretches into a banner
Screen: `r10_219_hub`. Crop: `c50_219_hub_detail.png`.
The detail slab is 1070 du wide (x 1377–2447). WATCH is **1008 × 52 du**. Each lockup card is
480 du wide, and "RED" fills 103 du of it (21 %). The WHEN / MAP grid columns sit 504 du
apart. The lime bar reads as a banner ad, not a button.
Fix: cap the detail slab at 760 du and give the remaining width to the list's MATCH column,
lifting the list's 1240 du cap to 1600 on 21:9. Or keep the slab and cap its parts: lockup cards
≤ 320 du each, WATCH ≤ 560 du, second data column at +320 du.

### 4. Hub lockup: a seam line 10 du under each card's top
Screens: hub 1080 and 720; absent at 2160. Crops: `c40_hub_lockup_topedge.png`,
`c37_hub_lockup.png`.
At 1080 a full-width 1 px line sits at y 390, 10 du under the card top at y 380. The red card
measures RGB 66,36,45 against 48,29,40 around it; the blue card 39,47,79 against 31,35,61. At
720 it appears at card top + 6 px (y 260, summed 141 against 114). This is a double-drawn row
where the corner pieces meet the fill.
Fix: draw the card's top-light gradient as one span over the whole rounded rectangle. Snap the
corner height to whole physical pixels (round(radius × du)) and start the fill on the next row,
never on the same one.

### 5. Settings help pane: a stray caret and a misregistered lime cross
Screens: settings0, settings2 at 1080 and 720. Crops: `c08_settings0_helppane.png`,
`c09_settings0_tick_spark.png`, `c11_settings2_spark.png`, `c32_720_settings0_pane.png`.
(a) The default marker is a lone **1 × 12 du stroke at x 1655, y 723–735**, floating 96 du
above the axis with no label. It reads as a text caret left on screen, at 1080 and at 720
(x 1103, y 486).
(b) At the landing, the Signal cross's arms stick out **3 px either side** of the 13 px Bone
spark (spark centre 1751,827 on VIDEO and 1751,835 on CONTROLS). It reads as a misregistered
sprite. It also adds a third lime object to the view (rail + slider fill or toggle + cross).
Fix: (a) move the default to the axis as a 1 × 8 du Smoke tick hanging under the baseline at
x(default), with "100" in mono 13 Smoke 8 du under it, kept clear of the end labels by 12 du.
(b) Hide the cross while the spark sits on it. For ON, ring the spark with a 2 du Bone circle of
20 du, not lime.

### 6. Main: background traces and plan boxes fight the one arc
Screens: main 1080 and 21:9. Crops: `c49_main_traces_x2.5.png` (levels ×2.5 for visibility),
`c48_219_plan_boxes.png`, `c48b_219_plan_boxes_x3.png`.
A 10 % background trace launches at the "T+0.47" ring (760,600), peaks near (985,258) and
crosses the main arc's falling branch at about (900,390). A second one lands at (1250,760)
behind the hero's legs. The motif's one arc is no longer the only arc in its own frame. The
plan's axis-aligned rectangles read as ghost UI panels, not a floor plan. At 21:9 an edge runs
horizontally just over the hero's head (y 380) and a vertical edge grazes his shoulder (x 1440).
Fix: on the main screen, draw no background trace within 160 du of the main arc's path or
inside the ring's box grown by 48 du. Inside the hero's 600 du back-glow, fade the plan to 3 %
so no plan edge is tangent to the figure.

### 7. Play at 4:3: a dead band in every card
Screen: `r10_43_play0`. Crop: `c53_43_play_cards_void.png`.
The cards are 708 du tall and 323 du wide. The copy ends at y 364 px and NIGHTMARE's apex is at
y 570 px, so the apex sits **257 du** under the copy against the rule of 64. The other cards
have 260–300 du of nothing between text and diagram, so each card splits into two unrelated
halves.
Fix: when a card's height exceeds the content need, cap its height at copy bottom + 64 du +
family height + 32 du padding. Centre the cards-plus-START block vertically in the content area
(the "taller screens centre the composition" rule used on main).

### 8. Main: the landing mark's dots clump at the ellipse ends
Screens: main 1080 and 2160. Crops: `c03_main_landing.png`, `c38_2160_landing_ellipse.png`.
The dots are spaced by angle, not by arc length. Along the top and bottom of the 120 × 30 du
ellipse the pitch is about 8 px. At the ends (x 1092–1098 and 1207–1213, y 912–928) 4–5 dots
overlap into a solid bar, and the inner 68 × 17 ellipse does the same. This sits at the focal
point under the hero's boots, where the spark lands.
Fix: space the dots by arc length at one pitch: the outer ellipse has a perimeter of ≈ 257 du,
so 32 dots at 8 du; the inner ≈ 146 du, so 24 dots at 6 du. Snap each dot to whole pixels.

### 9. The list-end fall is a sagging underline on Hub and a long diagonal elsewhere
Screens: hub, servers0, settings0. Crops: `c51_hub_listend_fall.png`, `r10_1080_servers0`
(the fall from 152,723 to 1195,927).
On the Hub the ring at (152,873) falls to the cross at (1195,927): **54 du of drop over a
1043 du run**, a slope of 1:19. It reads as a dotted rule that has come loose, not a fall. On
Servers and Video it is 204 du over 1043 du, a faint diagonal slashing an empty slab.
Fix: give the fall one shape, run = 2 × drop, ending on the cross, with the ring under the last
row at x = cross − run (Servers: run 408 du, ring at x 787). Draw it only when the drop is at
least 120 du; otherwise leave the space empty.

### 10. Data screens carry almost no art
Screens: servers0/1/2, demos, hub, settings0/2, about. Crop: `c55_servers_numeral.png`.
The slabs cover 1696 × 684 du, 56 % of the screen. Outside them the only atmosphere is the
Ember glow at x 0–500, y 700–1080 and a Tide glow at x 1600–1920, y 0–250. The outline numeral
is +13 levels over its ground. The result is a well-made dark dashboard. The brief asked for
"really beautiful graphics, very artsy", and the motif that makes Main memorable never gets a
moment at full strength here.
Fix: give each data screen one art moment in the header's empty middle (x 700–1400,
y 96–250): the view's own jump drawn on entry (900 ms clip wipe) as a 2 du Bone 18 % stroke,
from a launch ring at the numeral's left foot to a landing cross 24 du left of the search
column, apex at y 104. Also place one Orchid orb (600 du, 35 %) centred on the slab gutter at
y 281 so the slabs' top edges are back-lit.

### 11. Form rows indent 4 du more than lists, even in one slab
Screens: servers2, settings0, settings2 against servers0/1, demos, hub. Crop:
`c07_filters_leftedge.png` (magenta x 144, cyan x 148).
Filter and setting labels start at x 148–149. List text, kickers and the "First through the
filters" rows start at x 144–145. On FILTERS both share one slab, so the left edge jogs 4 du
between the form and its preview. List-slab rules also start at x 136, while detail and player
slab rules start flush at 144 or 1291.
Fix: one rule for every row type: text 16 du right of the rail (x 144). Rules run flush with the
text column (x 144 to the values' edge) in every slab.

### 12. Main nav: the marker keeps creeping after the word has landed
Motion: `r10m2_p0_00..06`. Crop: `c21_m2p0_nav_frames.png`.
The marker centre moves from (390.5,313) to (336.6,392.6), 96 px. It covers 69 % by 50 ms,
87 % by 100, 93 % by 150, 97 % by 200 and stops at 250 ms. The SERVERS fill is complete by
100 ms (5808 Bone px). For 150 ms the lime ring drifts its last 7 px alone, which reads as lag,
not settle. The spec says 160 ms.
Fix: one curve and duration for fill and marker: 160 ms cubic-out, snapping when less than
0.5 px remains.

### 13. Cursor: a crude filled hand, and lime tips on every view
Screens: all; motion `r10m3_*`. Crops: `c27_cursor_hand.png`, `c28_cursor_arrow.png`.
The hand is a filled 23 × 28 px glove with a stair-stepped outline, no finger separation and a
2 × 3 px lime fingertip. It does not belong to the 1.9-stroke line icon family. The arrow has a
lime tip too, so every view carries a third Signal object next to the focus marker and the
primary action (on Servers: rail, JOIN, cursor).
Fix: redraw both pointers as line glyphs on the 24-unit grid (1.9 stroke, Bone, 1 du Void 60 %
outer edge, 32 du canvas with a 2× atlas for 2160), and drop the lime from the cursor.

### 14. Main → Servers: the statistic arrives before its title
Motion: `r10m2_p1_02`, `_03`. Crop: `c52_m2p1_02_header_no_title.png`.
At 100 ms the header shows the kicker (y 127–135, still 8 du low), "8 SERVERS · 18 PLAYING" at
x 416, the tabs, search and MAIN, all near full opacity, and an empty title slot. The title is
only 75 % wiped at 150 ms. For about 50 ms the statistic floats 300 du right of nothing, against
"kicker, title and statistic share one entrance".
Fix: start the statistic at 100 ms with the title and reveal it with the title's wipe clip,
extended to the statistic's right edge, so the edge passes it as the wipe ends.

### 15. Debris in the slab gutter on every data screen
Screens: servers0/1/2, demos, hub, settings0/2, about. Crop: `c45_servers_gutter_marks.png`.
A trace's "×" (about 10 px, centred 1240,733) and "○" (about 9 px, 1250,758) sit in the 24 du
gutter between the list and detail slabs, partly showing through the slab edge. On About the
"×" lands in the 26 du gap between the upper slabs and THE ARC. They read as stray glyphs.
Fix: clip background traces and their end marks to the area outside the slab rectangles grown
by 24 du, or choose trace endpoints outside the content box (y < 274 or x > 1808).

### 16. Quit modal: the text stack is glued together
Screens: main0quit 1080 and 720. Crop: `c05_quit_modal.png`.
From the title's baseline (y 505) to the cap top of "The game will close." (y 516) is 11 du; at
720 it is 7 px (10 du). The kicker sits 14 du over the title. Under all that sits a 40 du gap
to the buttons, so a 48 du display line appears to sit on its subline. The "faint hop" over the
title is at about 3 % and reads as dust.
Fix: kicker baseline → title cap top 16 du; title baseline → subline cap top 20 du; keep 40 du
to the buttons. Draw the hop at Bone 14 % with its launch ring and landing cross, or remove it.

### 17. Jump strokes are chains of beads at 2160
Screens: play0 2160 and 1080, about. Crops: `c16_2160_play_hard_stroke.png`,
`c15_play_hard_stroke_4x.png`.
The card's own 2 du stroke is stamped dots. At 2160 (HARD card, x 1990–2400, y 1120–1380) its
edge is a visible chain of beads at about 3 px pitch; at 1080 it shows stepping near the apex.
Fix: draw the stroke as a ribbon of quads along the curve (2 du core, 1 px feather), or stamp at
≤ 0.25 px pitch with a 2× sprite at 2160.

### 18. NIGHTMARE: the APEX read-out stacks under the copy
Screen: play0 1080. Crop: `c14_play_nightmare_apex.png`, `c12_play_nightmare.png`.
The copy ends at y 466 (descender). "APEX 0.85" starts 22 du lower (cap top 488) and the apex
is 26 du under the label (y 524), so the label reads as a third line of copy. The other cards
have 60–200 du of clearance.
Fix: set every APEX read-out beside its apex (12 du right of the apex point, baseline 4 du above
it). Or put NIGHTMARE's apex 96 du under the copy, with the label 16 du over the apex.

### 19. About: the hops cross at their feet and the lit one is half lit
Screen: about 1080. Crop: `c39_about_arc_row.png`.
Neighbouring hops overlap at the baseline: dotted X crossings near x 660 and 795, y 885–900. The
row reads as a dotted zigzag wave, not separate jumps. The lit hop is solid only from launch
(1064,903) to apex (1130,827). Its fall to the cross (1196,903) is as faint as the neighbours, so
LANDING labels an unlit part.
Fix: leave a 24 du gap between neighbouring hops' feet. Draw the lit hop's fall dotted at Bone
50 %, as on the play card's own jump.

### 20. Demos histogram: the break cuts are stair-stepped
Screen: demos 1080. Crops: `c20_demos_break.png`, `c19_demos_histogram.png`.
The two 1 du cuts on the "Before Dec 2025" bar (x 1313–1327, y 505–515) are drawn as 3-segment
pixel stairs, not clean 12° lines.
Fix: draw each cut as a 12° sheared 1 du strip with the same feathered slice technique as the
wipes (pixel-wide slices, a quarter pixel inside the clip).
