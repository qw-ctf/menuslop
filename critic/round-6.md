# NEO menu: critic round 6

Judged from the r6 captures only (stills at 720p, 1080p, the 3840x2130 set, 21:9, 4:3 and 16:10, plus the r6m2 and r6m3 frame runs), against `ART_DIRECTION.md` v2 and the brief. Coordinates are in pixels of the named capture. Crops are in `C:\Users\dsven\AppData\Local\Temp\claude\s\744873496657\scratchpad\neo\critic6\`.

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
| 8 | Legibility at 720p | 7 |
| 9 | Legibility at 1080p | 9 |
| 10 | Legibility at the large size | 9 |
| 11 | Polish | 7 |

## Verdict: FAIL

Three scores are below 8: spacing and grid, legibility at 720p, and polish. The system itself is strong. The faults are in how layouts adapt to other aspect ratios, in the size floor at 720p, and in a set of small rendering details on the main screen.

## Flaws, ordered by impact

### 1. The skill cards break at 16:10 and 4:3 (spacing, typography)

- Screens: `r6_1610_play0`, `r6_43_play0`.
- Crops: `play1610_nightmare.png`, `play43_cards.png`.
- Problem: NIGHTMARE runs into the card's right padding. At 16:10 the word ends at x 1550 and the card edge is at 1570. That leaves 20 px (21 du), against 33 du on the left. At 4:3 the word ends at 1171 and the edge is at 1189, which leaves 18 px (22 du) against 26 px (32 du) on the left. The word looks pushed against the edge. At 4:3 every card's copy also wraps to two lines ("More enemies, and they / hit harder."), which breaks the rule that card copy fits one line at every size. The copy box also wraps before the card's inner edge: "hit" would end near x 874, and the inner edge is at 883.
- Fix: set the copy's wrap width to the card's inner width, which is the card width minus 2 × 32 du. Size the card name the way the Hub sizes team names: try 40, then 34, then 30 du, and keep the largest size that fits the inner width. Apply that size to all four cards so they stay the same. If the copy still does not fit on one line at 4:3, use the Small role (15 du) for the copy on all four cards.

### 2. Secondary text and icons at 720p sit right at the floor (legibility at 720p)

- Screens: `r6_720_servers0`, `_servers1`, `_main`, `_hub`, `_settings2`.
- Crops: `srv720_roster.png`, `m720_tiles.png`, `m720_hubdetail.png`, `m720_srv1_1to1.png`, `m720_youicon.png`.
- Problem: much of the secondary text is drawn at the 10 px floor, about 7 px cap height and 5 px x-height. Examples:
  - roster names ("Marrow" at 876,422, 7 px caps) and "+ 3 more" (875,538)
  - tile sub-lines "Enter to look" and "No team" (7 px caps)
  - "Scores hidden. Press S to show them." (929,379, 7 px)
  - the faded "Not bound" (748,613, 7 px caps at about 40 % strength)

  At 1:1 these can be read but take effort, and the roster is information players act on. The tile corner icons are drawn at about 7 px. The YOU person icon at (1182,297) is a blob at that size, and behind the quit backdrop it looks like a double chevron (`q720_youicon.png`).
- Fix: at the 720p rung, draw the Small and Data roles at 12 px instead of 10. The 44 du row pitch is 29 px at 720p, so 12 px text fits. Keep the 10 px floor only for mono caps kickers. Draw tile icons at least 12 px, or leave them out below 900 px of height. Disabled text ("Not bound") should be no fainter than Smoke.

### 3. The trace dots collide with the nav stops (polish, main screen)

- Screens: `r6_1080_main`, the same at every size.
- Crops: `main_marker.png`, `main_dot06.png`, `main_navdots.png`.
- Problem: the dotted trace is not cleared around the stop dots. A grey 3 px trace dot sits inside the Signal marker at 02, between its ring and core (about 1080 px 334,398). At 06 (186,713) a trace dot fills part of the hollow ring and turns it into a broken glyph. 03 and 04 have the same fault (292,473 and 254,553). These are the menu's signature details on its first screen, and at 1:1 they look smudged.
- Fix: leave out trace dots within the stop's radius plus 4 du of each stop. Also do this along the marker's path, so the Signal marker never passes over a grey dot.

### 4. The description cross-fade shows two texts on top of each other (motion)

- Frames: `r6m2_p0_02` to `_04`.
- Crops: `p0_03_desc_double.png`, `m2p0_desc_strip.png`.
- Problem: at 150 ms "A new game, or one you saved…" and "Live servers, filtered by…" are both at about 50 %, with the same left edge and baseline. For about 80 ms the line is unreadable. The marker has already arrived by then (about 1 px from its stop at 150 ms), so text and marker do not arrive together. This happens on every move, the most frequent interaction in the menu.
- Fix: fade out, then fade in. Fade the old text out over 0–60 ms (quad-in) while it rises 4 du. Fade the new text in over 60–180 ms (expo-out) from 4 du below. The two texts then never overlap above about 15 %, and the new text settles with the marker.

### 5. The Player page swatch rows stop short of the form column (spacing and grid)

- Screens: `r6_1080_settings3`, `r6_219_settings3`, `r6_1610_settings3`, `r6_43_settings3`.
- Crops: `s3_swatch_edge.png`, `s3_219_swatch_edge.png`.
- Problem: the name field, the team field and the scoreboard row end at x 915. The swatch rows end at 856, and the "Cobalt 13" and "Lemon 12" read-outs right-align to 856. That is a 59 du ragged edge inside a slab whose other edges are exact. At 21:9 the swatches still end at x 852 while the fields run to 1236, which leaves 380 du of empty row.
- Fix: right-align the read-outs to the column edge. Then either spread the 14 swatches across the column (pitch = (inner width − 32) / 13), or keep the 52 du pitch and centre the row under the fields. At 21:9, cap the form column's width (for example 6 columns) and give the extra width to the preview.

### 6. The primary button's hover light reads as an olive smudge (colour, polish)

- Frames: `r6m3_p1_02` to `_08`.
- Crops: `m3p1_watch_strip.png`, `m3p1_08_glow.png` (gain 1.8).
- Problem: under the lifted WATCH button the added light only reaches rgb (49,54,40) over a slab of (20,18,30). On the violet slab that is a grey-khaki band, and it reads as a dirty drop shadow, not as Signal light. The button sits 32 du from the slab's bottom edge, so the light runs into the edge and lights its rounded corners. The lift (3 px over 120 ms) and the sheen are good.
- Fix: make the light a narrower, more saturated ellipse about 24 du deep. Tint it towards green, for example `#B8FF2A`, so it does not collapse to olive over violet. Clip it to the slab's inner rect, or reduce its strength when the button is within 40 du of the slab's edge. Check it on the slab, not on the void.

