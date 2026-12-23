# NEO menu — critic round 5

Judged from the round-5 captures only (`shots\r5_*`, `r5m2_*`, `r5m3_*`, the three
contact sheets), against `ART_DIRECTION.md` and the user's brief. Every still was
looked at; crops and measurements are in
`C:\Users\dsven\AppData\Local\Temp\claude\s\744873496657\scratchpad\neo\critic5\`.
Coordinates are screen pixels of the named capture. Note: the "2160" captures are
3840×2130, not 3840×2160 (du = 1.972), so 2160 coordinates are about 1.4 % off a
true 4K frame.

## Scores

| # | Criterion | Score |
|---|---|---|
| 1 | Typography | 8 |
| 2 | Hierarchy | 8 |
| 3 | Spacing and grid | 7 |
| 4 | Colour | 8 |
| 5 | Originality | 8 |
| 6 | Motion | 7 |
| 7 | Consistency | 7 |
| 8 | Legibility at 720p | 7 |
| 9 | Legibility at 1080p | 8 |
| 10 | Legibility at 2160p | 9 |
| 11 | Polish | 7 |

## Verdict

**FAIL.** Five criteria score 7: spacing, motion, consistency, 720p legibility and
polish. The system underneath is strong. The header grid lands on the exact du
values, Signal is used with discipline, and the view change is fast and layered.
What holds it back is finish: a trace that runs through the header after the view
has settled, the hero being the lowest-fidelity object on screen, padding that is
tighter at the bottom of every slab, elements that collide at 720p, and state styles
that drift from the spec.

## Flaws, by impact

### 1. The entry trace runs through the header band after the view has settled
- **Screens:** `r5m2_p1_12`, `_13`, `_14` (600–700 ms after Enter). The settled still
  `r5_1080_servers0` is clean in the same place.
- **Crops:** `m2p1_13_header_bright.png` (frame 13) beside `servers0_header_bright.png`
  (settled), and `m2p1_late.png` (frames 10–14).
- **What's wrong:** By frame 9 (450 ms) the view has stopped changing (frame-to-frame
  differences under 17 levels). Then a dotted jump trace sweeps through x 440–960,
  y 146–277. Its head dots reach about 95 against a ground of 25, at (940–959,
  261–271). The trace passes behind "18 PLAYING" (x 545–630, y 173–183) and puts its
  plan label "H96" at about (578, 150), above the statistic. The art direction says
  the plan and traces fade across y 226–274 and leave the ground above that clean.
  The static layer obeys that mask; the draw-on pass ignores it. So on every data
  screen, the last thing to move is decoration crossing the title block, after the
  eye has already settled.
- **Fix:** Draw the trace draw-on pass under the same header mask as the static layer
  (a y 226–274 ramp, nothing above). Also choose or clip trace paths so that no head
  or label enters y < 274 on data screens. The trace's own labels (H96 and the
  others) should never draw while the trace is animating.

### 2. The hero is the lowest-fidelity object on the hero screen
- **Screens:** `r5_2160_main`, `r5_2160_settings3`, `r5_1080_main`, `r5_219_main`.
- **Crops:** `hero2160.png` (3840 capture, x 2050–2550, y 760–1300) and
  `hero1080_edge.png` (1080–1250 × 500–640, at 4×).
- **What's wrong:**
  - The silhouette is not antialiased: stair steps run along the gun, shoulder pads
    and forearm.
  - At 2160 the skin shows hard texel blocks about 8 px square.
  - The UI around him is vector-crisp at every size, so he reads as a sprite pasted
    onto a print layout.
  - The lighting reads flat. Nothing on the far side picks up a Tide rim, so he
    separates from the Orchid glow by hue alone.
  - The brief asks for "really beautiful graphics", and this is the one object it
    names.
- **Fix:**
  - Supersample the menu scene. In FTE, render it into a render target at 2× and draw
    it down, keeping the current path as the fallback.
  - Force linear, mipmapped filtering for this scene only.
  - Add a thin Tide rim on the camera-right edge from the back light the art
    direction already describes.
  - If supersampling is not possible in a client, cap the hero at 1:1 texel density;
    don't let it magnify further at 2160.

### 3. Slab padding is tighter at the bottom, and the About arc labels sit on the edge
- **Screens:**
  - Detail slabs in `r5_1080_servers0`, `_servers1`, `_servers2`, `_demos` and `_hub`.
  - `r5_1080_about`, `r5_720_about`.
  - `r5_1080_play0` (START).
- **Crops:** `detail_slab_bottom.png`, `about_arc_labels_1080.png`,
  `about_arc_labels_720.png`, `start_btn.png`.
- **What's wrong:**
  - **Detail slabs** (x 1259–1807, y 281–965): JOIN, PLAY DEMO, WATCH and REFRESH LIST
    run from y 891 to 942, which leaves 22 px to the bottom edge. The sides have 32 px
    (1259→1291) and the top 29 px to the kicker cap. Every primary button looks
    jammed against the bottom of its slab.
  - **About, THE ARC slab** (y 734–965): 30 px above the kicker, but LAUNCH and
    LANDING sit on baseline 954, only 11 px from the bottom edge. At 720p the gap is
    8 px (635 vs 643).
  - **START** is 55 px tall (911–965). Every other button is 52 px (891–942; the modal
    buttons 579–630).
- **Fix:**
  - Use one inner padding of 32 du on all four sides of a slab: put the buttons at
    y 879–930 and let the roster or "+ N more" cap 32 du above that.
  - In THE ARC slab, raise the launch, apex and landing geometry by about 20 du so the
    labels keep a 32 du margin, or put the labels above the marks.
  - Make START 52 du tall and keep its bottom on y 965.

### 4. Collisions: the histogram marker hits its date label; 720p keycaps lose their gap
- **Screens:** `r5_1080_demos`, `r5_720_demos`, `r5_720_settings2`.
- **Crops:** `demos_hist.png`, `demos720_hist.png`, `keys720.png`, `keys1080.png`.
- **What's wrong:**
  - **Histogram marker:** the selected-demo dot spans 1750–1759 × 659–668. The
    "Dec 2026" label's ink starts at y 669 and spans x 1689–1756. That is 0 px of
    clearance, directly over the final "6". At 720p the dot overlaps the "6".
  - **Histogram ticks:** the stacked tick at x 1681 renders at 242, as bright as the
    selected marker (240). "The selected one lit" is not unique.
  - **Keycaps at 720p:** in the Next weapon row, "/" spans 676–694, "or" 702–711 and
    "Wheel down" 715–798. That is 7 px on one side of "or" and 3 px on the other, so
    "or" is jammed against the keycap. At 1080 the gaps are 10 and 28 px.
- **Fix:**
  - **Marker:** end the stem on the axis and drop the dot. Mark the selection with the
    lit bar and a Bone tick 2 du taller than the others. Keep the end labels at least
    8 du below anything drawn under the axis.
  - **Ticks:** cap stacked tick alpha at Ash 70 % so that only the selected tick
    reaches Bone.
  - **Keycaps:** size the second slot from the widest label the 720p atlas can produce
    ("Wheel down", "Mouse 2", "Pad RT"). Or, below 1080, abbreviate to "Wheel ↓" so
    that "or" keeps a symmetric gap of at least 8 px.

### 5. Toggles break their own spec and change colour between states
- **Screens:** `r5_1080_settings2`, `r5_1080_servers2`, `r5_1080_settings0`, and the
  same screens at 720p.
- **Crops:** `toggles_on.png`, `toggles_off.png`.
- **What's wrong:** The art direction says "Bone knob; fill Ash, Signal only when
  focused". The captures show this instead:

  | State | Track | Knob |
  |---|---|---|
  | OFF | (44, 42, 55) | Ash, (177, 171, 189) |
  | ON, unfocused | full Bone, (222, 217, 211) | near-black, (14, 16, 7) |
  | ON, focused | Signal | near-black |

  The knob changes colour while it slides. The unfocused "Always run" toggle at
  (1155–1199, 433–455) is a solid Bone pill, which makes it the brightest
  non-Signal object in the list. It outshouts the focused row's label one row up.
- **Fix:** Keep one knob in every state: Bone with a 1 du Void-30 % edge. Fill Ash
  70 % when ON and unfocused, and Signal when ON and focused. Leave the OFF track at
  the field fill.

### 6. The view-change choreography has hard cuts at its edges
- **Screens:**
  - `r5m2_p1_00` to `_05`
  - `r5m2_p0_00`, `_01`
- **Crops:**
  - `m2p1_hint.png`
  - `tile_exit_swap.png`
  - `m2p0_desc.png`
- **What's wrong:**
  - **Hint bar:** the main view's hint bar is gone at the moment Enter is pressed. In
    the hint row (110–1000 × 995–1030) the 99.5th percentile is 41 in `p1_00` against
    204 in `p0_00`, while everything else is still at full opacity. The bottom of the
    screen stays empty until the new hints fade in at 250–400 ms.
  - **Exiting tile:** the SERVERS ONLINE tile re-renders during the fade-out, from "—
    Not checked yet" (`p1_00`) to "18 players / on 8 servers" (`p1_01`). A view on its
    way out changes text.
  - **Old view:** it is still at 8 % at 100 ms (the SERVERS word measures 34 against a
    ground of 16 and a full value of 235). The spec says under 5 %.
  - **Description slot:** in `p0_01` (50 ms), the new text is already at 85 % and the
    old text is gone. That is a swap, not the 180 ms cross-fade in the spec, and it
    lands before the Signal marker arrives (about 250 ms).
- **Fix:**
  - Fade the hint bar out with its view (150 ms) and in with the new panels; never
    cut it.
  - Freeze an exiting view's data at the moment it starts to leave.
  - Use cubic-out over 120 ms, or start the old view's fade at full speed, so that it
    is below 5 % by 100 ms.
  - Cross-fade the description over 180 ms. Start it when the marker passes the
    halfway point of its travel so that text and marker arrive together.

### 7. Hover is too faint for a brief that asks for "animating styles on hover"
- **Screens:** `r5m3_p0_00` to `_06` (row hover), `r5m3_p1_00` to `_08` (WATCH).
- **Crops:** `m3p0_rows.png`, `m3p1_watch.png`, `r5m3_p1_08_glow.png`.
- **What's wrong:**
  - **Row hover:** the hovered row's wash goes from 21 to 29, a change of 8 levels.
    It is complete by 80 ms and nothing else on the row changes. On many monitors it
    is invisible. The spec's "3.5 % (never more)" keeps the wash honest, but the row
    then needs another cue.
  - **WATCH hover:** the lift (891→888) and the sheen at 200–280 ms are good. The
    "Signal light under it", however, measures neutral grey: (31, 32, 33) over the
    slab's (19, 17, 30). It reads as a smudge, not lime light.
- **Fix:**
  - **Row hover:** keep the 3.5 % wash and add a 2 du Bone-25 % rail preview in the
    rail slot (120 ms). Also lift the row's primary text from Ash to Bone, or Bone 85 %
    to 100 %. Neither changes the layout.
  - **WATCH hover:** tint the under-light with Signal at about 18 % peak in the
    additive path, so the green channel clearly leads. In the alpha path, use the
    1 du Signal-35 % ring the spec already gives.

### 8. The main screen's story does not resolve
- **Screens:** `r5_1080_main` and its siblings at every resolution.
- **Crops:** `main_bright.png`, `main_landing.png`, `main_nav.png`, `tile_servers.png`.
- **What's wrong:**
  - **The arc's landing is hidden.** The descending branch of the main arc disappears
    behind the hero near (1040, 640), at gun height. Its landing, (1152, 868), lies
    behind his boots (1040–1240 × 790–900). The motif's payoff, "lands at the hero's
    feet", is never seen in a still. It reads as if the arc hits his rifle.
  - **The first tile is empty.** The first tile in the right column opens on a bare em
    dash (1492–1506, y 236) above "Not checked yet. Enter to look.", on the first
    screen anyone sees.
  - **Plan labels collide with nav words.** "T+0.61" sits under the P of PLAY at about
    (435–470, 342), "H218" above DEMOS at about (478, 450), and "H96" next to the apex.
    They form a second typographic layer that collides with the nav.
- **Fix:**
  - **Arc landing:** end the arc on a visible landing mark on the ring floor, drawn
    after the model and 24–40 du in front of the boots: a small Tide-edged "+" in an
    ellipse in the ring's plane. Let the spark's Tide flash happen there.
  - **First tile:** start a quiet master query when the menu opens so the tile shows a
    number. Until it answers, put "Checking…" in the value slot in Ash, not a dash.
  - **Plan labels:** knock the plan labels out within 24 du of any nav word or index,
    or drop the labels on the main screen.

### 9. The mark and the icons do not survive small sizes
- **Screens:** the top bar of every view, `r5_720_*`, `r5_1080_servers0`, `_servers1`.
- **Crops:** `main_topleft.png`, `main720_topleft.png`, `mark_2160.png`,
  `spectate_btn.png`, `spectate_2160.png`, `demo_icons.png`.
- **What's wrong:**
  - **The mark** (110–137 × 53–78 at 1080) is a monoline of about 2 px beside a
    wordmark with stems of about 5 px. At 720 it is about 20 px wide with a 1 px
    stroke and reads as a hook or a handwritten letter, not "an arc through a hoop":
    the over/under crossing that would say "through" is not drawn.
  - **The SPECTATE icon** reads as a barred coin, even at 2160, not as an eye.
  - **The demo-row film icon** is a box of about 14 px.
- **Fix:**
  - **Mark:** draw it at the wordmark's stem weight. Make the hoop a clear ellipse in
    perspective and break the arc stroke where it passes behind the hoop. Give it its
    own 720 and 1080 rasters, not a scaled one.
  - **SPECTATE:** redraw it as an almond outline with a solid pupil.
  - **Small icons:** at 20 du or less, use filled or heavier variants rather than the
    1.9-unit line set.

### 10. Hierarchy leaks: solid Bone chips and an Amber meter pull focus
- **Screens:** `r5_1080_hub` (and the 720, 2160, 21:9, 4:3 and 16:10 variants),
  `r5_1080_play0`.
- **Crops:** `hub_chips.png`, `play_easy_wrap_1080.png`.
- **What's wrong:**
  - **Hub chips:** ALL (136–197 × 303–338) and 30D are solid Bone pills with dark
    text, the loudest objects in the list slab. They are louder than the selected
    match row and second only to WATCH. The tabs on other screens mark selection with
    an underline, so "selected" has two very different weights.
  - **Play meter:** NIGHTMARE's Amber meter (1434–1548, y 416) is the only chromatic
    mark in the card row and pulls the eye from the focused EASY card.
- **Fix:**
  - **Active chips:** use Bone 12 % fill, Bone text and a Bone-40 % edge. Keep solid
    Bone for the segmented value read-out only.
  - **Meters:** draw all four in Bone and Ash. If danger must show, use one Ember tick
    on NIGHTMARE's fourth step instead of a fully coloured meter.

### 11. The smallest text and controls sit below a 4.5:1 contrast ratio
- **Screens:** `r5_1080_main`, `r5_720_main`, `r5_1080_settings2`,
  `r5_720_settings2`, `r5_1080_servers2`, `r5_720_about`.
- **Measured contrast ratios** (glyph peak against the local ground):

  | Element | 1080p | 720p |
  |---|---|---|
  | Nav indices "01"–"07" | 3.9:1 | 3.9:1 |
  | Keycap "or" | 3.9:1 | 3.5:1 |
  | Stepper chevrons (1073 / 1189) | 2.4:1 | — |
  | About licences note | 4.8:1 | 4.4:1 |

  At 720p most of these are the 10 px floor, where thin mono strokes never reach
  their nominal Smoke colour.
- **Fix:**
  - Draw the nav indices and "or" in Ash, not Smoke, below 1080.
  - Draw idle stepper chevrons at Ash 80 % (3:1 or better for a control) and Bone
    when focused.
  - Raise the 720 floor for mono kickers to 11 px, or render them at weight 600
    there.

### 12. Typographic details: a 2 du baseline offset, and line breaks that change with resolution
- **Screens:** all data screens; `r5_1080_play0` against `r5_2160_play0` and
  `r5_219_play0`; `r5_1080_about`.
- **Crops:** `title_servers.png`, `play_easy_wrap_1080.png`,
  `play_easy_wrap_2160.png`.
- **What's wrong:**
  - **Baseline:** the mono statistic sits 2 du above the title's baseline on every
    data screen (PLAY: title 185, "SINGLE PLAYER" 183; 2160: 361 against about 365).
  - **Line breaks:** EASY's line breaks change with resolution. It wraps "Learn / the
    maps." at 1080, 720, 16:10 and 4:3, but is one line at 2160 and 21:9. At 1080 it
    is the only card in the row with two lines, while NORMAL's longer line fits.
  - **About lead:** "THE MENU" body is Bone while MOTIF and KEYS are Ash at the same
    size, so the lead treatment reads as an error rather than a choice.
- **Fix:**
  - Put the statistic on the title baseline.
  - Compute card wraps from du-space advances (not the atlas actually in use) with a
    shared measure, so all four cards break the same way at every resolution.
  - Make the About lead larger (Body 18 → Heading 22) or set it in Ash like the
    others.

### 13. The search pill floats between the title and tab rows
- **Screens:** `r5_1080_servers*`, `_demos`, `_hub`, and all their resolutions.
- **Crop:** `header_pill_row.png`.
- **What's wrong:** The pill spans y 196–235 with its centre at 215.5. The tab labels
  are centred at 229.5 (ink 224–235). It is bottom-aligned to the tab baseline, so it
  sits 14 px high against the tabs it shares a row with. On Demos and Hub, which have
  no tabs, it hangs alone in an empty band.
- **Fix:** Centre the pill on the tab-label line (36 du tall, y 212–248). On views
  without tabs, keep the same y so the right column has one fixed station.

### 14. Layout leftovers at other sizes and in empty states
- **Screens:** `r5_1080_settings2`, `r5_43_settings3`, `r5_219_settings3`,
  `r5_1080_play1`, `r5_720_play1`, `r5_1080_servers0`, `_servers1`.
- **Crops:** `controls_deadband.png`, `43_player_note.png`, `219_swatches.png`,
  `load_empty.png`.
- **What's wrong:**
  - **CONTROLS list:** it stops at Next weapon (centre 864) and leaves a dead band of
    about 75 px while the scrollbar runs on to 940. A tenth row (896–952) would fit.
  - **4:3 Player tab:** the note is pinned to the slab bottom, 128 px below the AS
    OTHERS SEE YOU row it explains.
  - **21:9 Player tab:** the swatch rows end at x 773 and the colour name ends there
    too, while the fields run to 1236.
  - **LOAD empty state:** a 1696×684 slab holds a 64 px icon, one line and a button,
    with no trace of the arc that every other screen carries.
  - **Rules line:** the Servers rules line prints "FRAGLIMIT 0".
- **Fix:**
  - **CONTROLS list:** fill to the slab, and let a partial next row show under a
    24 du fade as the scroll cue.
  - **4:3 note:** keep the note 24 du under its row.
  - **21:9 swatches:** put the colour name on the column edge, or let the pitch grow
    up to 52 du when the slab is wider.
  - **LOAD empty state:** put one dotted arc behind the empty state (launch at the
    icon, landing at NEW GAME) and shrink the slab's visual weight.
  - **Rules line:** omit a limit when it is 0, or say "NO FRAGLIMIT".

### 15. The composition's family resemblance is the weakest point of its originality
- **Screens:** `r5_*_main`.
- **What's wrong:** None of the forbidden material is copied: no layouts, logos,
  colours, typefaces or icons. The palette, arc system and type are the project's
  own. The main screen's big shape, though, is the hero-shooter menu template: a
  stack of heavy 12° italic caps on the left, a model centre-right on a plinth, and a
  column of info cards on the right. That template is what a viewer will compare it
  with first.
- **Fix:** Let the arc carry more of the layout. Make the landing visible (flaw 8),
  and pin the three tiles to the arc's geometry, for example stepping down along the
  descending branch rather than standing as an upright column. Then the main screen
  can only belong to this menu.

## Keep

- **The arc system.** One parabola is the mark, the nav path, the focus marker, the
  skill cards' jump family, the preview stage and the About diagram. It is coherent
  and the project's own.
- **The header grid.** Kicker 123/127, title baseline 186, tabs baseline 235/236,
  content from 281, margins 112/1808. It lands on the specified du values at every
  aspect ratio.
- **Signal discipline.** At most two Signal objects per view on every screen checked.
  Ember appears only on QUIT and bad ping, and Amber only on ping and the one meter.
- **The type system.** NeoArc Display is crisp and well kerned ("LEAVE THE ARENA?",
  "NIGHTMARE"). Manrope and JetBrains Mono are well paired, and the atlases are
  pixel-sharp at 720, 1080 and 2160. Counts are aligned on the slash, numbers are
  right-aligned in mono, and the date style is consistent ("Today 19:28", "Sat
  19:55", "9 Dec 22:45").
- **The main nav focus.** Bone fills from the left with a 12° feathered edge; the
  idle word drains right to left; the Signal ring settles along the arc with no
  overshoot.
- **The view change.** The old view drifts 16 du left; the title clip-wipes; panels
  rise 24 du with expo-out; the toast waits for the panels; the view settles by
  about 450 ms.
- **The primary button hover.** A 3 du lift, a brighter fill, and a single diagonal
  sheen that fades at both ends.
- **The Play skill cards.** The four jumps with apexes stepping 709 → 640 → 583 →
  525, the solid own-arc with a dotted fall, and the spark at the focused apex.
- **The Hub lockup.** Two side cards of equal lightness, a bar as wide as each name,
  NeoArc names fitted to 80 %, VS between, and hidden scores as quiet dashes.
- **The Demos histogram idea**, once the marker stops colliding.
- **The quit modal.** QUIT with an Ember edge and icon against STAY with a Signal
  focus ring, over an 85 % Void backdrop.
- **The Player tab.** A two-tone swatch picker with Bone selection rings and colour
  names, the AS OTHERS SEE YOU scoreboard row, and the preview stage on its ring
  under a dotted arc.
- **Aspect-ratio handling.** The time chips wrap and right-align at 4:3, extra width
  goes to the content columns at 21:9, and 4:3 is centred vertically.
