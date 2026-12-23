# Critic round 13

Captures: `shots/r13_*` (1080, 720, 2160 = 3840x2130, 21:9, 4:3, 16:10) and the
motion series `r13m2_p0`, `r13m2_p1`, `r13m3_p0`, `r13m3_p1`. Crops in
`scratchpad/neo/critic13/`. Positions are 1080p pixels (= du) unless marked.

## Scores

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 8 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 8 |
| 4 | Colour | 8 |
| 5 | Originality | 8 |
| 6 | Motion | 8 |
| 7 | Consistency | 8 |
| 8 | Legibility at 720p | 8 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at 2160 | 9 |
| 11 | Polish | 8 |

**Verdict: PASS** (every score 8 or more). It passes on discipline, not
brilliance. Nothing below is a blocker, but no criterion reaches 9 until
flaws 1 to 4 are fixed.

## Flaws, by impact

### 1. The header's view jump reads as a stray scratch over the numeral

Screens: every data screen at every size (play0, play1, servers0-2, demos,
hub, settings0-3, about). Crops: `c01_play0_numeral.png`,
`c02_servers0_numeral.png`.

The solid 48 du stretch before the apex is the only part of the jump you can
see. On play0 it runs from (1228,115) to (1273,103) at luminance 75-88 over a
background of 15-20. The dotted rise and fall, from the ring at (1122,236) to
the cross at (1424,236), measure 23-29, only about +10 over the ground, so
they are invisible at 1080. What reads is a lone curved dash, like a crack in
the glass above the "0". The same mark sits at (1200-1250,103) on servers0,
demos, hub and settings, and it is just as clear at 2160.

Fix: make the jump one visible line, or none at all. Either draw the dots at
Bone 18 % with at least +20 L over the ground (2 du dots on an 8 du pitch) and
ramp the solid part in from 0 over its first 24 du so it has no hard end, or
drop the solid part and leave the numeral alone.

### 2. The primary button's hover has no light and no depth

Screens: hub (WATCH), and so every primary. Crop:
`c12_m3p1_watch_hover_strip.png` (r13m3_p1_00..08).

On hover the button rises from y 883-934 to 880-931 (3 du) by 120 ms. The fill
brightens from (197,241,61) to (209,251,85) and the sheen crosses in frames
04-07. That is all that happens. Under the button (x 1650, y 932-960) the
pixels stay at (19-22,17-20,29-32) in every frame, so there is no light along
the bottom edge. There is also no 1 du Signal 35 % ring as a fallback (x 1290
and y 879 are unchanged). A 3 px lift with nothing under it reads as a twitch,
not a lift. Next to the rest of the craft, this is the weakest hover in the
menu, and hover was an explicit ask.

Fix: draw the light alpha-blended when additive drawing is off: a pre-tinted
lime ramp 0.7 × the button width, 24 du deep, 28 % at the edge. Failing that,
draw the 1 du Signal 35 % ring. In both paths add a 4 du Void 40 % contact
shadow under the lifted button, so the 3 du rise has something to rise from.

### 3. The arc motif is used as filler, and arcs compete within one view

Screens: servers0, settings0, settings2 (also quit, about). Crops:
`c43_1080_settings0_two_arcs.png`, `c44_1080_servers0_listend_fall.png`.

- On servers0, the list-end fall runs from a ring at (757,724) to a cross at
  (1203,927). It is a 446×203 du dotted diagonal across the lower 240 du of
  the list slab and pulls the eye into an empty corner.
- On settings0 the same fall, from (835,728) to (1203,927), sits 56 du from
  the help pane's own 435×160 du range jump. Add the header jump and one view
  has three arcs.
- On settings2, a boolean (Invert mouse) gets the full 435×160 du jump, from
  (1315,799) to (1751,799), to say ON. The OFF/ON switch 260 du above it
  already says so.

A motif repeated as decoration stops meaning anything.

Fix:
- Remove the list-end fall and let a short list end on its last row; if
  anything, put a mono 13 Smoke "8 of 8" 24 du under it.