### 7. The hero looks pasted in: aliased silhouette and flat light (polish)

- Screens: `r6_1080_main`, `r6_2160_main`, every settings3 capture.
- Crops: `hero1080.png`, `k_hero.png`.
- Problem: the model's silhouette is stair-stepped along the shoulder pads and the gun barrel. At 4K the steps are 3–4 px, next to UI that is antialiased everywhere else. The warm key and violet fill hardly separate: both shoulders read at about the same value. The Orchid and Tide glows sit behind him without lighting his edge, so he does not sit in the scene.
- Fix: request multisampling for the menu scene where the client has it. If it does not, add a rim pass: a second copy of the model, slightly larger and additive, in Tide at about 15 % behind the far shoulder. It hides the steps and seats him in the glow. Push the key and fill apart, for example a warm key at 1.3× from upper left and a violet fill at 0.35×, so the three-quarter form reads.

### 8. Stray marks around the hero rings (polish)

- Screens: `r6_1080_main` (crop `main_landing.png`), `r6_1610_settings3` and `r6_219_settings3` (crops `s3_1610_spark.png`, `s3_219_spark.png`).
- Problem:
  - The landing mark at (1152,920) is a pill outline with an upright, unforeshortened "+". It reads as a UI capsule or toggle on top of the image, not as a mark on the floor.
  - In the preview on the Player page, the dotted dome lands outside the ring: its feet are about 40 px left of the ring's end at 16:10. At 16:10 and 21:9 the Tide spark waits there as a glowing dot 16 px from the slab edge, attached to nothing. At 1080p and 4:3 it is not visible, so the composition changes with the timing.
- Fix: draw the landing mark as an ellipse with the ring's aspect ratio (about 0.27), with a foreshortened cross. Make the preview dome's feet land on the ring's left and right ends. Hide the waiting spark, or park it on the ring.

### 9. Detail panes have dead air between floating clusters (hierarchy, spacing)

- Screens: `r6_1080_settings0`, `_settings2`, `_servers2`.
- Crops: `s0_helppane.png`.
- Problem: the help pane places three groups at fixed heights:
  - name and description, ending at y 433
  - VALUE, at 575–715
  - DEFAULT and the cvar, at 890–930

  That leaves 140 du and 175 du of empty slab between the groups. The middle group floats without belonging to either neighbour. The FILTERS pane does the same: 100 du between the description and the rule, then 170 du between IN FORCE and SHOWING. The VIDEO list slab is 37 % empty below row 7 (y 714–965), next to a pane that is also mostly empty, so the whole tab reads as unfinished.
- Fix: stack the help pane from the top on a fixed rhythm: description, 32 du, rule, 24 du, VALUE. Keep only DEFAULT and the cvar pinned to the bottom, as the action row is pinned elsewhere. In FILTERS, pin SHOWING with REFRESH to the bottom and stack the rest from the top. For short tabs, consider letting the list slab end 32 du after its last row and showing the help pane at full height.

### 10. The same behaviour is drawn differently on different screens (consistency)

