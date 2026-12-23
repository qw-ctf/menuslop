# NEO menu: critic round 1

Captures judged: r1_720_* and r1_1080_* (main, play0, play1, servers0-2, demos,
hub, settings0/2/3, about, main0quit), sheet_m2_p0, sheet_m2_p1 with
m2_p1_00..10, sheet_m3_p0/p1 (and their m3_p0_00/06, m3_p1_00/03 frames, used
to check the hover that the sheets are too small to show). Coordinates are
capture pixels: "@1080" means the 1920x1080 capture, "@720" the 1280x720 one.

## Scores

| Criterion | Score |
|---|---|
| Typography | 5 |
| Hierarchy | 6 |
| Spacing and grid | 5 |
| Colour | 7 |
| Originality | 5 |
| Motion | 5 |
| Consistency | 6 |
| Legibility 720p | 4 |
| Legibility 1080p | 7 |
| Legibility 2160p (extrapolated) | 7 |
| Polish | 5 |

**Verdict: FAIL.** Ten of the eleven scores are below 8.

The palette is disciplined and the header and table components are
professional. Small text is broken at 720p, though: word spaces disappear. The
main menu jumps around on every focus change, and view entries come apart in
the middle. Most data screens are a big dark panel with a few lines in the top
third. Apart from the main screen, nothing looks "very artsy". The main screen
is the Overwatch lobby layout.

## Ten worst flaws (worst first)

### 1. Word spaces collapse in small Manrope text; the same string renders differently at different x
- **Where:** every screen's hint bar, main, servers1, servers2, settings3, about, at 720p and partly at 1080p.
- **What:**
  - main@720 reads "Live servers, filtered by **pingandplayers**."
  - The hint bar reads "**Nexttab**" in play1@720, play1@1080, servers0@720 and servers1@720, but "Next tab" in servers0@1080 and settings0@720. The same string loses its space depending on where it lands.
  - servers1@720 SERVER column: "**LoopbackArena Duel**". The pipe and the space before "Arena" are both gone. At 1080 the same names show "Arena I Duel" with a pipe that is indistinguishable from a capital I.
  - servers2@720: "8 of 8 **serversthe** masters gave."
  - settings3@720: "In team **gamesthe** team".
  - about@720: "**Thelicencesareinfonts/nexttothe** menu's sources." and "QuakeWorld **dients**" (c and l touch).
  - main@1080: "**fil tered**", with a visible gap inside the word, so a kern pair (l-t or i-l) is wrong.
- **Fix:**
  - Accumulate the pen in fractional du and round only the final draw x. Do not round each advance, because a space of about 0.26 em at 10-11 px rounds to 0-2 px when it lands badly.
  - Clamp the space advance to at least 3 physical px.
  - Never apply a kern pair across a space.
  - Re-check the 40x40 kern classes for l/t and i/l, and for the c-l pair at the 720 Small size.
  - Render the pipe with 0.25 em of side bearing on both sides, or replace " | " in server names with " · " drawn in Smoke.
  - Add a regression capture with the line "Next tab · ping and players · Arena | Duel · filtered · clients" at x offsets 0, 0.3, 0.5 and 0.7 px, at 720, 1080 and 1440.

### 2. The main navigation reflows on every focus change; the marker duplicates instead of travelling
- **Where:** main (sheet_m2_p0, frame m2_p0_01).
- **What:**
  - At 50 ms both descriptions are visible, and the stack under them grows: DEMOS moves from y 303 to 313 and HUB, SETTINGS, QUIT and ABOUT each drop 10 px, all @720. They come back 50 ms later.
  - SERVERS slides 27 px (256 to 242 to 229).
  - Two arc markers are visible at about 50 % each. This is a cross-fade, not the "swing" the brief describes.
  - With a mouse, the hovered word moves under the pointer.
  - The arc marker, which is the menu's one motif, is the smallest mark on screen: about 12x10 px @720 and 22x16 px @1080. It is jammed between "02" and the word, and overlaps the number's gutter.
- **Fix:**
  - Fixed 72 du pitch for all six words, so nothing below ever moves.
  - Put the description in one reserved slot: a single line at y = top of QUIT + 72 + 16, above ABOUT, Ash 18 du, cross-faded over 120 ms.
  - Use one marker that travels in y with cubic in-out over 160 ms.
  - Make the marker 32x24 du in its own 40 du gutter between the number and the word, with the number moved to x = 112 - 48.