- For toggles, show only the switch, with default and cvar pinned below.
- Allow at most one arc per view besides the header jump, and only where it
  carries a value (a slider's range, a skill's height).

### 4. The preview dome's dots are spaced by x, not by length

Screen: settings3 at every size. Crop: `c37_1080_settings3_preview.png`.

Along the dome's left flank, from the apex (1381,383) down to (1145,753), the
gap between dots grows:

| Stretch | Gap |
|---|---|
| near the apex | 8-10 px |
| y 500 | 15 px |
| y 600 | 21 px |
| y 700-753 | 25-27 px |

The dome is dense at the top and frays at the sides. Every other dotted jump
is spaced evenly: the help-pane jumps measure 10-11 px all along, and the main
arc 14-15 px.

Fix: place the dome's dots at equal arc length, 10 du, like the help-pane
jump.

### 5. Dotted art changes weight with resolution

Screens: play0, about, the header jump. Crops: `c27_1080_play0_normal_card.png`
against `c28_720_play0_normal_card_up15.png`.

The skill cards' family of jumps uses a 10 du pitch, which is 6.7 px at 720
and 10 px at 1080. Each dot is about as strong at both sizes (+16 / +17 L over
the card). At 720 the family reads as lines; at 1080 it reads as dust. EASY
at 1080 then has 237 du of near-empty card between its copy (baseline 462) and
its own apex (699). The About page's unlit hops and the header jump's dots
fade in the same way.

Fix: keep the ink per unit of length constant. Either set the pitch in
physical pixels (7 px at every size) or grow the dot picture with du (2 px
dots at 1.0 du, 3 px at 1.8 du and above).

### 6. The PLAYERS column head floats off its column

Screens: servers0 at 720, 1080 and 2160. Crop:
`c31_1080_servers0_players_col.png`.

| Part | Ink x |
|---|---|
| PLAYERS head | 925-985 |
| counts (on the slash) | 951-977 (986 for "0/16") |
| capacity bars | 1007-1070 |

The head lines up with neither the counts nor the bars: its centre is 955, the
column's is 1010. PING is set correctly (head ends at 1202, values at 1201),
which makes PLAYERS stand out.

Fix: right-align PLAYERS to the bars' end at 1070 du, as PING is.

### 7. The Quit modal is top-heavy and has two competing coloured edges

Screen: main0quit at 720 and 1080. Crop: `c29_1080_quit_modal.png`.

Vertical positions:

| Element | y |
|---|---|
| modal top edge | 382 |
| hop apex | 410 |
| kicker | 462-473 |
| title | 488-519 |
| line | 539-556 |
| buttons | 596-647 |
| modal bottom edge | 695 |

There are 80 du above the kicker and 48 du below the buttons. The hop's ring
(744,467) and cross (904,467) sit on the kicker's line, beside the word QUIT.
So the hop reads as an ornament next to a label, not as a jump over the title.

The QUIT edge at rest is (158,62,49) and STAY's focus edge is Signal. These
are two coloured outlines of similar weight side by side, and the focus should
be unambiguous.

Fix:
- Padding 56 du above the kicker, 48 below the buttons.
- Launch the hop at the kicker's end and land its cross 8 du above the
  title's cap line at the end of "LEAVE" (x ≈ 860), so it arcs over the title.
- Give QUIT an Ember 35 % edge at rest (keep the Ember icon) and the full
  60 % only on hover or focus.

### 8. Labels repeat what is already on screen

Screens: main, hub. Crops: `c04_main_desc.png`, `c13_hub_lockup.png`.

- On main, the description kicker "02 · SERVERS" (x 150-281, y 884) repeats
  the focused word 490 du above it, index included.
- On the Hub, a second mono line, "4ON4 · DM3" (1291-1400, y 351), stacks
  under SELECTED MATCH. It repeats the list's MODE and the MAP "dm3" that the
  same slab shows again at (1533,678).