- Screens: `r6_1080_settings2` compared with `_demos` and `_servers1`; `_servers0` compared with `_servers1` and `_servers2`.
- Crops: `demos_bottom.png`, `srv1_bottom.png`.
- Problems:
  - CONTROLS fades the next row ("Swim up" at 101 grey) to show that the list scrolls. Demos (61 items) and Players end on a fully opaque row ("curl_mid.qwd", "Lumen"), so only the 2 px scrollbar says there is more.
  - Ping is drawn with three coloured bars in BROWSE, as plain Bone numbers in PLAYERS, and as Bone "11 ms" in the FILTERS preview.
  - In the roster, the team chips are square and the player chips are tall two-tone bars.
- Fix: use the faded next row on every list that scrolls. Colour ping numbers with the same Tide, Amber and Ember thresholds in all three places; leaving out the bars in narrow columns is fine. Use one chip shape in the roster.

### 11. FILTERS: an inactive setting looks active (polish, hierarchy)

- Screen: `r6_1080_servers2`.
- Crop: `filters_dependent.png`.
- Problem: "Hide high ping" is OFF, but "Ping limit 80 ms" is drawn at full strength, as if it applies. IN FORCE confirms that it does not.
- Fix: draw a dependent row at Smoke with its chevrons at 40 % while its parent is OFF. Still let it take focus, so it can be set ahead of time.

### 12. View transition details (motion)

- Frames: `r6m2_p1_01` to `_04`.
- Crops: `p1_03_titlewipe.png`, `p1_02_titlewipe.png`.
- Problem: the title wipe's clip edge is vertical and cuts "SERVERS" upright through the R. The nav fill, a few frames earlier, uses a feathered edge leaning 12°. The two reveals look like different systems. At about 100 ms (`r6m2_p1_02`) no pixel in the content area is brighter than L 60. That is about 90 ms of bare background between the views, which feels like a blink rather than a hand-off.
- Fix: tilt the title wipe's edge 12° and feather it over 6 du, the same as the nav fill. Start the new header 40 ms earlier (at 50 ms) so that something is moving during the old view's last 10 %.

### 13. Smaller items

- Outline numeral (`play_numeral_gain.png`): its top reaches y 63 at 1080p, inside the top bar's band (chips at y 50–84). Start it below y 96 so the global bar stays clean.
- Stepper chevrons (`r6_1080_servers2`, `_settings0`): the right chevron's ink ends at x 1191, while toggles, values and keycaps end at 1198. Align the chevron's ink, not its box, to the value column's edge.
- Help-pane slider (`r6_1080_settings0`): at the maximum, the knob's edge reaches x 1782, past the column edge at 1775–1776 where the rule and labels end. Inset the track by the knob's radius.
- Mark (`main_mark.png`, `k_topbar_left.png`): at 28 du the arc through a hoop reads as a looped scribble. Its stroke is much lighter than the heavy wordmark beside it. Draw the hoop as a clear foreshortened ellipse, with the arc passing in front at its near side, and match the stroke weight to the wordmark's.
- About (`about_arc.png`): the arc rises 89 du over 600 du. It is a gentle hill, not the steep jump used everywhere else, which undercuts "one shape for the whole menu". Use the main arc's proportions. In TYPEFACES, "SIL Open Font / License 1.1." breaks the licence name across two lines; keep "SIL Open Font License 1.1" on one line.
- Demos (`demos_hist.png`): the tick strip hangs below the axis, although the art direction says no mark below the axis. With a linear 11-year axis, 58 of 61 demos are crowded into the right 20 %, and the left 80 % holds two stubs. Put the ticks on or above the axis, and give older years one "earlier" bucket at the left.
- Quit backdrop (`r6_1080_main0quit`): the nav words remain at L about 50 against 10, so PLAY, SERVERS and so on can still be read around the modal. Dim to 88–90 % there.

## Keep

- The arc as the menu's one idea: the launch point, the stepped nav stops, the marker travelling to its dot, and the landing at the hero's feet. It is original and it is carried through everywhere.
- Signal discipline: on every view the lime marks only the focus and the one primary action. The Ember edge and icon on QUIT is the right destructive treatment.
- The type system: the sheared Unbounded display face, Manrope and JetBrains Mono each have a clear job, and text is crisp 1:1 at 1080p and at the 4K-class size.
- The header grid (kicker 123, title and statistic on one baseline at 185–186, tabs at 230), 112 du margins and 32 du slab padding, held across every data screen and aspect ratio.
- The skill cards' family of jumps: each card's own stroke fades towards the launch, the fall is dotted, NIGHTMARE's step is Ember, and the focused card has a spark at its apex.
- The Hub lockup: wash cards, bars as wide as the names, scores hidden until S, and time chips that wrap to their own row at 4:3.
- The motion basics: the 12° leaning nav fill, the old view drifting left and below 2 % by 100 ms, the hero darkening rather than fading, a staggered rise settled by about 450 ms, the toast waiting for the panels, and the primary button's 3 px lift with a sheen that crosses once.
- The empty states and wording: "Not checked yet / Enter to look", "NO SAVED GAMES" with NEW GAME focused, the IN FORCE list, and the date style ("Today 19:54", "9 Dec 22:45").