### 3. View entry: the header comes apart mid-transition, a dead frame, and a ghost of the old view
- **Where:** main to servers (m2_p1_03 to 05).
- **What:**
  - At 120 ms the "MULTIPLAYER" kicker sits at y 93 @720. Its baseline touches the cap line of the half-wiped "SERV" title, which is already at its final y 98-125.
  - At 160 ms the stat "0 SERVERS · 0 PLAYING" is at y 128 against a final 119, 9 px below the title baseline it belongs to. The tabs are 10 px low.
  - The title is static while its kicker, stat and tabs rise, so the group visibly shears.
  - At 160 ms the old view's "SERVERS" nav word is still a ghost at x 97-285, y 230, under the new header.
  - No panel is visible until 200 ms, so for about 80 ms the screen is a header over a void. The motion spec says panels start at 90 ms.
- **Fix:**
  - Treat kicker, title and stat as one locked group. Either the whole group translates (16 du) or none of it does: wipe the title in place and fade the kicker and stat in place.
  - Old view: quad-in to 0 % by 140 ms, with no residual.
  - New panels: start at 90 ms, enter with expo-out over 260 ms with a 30 ms stagger, so the first panel is at 40 % or more by 150 ms.
  - Hint bar: fade from 120 ms rather than about 280 ms.

### 4. Kicker glyphs lose their bottom pixel row at the top of every panel (1080)
- **Where:** servers0/1, servers2, settings0/2, demos, hub @1080.
- **What:** every first kicker line inside a panel, at y ≈ 315, has lost its bottom row:
  - "**SFLECTED SFRVER**" and the column head "SFRVER"
  - "**ABOUT THTS FTLTER**"
  - "ABOUT THTS SFTTTNG"
  - "SFLECTED DFMO", "RFCORDFD"
  - "SFLECTED MATCH"

  The same 13 du mono kickers at other y positions are intact: "MULTIPLAYER" at y 123, and "SIZE", "RECORDED" and "FILE" at y 448-518 in demos. Something clips them, most likely the panel's rise clip rect or atlas cells cut at the baseline.
- **Fix:**
  - Round clip rects outward (floor the top, ceil the bottom) and drop the clip once a panel has settled.
  - Pad atlas glyph cells by 2 px on all sides.
  - Separately: Smoke 13 du kickers on Slab are the faintest text in the menu. Raise them to weight 600 or to Ash at 85 %.

### 5. Containers far larger than their content: most screens look like wireframes
- **Where:** play0, play1, servers2, settings0, demos, settings3, about.
- **What:**
  - play0@1080: the skill cards are 420 tall (287-709) and the last text is at y 500. The bottom half of every card, plus y 810-990 under the row, is empty.
  - play1: 12 identical "Empty" tiles, 198 du tall, with a dim numeral and a 15 du word.
  - servers2: the filter panel is empty from y 720 to 965. The help pane has one line at y 356 and a loose line floating at y 533 ("The list shows 8 of 8...").
  - settings0: 7 rows, then 250 du of nothing.
  - demos: the detail panel is empty from y 560 to 880, and FILE repeats the title.
  - settings3: the bottom-left quadrant (x 112-1000, y 700-990) is empty.
- **Fix:**
  - Skill cards: 260 du tall with 32 du padding. Use the band below for one art layer: a 160 du jump-arc drawing per skill (steeper and more arcs per level, Bone 12 %).
  - Save slots: 3 rows x 4 at 140 du. Show empty slots as a dashed 1 du Hairline-18 % outline with "EMPTY SLOT" as a kicker, with no big numeral at 40 % grey.
  - Filters: limit the row width to 640 du, so the control's right edge is at label x + 600 instead of 1 030 du away.
  - Help panes: put DEFAULT and cvar 24 du under the body, not pinned to the bottom. Put the "8 of 8" line 24 du under the help text.
  - Demo detail: map plan banner (as in servers), then a 2x2 stat grid (MAP, DURATION, PLAYERS, SIZE). Drop FILE.