Fix: on main, let the description slot carry the section ("MULTIPLAYER") or
only the 18 body line. On the Hub, drop the line, start the lockup 16 du under
SELECTED MATCH, and put MODE in the facts grid.

### 9. Manrope spacing breaks words at 720

Screen: servers0 at 720. Crops: `c21_720_tallow_kern.png`,
`c20_720_timelimit_kern.png`.

In "Tallow" (roster, y 435-449) the a→l gap is 1 px (x 888) but the l→l gap
is 2 px (x 891-892), so the word reads "Tal low". "Timelimit 20" (x 860-960,
y 270) has a 2 px gap after the e and reads "Time limit".

Fix: round the running pen position, not each advance, so no glyph is more
than 0.5 px from its true place. Then check 'll', 'il' and 'el' in Manrope at
12-13 px.

### 10. Arrows lead on one button and trail on the others

Screens: play1 against play0, servers0, demos. Crop:
`c49_arrow_lead_vs_trail.png`.

On the secondary NEW GAME button (820-1100 × 700-752) the arrow comes first,
at x ≈ 905, and the label follows at 926-1024. On START, JOIN and PLAY DEMO
the arrow or play icon trails the label.

Fix: one rule. Directional arrows always trail the label. Leading icons are
only pictures (eye, refresh, power). On NEW GAME, set "NEW GAME →".

### 11. Word values in steppers are set in mono

Screen: servers2. Crop: `c46_1080_servers2_stepper_values.png`.

"Hidden" (1108-1162, y 633) and "Ping" (1117-1152, y 693) are in JetBrains
Mono. Every other word value is in Manrope (Cobalt 13, None, Multi-view demo,
loopback arena 2).

Fix: use mono only for numbers and units ("80 ms", "1055"). Set word values in
Manrope 600 15 Bone, centred in the same 136 du slot.

### 12. Dead band in the Player form at 4:3

Screens: settings3 at 4:3, and the Hub at 4:3. Crops:
`c47_43_settings3_deadband.png`, `c48_43_hub_deadbands.png`.

On settings3 at 4:3 the note's ink ends at y 737 and the slab at 868: 131 px,
or 164 du, of empty slab under the form. On the Hub at 4:3 the facts end at
685 and WATCH starts at 802: 117 px, or 146 du.

Fix: where the form slab has more than 64 du to spare, share it between the
four groups (name, team, colours, others-see-you) in equal steps of up to
48 du more each. On the Hub, pin the facts 32 du under the lockup's line, as
now, and accept the gap above WATCH, or move "Scores hidden…" into it.

### 13. The two lockup sides are not one lightness

Screen: hub. Crop: `c13_hub_lockup.png`.

The top fill of the RED card is (47,28,39) and of the BLUE card (32,36,62):
relative luminance 0.0153 against 0.0191, so BLUE is 25 % brighter. The bars
are (223,96,86) and (103,142,242): 0.248 against 0.286. BLUE reads as the
lit, favoured side.

Fix: match the side colours in OKLCH lightness (bars L ≈ 0.66, card tops
L ≈ 0.25) before tinting.

### 14. Punctuation keycaps are unreadable at 720

Screen: settings2 at 720. Crop: `c35_720_settings2_keycaps.png`.

The "," and "." in the Step left and Step right keycaps are 2-3 px marks in a
28 du cap.

Fix: name them in the cap ("Comma", "Period"), as "Wheel down" is named, or
set the punctuation glyph at 1.5× inside the cap.

### 15. The statistic slot holds a label on PLAY

Screens: play0 and play1. Crop: `c01_play0_numeral.png` shows the header band.

Every other data title has a figure on its baseline (8 SERVERS · 18 PLAYING,
61 RECORDINGS, 10 MATCHES, 29 OPTIONS, VERSION 0.1). PLAY has "SINGLE PLAYER",
a subtitle, in the same mono read-out style.

Fix: give PLAY a figure, such as "4 SKILLS · 0 SAVES", or drop the slot.
