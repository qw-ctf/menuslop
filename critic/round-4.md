# NEO menu: critic round 4

**Verdict: FAIL** (Spacing and grid, Motion, Consistency and Polish are 7)

What I judged: the r4 captures. That is 13 screens at 1080p and at 720p, five at 2160p (the files
are 3840x2130), and four screens each at 21:9, 4:3 and 16:10. I also used the main-to-Servers
motion run (r4m2, plus the focus move r4m2_p0) and the Hub hover run (r4m3). Pixel values come from
crops in `critic4\`. Coordinates are 1080p pixels unless a capture is named.

Progress since round 3 is real. The view change now settles in about 0.4 s and no longer shows two
views at once. The primary button brightens on hover. The pipe separator and the word spaces are
fixed. Panels reach the bottom margin, LOAD has a proper empty state, and the map banner placeholder
is gone. What is left is craft at the edges: what happens to the hero in motion, the button's sheen
and glow, what sits behind the headers, and alignment in the detail panels.

| Criterion | Score | Note |
|---|---|---|
| Typography | 8 | Three faces, clear roles, pin-sharp atlases. Some descriptions end on a single word, there are three date formats, and the Hub lockup switches face depending on the match type. |
| Hierarchy | 8 | Headers, tables and the main nav read at once. The outline numerals compete with the header text, the lockup is half empty, and the skill cards are mostly blank. |
| Spacing and grid | 7 | Margins and columns hold on every aspect ratio. Boxes hang 8 du past their column, the roster runs into JOIN, value controls end at three different x, and some detail panels are empty in the middle. |
| Colour | 8 | Signal is kept to its two jobs, the ping colours work, and the aurora is tasteful. The hover glow turns olive, and QUIT carries no Ember. |
| Originality | 8 | No ties to any shipped game. The arc motif, the arena plan and the library time line are its own. The data screens still lean on stock dark-dashboard pills and slabs. |
| Motion | 7 | View change and hovers are fast and correctly eased now. The hero turns see-through while fading, the sheen has hard cut-off ends, and the clip wipes are vertical across slanted type. |
| Consistency | 7 | Header, tabs, rows and hint bar are the same everywhere. The lockup face, date formats, the Quit colour rule and the value-column edges are not. |
| Legibility 720p | 8 | The 10 px floor holds and word spaces survive. The Small grey text in the PLAYERS server column is the limit. |
| Legibility 1080p | 9 | Clean throughout. |
| Legibility 2160p | 9 | The 1:1 atlases pay off: glyphs, keycaps, chips and icons are crisp (`critic4\2160_*.png`). |
| Polish | 7 | Most stills are close to shippable. In motion, the hero, the sheen and the glow show the seams. |

## Flaws, by impact

### 1. The hero turns see-through during the view change (Motion, Polish)
**Screens:** r4m2_p1_01 and r4m2_p1_02 (main to Servers), crop `critic4\m2_01_hero.png`.
**What is wrong:** At 50 ms the player model is drawn at partial alpha without a depth pass. You can
see the far arm, the inside of the torso and the gun through his chest: orange and red triangle
fragments sit around (1150, 500). The arena plan lines also show through his legs. He is the largest
and most detailed object on the main screen, so this 100 ms see-through flash shows on every Enter
from main.
**Fix:** Never alpha-blend the model. Fade it by darkening its colormod and ambient towards Void
while it drifts, or draw it with depth write and fade a Void quad over its bounding box. The other
option is to cut it on the first exit frame and fade only the 2D ring, glow and callouts. Apply this
wherever the model leaves with its view.

### 2. The primary button's sheen and glow are crude, and the wipes ignore the 12° slant (Motion, Colour, Polish)
**Screens:** r4m3_p1_03 to _07 (WATCH hover, Hub), crop `critic4\sheen_zoom.png`; r4m2_p0_01, crop
`critic4\nav_wipe.png`.
**What is wrong:**
- **Sheen:** it is clipped by a rectangle set about 11 px in from the button's ends, so a hard
  vertical edge cuts the streak inside the button: near x 1302 as it enters and x 1763 as it leaves.
  It repeats every 3 s while the pointer rests on the view's one primary action.
- **Glow:** the hover glow is Signal alpha-blended over the dark slab. It comes out khaki-olive
  (RGB 43,46,35 measured 14 px below the button), so it reads as a dirty shadow, not light.
- **Nav wipe:** the main nav's Bone fill wipe uses a vertical clip edge across type sheared 12°, so
  mid-move the last S of SERVERS is sliced straight down.

**Fix:**
- **Sheen:** stop clipping it to a rectangle. Fade its alpha to 0 over the last 16 du at each end
  (three clip strips at 66/33/0 %), or carry it through the corner discs.
- **Glow:** draw it additively where the client honours that. Otherwise use a 1 du Signal 35 %
  outer ring plus a neutral Void shadow.
- **Nav wipe:** feather the fill edge with three 2 du strips at 75/50/25 %, stepped 12° per line
  height so the edge follows the stems.

### 3. Outline numerals and the plan collide with header text (Hierarchy, Polish)
**Screens:** r4_1080_hub, r4_2160_hub, r4_1080_about, r4_1080_servers0, r4_1080_play0,
r4_1080_settings0. Brightened crops: `critic4\hub_hdr.png`, `critic4\about_hdr.png`,
`critic4\hdr_frames_8_14.png`.
**What is wrong:**
- **Hub:** the 4's stem and crossbar sit right against "10 MATCHES" (x 310–495, y 100–270). At
  2160p the 04 is the strongest graphic in the header.
- **About:** the 7's diagonal runs through "VERSION 0.1" (x 350–450, y 178).
- **Play, Servers, Settings:** the numeral's lower half runs behind the tab labels. The 2's foot
  lies parallel to the tab hairline at y 252–270 and doubles the underline.
- **Clutter:** with the plan's rectangles, hatch marks and "H96" labels, there are four layers of
  line art behind every title.

**Fix:** Move the numeral where no text lives: right-aligned against the left edge of the search
pill column (ending near x 1420), between y 95 and 250. Drop it to Bone 6 %. Fade the arena plan to
0 across the header band (y 90–270) so titles and tabs sit on clean void.

### 4. The Hub lockup is off-grid, half empty and changes face (Hierarchy, Spacing, Consistency)
**Screens:** r4_1080_hub, r4m3_p1_00, r4_43_hub, r4_1610_hub, r4_2160_hub; the same overhang on
r4_1080_demos. Crops: `critic4\2160_lockup.png`, `critic4\43_lockup.png`,
`critic4\1080_demo_detail.png`.
**What is wrong:**
- **Off-grid:** the two cards span x 1283–1783, but every other block in the slab spans 1291–1776,
  WATCH included. The Demos library box has the same 8 du overhang and puts its text at 1303. That
  makes three left edges within 20 du.
- **Half empty:** with scores hidden, the bottom half of each 160 du card is blank, and the names
  ride at the top as if something failed to load.
- **Face changes:** team names (RED, BLUE) are NeoArc caps, but player names (Vesper, Quill) are
  Manrope, so the lockup changes voice with the match type.
- **Off-centre names:** the sheared names are centred on their advance width, not their ink. At 4:3,
  BLUE's ink ends 6 px from its card edge (ink x 1041–1164, card 1017–1170). A longer clan name will
  overflow.

**Fix:**
- **Grid:** inset both cards, and the Demos library box, to the column (1291–1776).
- **Scores:** draw the reserved score slots as NeoArc 40 "–" in Ash 25 %, swapped for numbers on S.
- **Face:** use one face for both sides: NeoArc caps, stepping down the size ladder to fit 80 % of
  the card, then an ellipsis.
- **Centring:** shift sheared text left by 0.1 em so it centres on its ink.

### 5. Detail panels: crowded at the bottom, empty in the middle (Spacing)
**Screens:** r4_1080_servers0, r4_720_servers0, r4_2160_servers0 (crop `critic4\2160_roster.png`),
r4_1080_demos, r4_1080_servers2, r4_219_hub.
**What is wrong:**
- **Servers roster:** "+1 more" ends 15 du above JOIN, while every other block in that panel is 24
  to 32 du from its neighbour.
- **Demos:** a 170 du void sits between RECORDED (y 715) and PLAY DEMO (y 891).
- **Filters:** the right pane has one sentence at the top, SHOWING at the bottom, and 380 du of
  nothing between them.
- **Hub at 21:9:** the MATCH column is 880 du wide for about 150 du of content, so names and maps
  drift apart.

**Fix:**
- **Servers roster:** cap it at the row count that leaves at least 32 du above the button row.
- **Demos:** show the data the demo header has (map, players, duration), or let the library time
  line grow into the space.
- **Filters:** list the servers hidden by these filters under the description.
- **Hub at 21:9:** give the extra width to MAP and a PLAYERS column, not to MATCH.

### 6. The value column has three right edges, and steppers jump (Spacing, Consistency)
**Screens:** r4_1080_servers2 (crop `critic4\stepper.png`), r4_1080_settings0, r4_1080_settings2,
r4_2160_settings2 (crop `critic4\2160_keycaps.png`).
**What is wrong:**
- **Three right edges:** slider values end at x 1197, toggle tracks at 1199, and the stepper's
  right chevron at 1186.
- **Jumping chevron:** the stepper's left chevron moves with the value's width (x 1088 for Hidden,
  1097 for 80 ms, 1107 for Ping), so it jumps while you change it.
- **Keycap pairs (CONTROLS):** pairs are right-aligned as units, so "or" zig-zags between x 1077
  and 1152 down the column.

**Fix:**
- **Steppers:** fixed width (136 du), value centred, right chevron on 1199.
- **Keycaps:** use fixed slots. Right-align the secondary key to 1199, put "or" at one fixed x, and
  right-align the primary key to the "or".

### 7. The Quit modal: no destructive colour, and the hero's legs poke out (Colour, Consistency)
**Screens:** r4_1080_main0quit, r4_720_main0quit.
**What is wrong:** QUIT is drawn like any secondary button, so nothing marks it as destructive,
against the menu's own Ember rule. The modal also lands on the hero's torso, so his legs stick out
below it and look like an accident.
**Fix:** Give QUIT a 1 du Ember edge at 60 % and an Ember power icon, keep the label Bone, and add a
12 % Ember wash on hover. While a modal is open, fade the hero, ring and callouts out, or dim the
backdrop to 85 % Void.

### 8. Text ending on one word, and three date formats (Typography, Consistency)
**Screens:**
- **One-word last lines:** r4_1080_play0, r4_720_play0, r4_1610_play0 ("maps."); r4_720_play0 and
  r4_1610_play0 ("played."); r4_1610_main ("watch.").
- **Dates:** r4_1080_hub, r4_1080_demos.

**What is wrong:**
- **One-word last lines:** several descriptions break so that their last line is one word. In a
  short card description that is the first thing a typographer sees.
- **Dates:** the Hub list puts "2026-12-19 19:21" under "Today 19:32". Demos detail says
  "9 Dec 2026, 22:45", and the Demos list says "5 months ago".

**Fix:**
- **Line breaks:** wrap so the last line has at least two words (pull the break one word earlier),
  or trim the copy.
- **Dates:** use one style. "Today 19:32" and "Yesterday 18:41", then "Fri 19:21" within a week,
  "19 Dec 19:21" within the year, and "19 Dec 2025" beyond that. Keep relative ages only in the
  Demos list's sortable column.

### 9. The hero is not lit into the scene (Polish)
**Screens:** r4_2160_main (crop `critic4\2160_hero.png`), r4_2160_settings3, r4_1080_main.
**What is wrong:**
- **Blocky texture:** the skin is sampled without filtering, so it shows 6–8 px blocks at 2160p
  next to a UI that is otherwise smooth and anti-aliased.
- **No rim:** the silhouette has no rim from the Orchid and Tide glow behind it.
- **Flat light:** the warm key and cool fill named in the art direction are not readable.

The result is a figure pasted in front of the glow rather than standing in it.

**Fix:**
- **Filtering:** linear and mipmapped filtering for menu-scene entities.
- **Rim:** a Tide back light from behind right (addentity_lighting), or an additive rim pass at
  about 25 %.
- **Contact shadow:** deepen its core (Void 90 % over about 40 du) so his boots sit on the floor.

### 10. The skill cards are mostly blank (Hierarchy)
**Screens:** r4_1080_play0, r4_219_play0, r4_43_play0.
**What is wrong:** In each 590 du card the text ends near y 490 and the arc's apex sits at y
540–665. That leaves 50–175 du of bare slab, and the arc itself is a line of 2 px dots at about
35 %. At arm's length the illustration reads as a placeholder, not as a climbing jump.
**Fix:**
- **Arc size:** scale the arcs so EASY's apex sits 64 du under its description and NIGHTMARE's near
  the card top. The climb then spans the card.
- **Arc drawing:** draw each arc as a 2 du stroke with a tail that fades towards the launch point,
  and put a Bone spark at the apex of the focused card.

## Keep

- **Typefaces:** NeoArc Display, Manrope and JetBrains Mono, drawn 1:1 from atlases. They are crisp
  at 720p, 1080p and 2160p, and kerning is good everywhere.
- **The main screen's arc:** nav on the rising branch, the Signal ring travelling between dots, the
  numbered stops, and the description by the launch point. It is a real signature.
- **Signal discipline:** one focus mark and one primary action per view, and lime on violet-black
  reads instantly.
- **The view change:** fast, ordered and settled in about 0.4 s. The header wipes in, panels rise
  with a stagger, and the hint bar and toast arrive last.
- **Hovers:** the row wash lands in 40 ms and stays below the selected state, and the primary button
  lifts 3 px and brightens.
- **Server table craft:** mono numerals, counts aligned on the slash, capacity bars, three-bar ping,
  and the roster grouped by team with totals. The MAP and PLAYERS numerals do the old banner's job
  better.
- **Demos library time line:** an original, honest data graphic.
- **Settings help pane:** the value drawn out (big numeral, range with default tick, OFF/ON
  segment), with the default and the cvar as a footer.
- **States:** the LOAD empty state, the toast, and the keycap hint bar on every screen.
- **Aspect ratios:** 21:9, 4:3 and 16:10 keep their margins and composition.