### 6. The primary-button glow reads as a dirty lime smudge, not light
- **Where:** play0, servers0/1, demos, hub.
- **What:**
  - START@1080: a lime haze off-centre to the lower right, at x 1500-1700, y 800-830.
  - JOIN: the haze rises over the roster's "+1 more" line (y 850-890). The same happens above PLAY DEMO and WATCH.
  - @720 it is a visible yellow-green blob at about (1100, 540) in play0 and (960, 580) in servers0. It bleeds onto text and looks like a stain on the slab.
- **Fix:**
  - Draw the glow as a 9-slice of the button's own rounded shape blurred by 24 du, centred on the button.
  - Signal at 14 % at rest and 30 % on hover or focus. Extend it at most 16 du beyond the button, never under text.
  - Alternatively, no glow at rest at all.

### 7. Hover is too weak for "animating styles on hover"
- **Where:** hub (m3_p0_00 vs m3_p0_06, m3_p1_00 vs m3_p1_03), and every list.
- **What:**
  - With the pointer on WATCH, nothing visibly changes in 240 ms: no lift, no glow change, no sheen. A 2 du lift is 1.3 px at 720p, which is invisible.
  - A row hover is a 3.5 % white wash, hard to tell from the 7 % selected wash. The text does not change.
  - The pointer stays an arrow over interactive elements.
- **Fix:**
  - Primary button hover: lift 3 du, fill to #D8FF5A, glow 14 % to 30 %, and one sheen on hover-enter (260 ms, 40 du band, white 25 %, 20° skew).
  - Secondary button hover: hairline 18 % to 40 % and wash 0 % to 6 %.
  - Row hover: wash 5 %, the row's secondary columns go from Ash to Bone, and a 2 du Bone-40 % rail grows from 0 % to 60 % of the row height. All in 120 ms; out in 180 ms.
  - Show a hand cursor over interactive items.

### 8. The grid is not one grid: panel tops vary, and focused items shift
- **Where:** hub, about, settings3, play0/1, servers0, settings3.
- **What:**
  - Content panel tops differ by screen: 281 on most screens, **337** for the hub list (its chips row sits outside it, while the detail panel starts at 281), **300** on about, **291** for the player preview.
  - Focused cards are drawn 3-5 px higher than their neighbours: EASY 287-704 against NORMAL 290-709, with the kicker at 324 against 328; save slot 01 at 287 against 290. There is no shadow change, so it reads as misregistration rather than a lift.
  - JOIN (889-940) and SPECTATE (891-942) have bottoms 2 px apart.
  - The swatch rows end at x 651, while the field above and the "Cobalt 13" label end at 661-663.
- **Fix:**
  - Every content panel starts at y 280.
  - Move the hub mode and time chips into the list panel's header row (y 280 + 24), with the table head under them, so both panels' tops match.
  - Focus never moves geometry: use the Signal outline and a 4 % wash only. If you want a lift, add a shadow (y +8, blur 24, Void 50 %) without moving the content.
  - Bottom-align button pairs.
  - Space the swatches so the 14th ends at the field's right edge: 32 du swatches and 7.8 du gaps for a 549 du row, or widen the field to match.

### 9. Unfinished data presentation
- **Where:** hub, settings2, servers0/1, demos.
- **What:**
  - Hub hidden scores are grey skeleton pills in every row, which read as "still loading".
  - The hub detail sets "red" / "versus" / "blue" as lowercase 26 du headings with no team colours and no roster.
  - The MODE column in mono reads "10N1 / 40N4 / 20N2": zero and O are confusable.
  - The controls show raw engine names: "GP_RTRIGGER", "GP_LTRIGGER", "UPARROW", "DOWNARROW", "MWHEELDOWN". The keycaps form a ragged right column, with first caps starting at x 985, 1022, 1047 and 1093.
  - "," and "." keycaps are unreadable at 720.
  - Roster team chips (CRIMSON, COBALT) are dark and translucent, almost invisible. Player chips draw as hollow outlines.
  - The "Invert mouse" help says "DEFAULT 0.022 / m_pitch".
