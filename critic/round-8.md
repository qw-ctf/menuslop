# Critic round 8

Crops: `C:\Users\dsven\AppData\Local\Temp\claude\s\744873496657\scratchpad\neo\critic8\`.
Positions are physical pixels of the named capture; at 1080p they equal du, at
720p 1 px = 1.5 du, at 2160 (3840x2130) 1 px = 0.51 du.

## Scores

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 8 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 7 |
| 4 | Colour | 7 |
| 5 | Originality | 8 |
| 6 | Motion | 7 |
| 7 | Consistency | 8 |
| 8 | Legibility at 720p | 7 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at 2160 | 9 |
| 11 | Polish | 7 |

**Verdict: FAIL** (Spacing, Colour, Motion, 720p legibility and Polish are
below 8).

The system is coherent and the 1080/2160 type is crisp and well set. The jump
arc is a real idea and it carries Main, Play, the empty state, About and the
preview. What holds it back is how the motion behaves at the key moments, an
atmosphere too faint to light anything, and a set of measurable spacing misses,
most of them at 720p.

## Flaws, by impact

### 1. Enter gives no acknowledgement (Motion, Polish)
Screens: r8m2_p1_00..02. Crop: `c21_motion_enter_feedback.png`.
At 50 ms the chosen word SERVERS has faded with everything else: its peak is 81
against 238 at rest (~30 %), the same as PLAY and DEMOS. Nothing marks the
choice: no marker pulse, no fill, no spark. The most important moment of the
main screen feels like a cut.
Fix: hold the chosen word and the marker at full for the first 80 ms while
the other stops start their 120 ms exit, then let them exit last. Give the
marker one Signal ring pulse at the same time, a second ring growing from the
marker's radius to 16 du beyond it, 60 % to 0 % over 160 ms expo-out. The
glyphs stay unscaled.

### 2. The primary button enters as a jagged lime shard, and has no entry sheen (Motion, Polish)
Screens: r8m2_p1_04, _05. Crops: `c10_motion_p1_04_join_shard.png`,
`c10_motion_p1_05_join.png`.
At 200 ms JOIN is an 11 du sliver at x 1291–1302, y 889–934. Its top edge is
stair-stepped and narrower than its own 12 du corner radius. One frame later
(250 ms) the whole button is on. The reveal reads as a glitch followed by a
pop. Frames 05–14 (250–700 ms) contain no pixel brighter than the Signal fill
(RGB sum 508), so the sheen the button should get each time it comes on never
appears on entry. It does appear on hover (r8m3_p1_05, `c13_hub_watch_hover_sheen.png`).
Fix: bring the button in at its final size with a 160 ms expo-out fade. If a
wipe is kept, use the titles' 12° edge feathered over 6 du, and start the clip
at least 24 du wide. Then run the sheen once across it, starting when the fade
reaches 80 %.

### 3. The atmosphere is too faint to read as light, and the ember orb reads as rust (Colour, Originality)
Screens: every data screen, e.g. r8_1080_servers0. Crops:
`c34_1080_servers_atmosphere_bl.png`, `c28_1080_servers_overall_half.png`.
The brightest aurora pixels on data screens are (33–39, 15–18, 15–17) at
x 300, y 1000, about L* 8. That is barely above the slab fill (21,19,32),
L* 6.6. The bottom-left ember shows as a brown stain, not a glow, and the
orchid at the bottom centre peaks at (27,18,40). As a result every data
screen reads as a flat dark dashboard. "Really beautiful graphics" is carried
by the main screen alone.
Fix: give one orb per view about twice the luminance (peak L* 14–16), kept
within about a quarter of the canvas, outside the slabs. Shift the dim end of
the ember toward orchid (hue about 350°) so that low values read as warm
magenta rather than brown. Let the view's 10 % jump trace show in the open
ground under short lists, for example under the 8 server rows (y 720–940).

### 4. Keycap column ends 16 du short of the value column at 1080 (Spacing, Consistency)
Screen: r8_1080_settings2. Crop: `c18_1080_controls_keycap_edge.png`.
The second-key slot ("Wheel down") ends at x 1182. The toggles, "5.00" and
"Not bound" end at 1198. At 720p the slot does end on the edge (799 against
798), so the slot width is measured with the wrong atlas at 1080.
Fix: anchor the slot's right edge to the value column at every size, and
measure "Wheel down" plus the 2×8 du keycap padding with the atlas drawn at
that size. Place "or" 12 du left of the slot and the first key 12 du left of
"or".

### 5. About at 720p: the licence note collides and its rule disappears (720p legibility, Spacing)
Screen: r8_720_about. Crops: `c17_720_about_typefaces.png`, `c17_1080_about_typefaces.png`.
The last licence line ends at y 432 and the note starts at y 441, a 9 px
(13 du) gap, and the hairline is gone. At 1080 the same note has a rule and
41 du. The gaps between entries also drift, 15 px versus 17 px (22 versus 25 du).
Fix: keep the rule and 24 du on each side of it at every size. At 720p take
the height from THE ARC slab, which has 230 du for a hop row that needs about
120. The other option is to move the note under KEYS in the left slab.

### 6. Demos at 720p: THIS DEMO runs past the inset's content edge (720p legibility, Spacing)
Screen: r8_720_demos. Crop: `c03_720_demos_histogram.png` (1080 for comparison:
`c03_1080_demos_histogram.png`).
The label ends at x 1181 (3 px from the inset edge at 1184). "61 RECORDINGS"
and "Dec 2026" end at 1171, so the label overshoots by 10 px (15 du). At 1080
it aligns (1754 against 1756).
Fix: clamp the label's right edge to the inset's content edge, the same line
as "Dec 2026". When the lit bar is the last bin, end the label on that edge
instead of centring it on the bar.

### 7. About: the two top slabs use different rhythms (Spacing, Consistency)
Screen: r8_1080_about. Crops: `c17_1080_about_left.png`, `c17_1080_about_typefaces.png`.
The left slab's sections are 58 du apart (body ends at y 389, MOTIF starts at
447; 525 to 583). The right slab's are 25–26 du apart (430 to 455, 528 to 554).
The design asks for "one 24 du gap". The left slab spreads its content to
fill the height, so the two slabs read as two different templates.
Fix: use 24 du gaps in both slabs and let the spare height collect at the
bottom of the left slab. Better still, set the left body in Small 15/22 like
the right, so both slabs share one type size and one rhythm.

### 8. Player preview stage crowds its slab; the hero is oversize (Spacing)
Screens: r8_1080_settings3, r8_43_settings3, r8_219_settings3. Crops:
`c15_1080_player_ring_bottom.png`, `c32_1080_player_preview_top.png`.
The ring's front line is at y 939, 26 du from the slab's bottom edge (965), and
its ticks at 946–949 are only 16 du from it. The 32 du padding is broken. The
hero measures y 482–871, about 390 du, against the 340 du specified. The
arc's apex (y 336) sits 16 du under the PREVIEW kicker line.
Fix: draw the hero at 340 du and scale the ring and arc with it (ring about
560 du wide). Keep the ticks at least 32 du above the slab edge and the apex
at least 48 du below the kicker line, and centre the stage in what is left.

### 9. The old view is still visible at 100 ms (Motion)
Screens: r8m2_p1_01, _02. Crop: `c29_motion_p1_02_ghost_x5.png` (brightened 5×).
At 100 ms the main nav words peak at 20 on a background of 12, about 3.5 % of
their full contrast, and all six words are legible in the brightened crop. At
50 ms the level is about 30 %. The design asks for below 1 % by 100 ms, which
120 ms cubic-out would give (0.5 %). Either the curve is softer than
specified or the alpha is applied late.
Fix: check the curve; if the capture timing is right, fade the old view to 0
by 100 ms (cubic-out over 100 ms) so it never overlaps the new title's wipe.

### 10. Entering slabs are see-through: the plan and trace show through them (Motion, Polish)
Screen: r8m2_p1_03 (150 ms). Crops: `c30_motion_p1_03_slab_seethrough.png`, `_x3.png`.
While the detail slab fades in, the plan's rectangles, the dotted entry trace
and the "T+0.54" label are visible through it at x 1300–1800, y 380–780,
behind the roster text. For about 200 ms the content sits on glass instead of
a slab.
Fix: make the slab fill opaque within its first 120 ms and fade the content on
top of it, or mask the plan and traces out of slab rectangles.

### 11. The main arc never reaches its landing mark (Originality, Polish)
Screen: r8_1080_main. Crops: `c06_1080_main_arc_fall.png`, `c06_1080_main_arc_landing.png`.
The falling branch runs behind the hero's left leg and ends behind the boots
at about (1130, 868). The Tide landing ellipse is at (1152, 919), 51 du in
front. The motif's payoff, the landing, reads as two unrelated marks, and the
branch is lost on the back-glow from y 640 down.
Fix: draw the last 60 du of the branch after the model, in front of the ring
floor, and end it at the centre of the landing ellipse. Alternatively, move
the ellipse to the branch's end.

### 12. Servers roster stops a row early, with uneven pitch (Spacing, Polish)
Screen: r8_1080_servers0. Crop: `c31_1080_servers_roster_cut.png`.
"+ 3 more" ends at y 817 and JOIN starts at 884, a 66 du gap. One more player
row (28 du) would still leave 38 du, more than the 32 required, so Wick should
be shown. The baselines step 617, 643, 671, 699, 727: 26 du from a team header
to its first player, then 28 between players.
Fix: fill the roster to 32 du above the buttons and use one 28 du pitch for
headers and players alike.

### 13. 720p SPECTATE: padding collapses, the icon blurs, the letter-spacing breaks (720p legibility)
Screen: r8_720_servers0. Crops: `c04_720_servers_detail.png`,
`c05_720_spectate_label.png` (1080: `c05_1080_spectate_label.png`).
The button spans x 1077–1183 and its content 1088–1174, leaving 11 px and 9 px
(16 and 13 du) of padding against 20 du at 1080. The eye icon renders as a
12 px blob, and the C–T gap is visibly wider than the others ("SPEC TATE").
Fix: at 720p take 16 du from JOIN for SPECTATE so the padding stays at
least 20 du. Use a 720p-specific icon with a 2 px pupil gap, and kern C–T at
−1 px in the 720p atlas.

### 14. Main tiles: content sits low (Spacing)
Screen: r8_1080_main (all three tiles). Crop: `c02_1080_main_tiles.png`.
In tile 1 (y 176–279) the kicker's cap top is 22 du below the top edge
(y 198), while the last baseline (265) is only 14 du above the bottom edge.
Tiles 2 (296–398) and 3 (415–518) are offset the same way.
Fix: centre the 68 du content block, 18 du from each edge: move the content
up 4 du.

### 15. Hub: MAP does not read with SCORE (Hierarchy, Spacing)
Screen: r8_1080_hub. Crop: `c24_1080_hub_map_score.png`.
MAP starts at x 985. The longest value ("aerowalk") ends at 1057 and the score
slot at 1191–1203, which leaves a 134 du gap. The design asks for MAP pinned
just left of SCORE.
Fix: right-align MAP to end 24 du before the SCORE column, at about x 1131,
or narrow SCORE to 72 du and move MAP right by the difference.

### 16. Mono mode codes read "10N1" (Typography)
Screens: r8_1080_hub, r8_720_hub. Crops: `c26_1080_hub_mono_O_vs_0.png`,
`c01_1080_hub_when_mode.png`, `c01_720_hub_when_mode.png`.
In JetBrains Mono at 13 du, the letter O in 1ON1 / 2ON2 / 4ON4 cannot be told
from the dotted zero beside it in "20:47". The same codes in the Manrope chips
above read correctly, so one view spells the same token two ways.
Fix: set MODE in Manrope 750 13 caps with +0.10 em, as the chips are, or
lowercase the codes ("4on4") in mono.

### 17. Settings sliders: a stray default tick and knobs past the track (Polish, Consistency)
Screen: r8_1080_settings0. Crops: `c23_1080_settings_helppane.png`, `c23_1080_settings_rows.png`.
The help pane's default tick is an unlabelled 1 du mark at x 1664, y 630–640.
It reads as noise, and DEFAULT 100 is 250 du below it. In the rows, the knob
at 120 reaches x 1118, 8 du past the track's end at 1110, while the help pane
insets its travel by the radius.
Fix: label the tick "100" in mono 13 Smoke under it. Inset the row sliders'
travel by the knob radius as the help pane does.

### 18. Focused TEAM field has no caret (Consistency)
Screens: r8_1080_settings3, r8_720_settings3, r8_2160_settings3, r8_43, r8_219.
Crop: `c33_1080_team_field_nocaret.png`.
The field has the 2 du Signal edge but no caret at any size, while the design
specifies "focused = 2 du Signal edge + caret". With "ENTER Edit" in the hint
bar, it reads as selected but not editable, and it looks identical to an
editing field minus the caret.
Fix: show the caret, 2 du wide and 16 du tall in Bone, at the placeholder's
left edge (x 164). If the two-step model (focus, then edit) is meant, say so
inside the field with a Smoke "Enter to edit" right-aligned 16 du from its edge.