- **Fix:**
  - Hidden score: "— : —" in mono Smoke, or a 16 du eye-off icon.
  - Hub detail: team names in title case with a 10 du team-colour chip and "VS" in NeoArc 20 du between them, plus a 4-line roster per side.
  - MODE: Manrope 750 13 du caps, or the 1v1 / 4v4 notation.
  - Humanize key names: ↑ ↓ ← →, Wheel ↓, RT, LT, Ctrl.
  - Use two fixed keycap columns, 120 du each and left-aligned, starting at panel right − 24 − 2×120 − 24; drop the "or".
  - Team chips at full colour as 10 du squares; player chips filled two-tone.
  - Show toggles' defaults as "Off" or "On".

### 10. Main-screen composition copies a known lobby, the motif is under-used, and the data screens are generic
- **Where:** main, and every data screen.
- **What:**
  - Main follows the Overwatch 2 lobby grammar beat for beat: logo top-left, a stacked heavy-italic caps nav on the left, one hero on a lit platform on the right, and info tiles along the bottom.
  - The type and palette are your own; the composition, the first thing seen, is not.
  - The plan layer prints "**APEX 96 / APEX 204 / APEX 210**", another game's name in the background.
  - The hero is small: about 360 du on a 1 080 canvas, inside a 560 du ring, with a 550 du dead gap between nav and hero.
  - At rest the spark is a stray cyan dot 28 px outside the ring's left node (760,475 against 788,482 @720).
  - Every other screen is a dark SaaS dashboard (mono kickers, pills, hairlines). It is competent, with no art.
- **Fix:**
  - Break the lobby grammar. Set the nav on the arc itself: each word +28 du in x per row, following the parabola that the trace draws, so the menu is the jump. Scale the hero to 520 du and let him overlap the card strip by 40 du.
  - Relabel the plan "H96 / H204", or use a small apex tick with a number.
  - Rest the spark on the ring node.
  - Give each data screen one art element: a huge outline section numeral behind the header (NeoArc 320 du, Bone 4 %, clipped by the tab rule), with the view's jump trace drawn through it on entry.

## Also wrong (smaller)
- **Quit modal:**
  - The backdrop looks dimmed by about 40 %, not the 60 % Void in the spec: the bottom cards' "fps5.mvd" and "18" stay bright.
  - Padding is 53 top, 48 left and 35 bottom @1080. Make it 48 all round.
  - The dimmed focus arc behind the modal is a third Signal object; hide it while a modal is open.
- **Main nav colours:** the idle words are a muddy grey (Ash at about 45 %) and QUIT is a dull maroon. Use Ash at 60 % and Ember at 55 %, and keep them clean, with no glow under them.
- **NIGHTMARE** is set smaller than the other three card titles (cap height about 78 %). Size the cards to the longest word, or use a 40 du card-number size everywhere.
- **Nightmare meter** is Ember. The spec reserves Ember for Quit, bad ping and errors; use Bone for all four steps.
- **"← MAIN" back control:** a 45 px gap between arrow and label, floating with nothing around it. Use an 8 du gap inside a hairline pill matching the search pill, aligned to the kicker baseline (y 128).
- **Servers selected-row rail** is Bone in BROWSE (servers0) and Signal in PLAYERS (servers1), with the list focused in both.
- **Servers empty state** (m2_p1_10): "Press SPACE to look for servers." centred in a 750x450 void, and the stat says "0 SERVERS · 0 PLAYING". Add a 64 du arc mark in Smoke, a 26 du heading, and REFRESH as the view's one primary (Signal) button; show the stat as "— SERVERS".
- **SERVERS ONLINE card** on main shows the placeholder "Open Servers to look for games". Card icons (arrow, play, person) are about 12 px.

## Keep
1. **The header system:** kicker, NeoArc title, mono statistic, and caps tabs with a sliding underline. "SERVERS 8 SERVERS · 18 PLAYING" is the strongest typographic moment after the main nav.
2. **Signal discipline:** lime appears only on focus and the one primary action. The STAY default in the quit modal (2 du Signal ring with a dark gap) is exactly right.
3. **The server table:** mono numbers right-aligned, player counts on the slash with a bold numerator, 64x4 capacity bars, and Tide/Amber/Ember three-bar ping.
4. **NeoArc Display and the fill-from-left nav word** (the PL|AY split in m2_p0_01): an original face and an original focus gesture.
5. **The hero on the ring:** SHIRT/PANTS callouts, Orchid back-glow and the Tide spark tail; also the two-tone swatch pickers with Bone selection rings on the player page.
