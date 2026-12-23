# NEO menu: critic round 2

Judged against `ART_DIRECTION.md` (v2). Captures examined:

- 1920x1080: `r2_1080_` main, play0, play1, servers0, servers1, servers2, demos, hub,
  settings0, settings2, settings3, about, main0quit.
- 1280x720: the same thirteen as `r2_720_`, with 1:1 and 2x crops of every small-text area.
- 3840x2130: `r2_2160_` main, servers0, settings2, hub, with 1:1 crops of the top bar, hero,
  hint bar, cards, table rows and detail slab.
- Motion: `sheet_r2m2_p1` with full frames `r2m2_p1_00..14` (main to servers after Enter),
  and `sheet_r2m3` with `r2m3_p0_00..06` (row hover) and `r2m3_p1_00..08` (WATCH hover),
  plus pixel diffs between consecutive frames.

Crops are in `scratchpad\neo\critic2\`. All coordinates are pixels in the named capture.

## Scores

| Criterion | Score |
|---|---|
| Typography | 8 |
| Hierarchy | 7 |
| Spacing and grid | 7 |
| Colour | 7 |
| Originality | 7 |
| Motion | 6 |
| Consistency | 7 |
| Legibility 720p | 7 |
| Legibility 1080p | 8 |
| Legibility 2160p | 9 |
| Polish | 6 |

**Verdict: FAIL.** Six criteria score below 8.

## Ten worst flaws

1. **Signal is used for more than focus and the primary action.**
   - `r2_1080_settings2`: the value "ON" is set in huge Signal display type at (1291-1385, 800-845). With the Signal toggle (1155-1199, 373-396) and the Signal rail (128, 373-396), that makes three Signal objects. The lime "ON" is the brightest thing on the screen and pulls the eye away from the focused row.
   - `r2_1080_about`: the "APEX" label and its dot are Signal (1113-1147, 752-778), on a view with no focus target at all.
   - `r2_1080_main`: about 25 lime dots trail from the focus node (337, 393) down to (125, 880).

   Fix: draw the NOW value in Bone. Draw APEX in Smoke with a Bone dot. Draw the nav trail in Ash, with only the active node in Signal.
2. **The arena plan shows through content surfaces.**
   - `r2_1080_play1`: slot 02 has a plan circle and the "T+0.61" label sitting on its numeral (415-475, 320-345). Slot 09 has the bar glyph inside it (890-940, 505-550).
   - `r2_1080_settings3`: a plan circle and "T+0.63" are visible inside the NAME field (415-460, 322-346), and "H210" sits on the TEAM field's top edge (478-505, 446-456). The same happens at 720 (280, 218).
   - The empty slots are also nearly invisible. The numerals measure (65,62,75) on (22,18,28), which is 1.8:1, and "Empty" is 2.5:1.

   Fix: give slots and form fields the 92 % Slab fill, and put the PLAYER form on a slab like every other tab. Mask the plan labels under any content rectangle. Raise empty-slot text to Smoke, and add one empty-state line ("No saves yet").
3. **The view change has a muddy, near-empty beat (`r2m2_p1_03`/`04`).**
   - The old nav and cards are at about 10 % and drift under the new header (360-640, 290-740), while the new view is only about 20 %: a lone dim "S" (112-152, 170-208) and a faint statistic. For that moment neither view is readable.
   - The "Asking the masters for servers" toast (1520-1808, 995-1032) is already at about 90 % (221 of 242) while everything else fades.
   - The next distinct frame (`05`) is already about 95 % settled, with panels 5 px from rest.
   - Frames 03/04 and 05/06/07 are pixel-identical, so no capture shows the 220 ms title wipe or the 30 ms panel stagger in progress.

   Fix: start the new title wipe and the panels while the old view is still above 30 %, so the two overlap readably rather than both being faint. Put the toast on the stagger. Make sure the wipe spans at least four frames at 20 Hz.
4. **The detail slab does not track the selection, and changes style between tabs.**
   - `r2_1080_servers1` (PLAYERS tab): the focused row is "Quill · Loopback Arena | Duel" (128-1218, 390-433), but the detail slab shows "Loopback Arena | 4on4 #1" and a roster without Quill (1291-1776, 335-870). The 720 capture has the same mismatch (860, 235).
   - The team headers change style. In `r2_1080_servers0` and `r2_720_servers0`, CRIMSON and COBALT are tinted Manrope caps with an outlined chip (1311, 609). In `r2_1080_servers1` and `r2_2160_servers0` they are grey mono with a dim filled chip (1309, 609).

   Fix: make the detail follow the focused player's server and mark that player in the roster. Pick one team-header style.
5. **The idle main navigation reads as disabled.** In `r2_1080_main`, the idle words (DEMOS at 330-555, 452-492) render at (98,95,99) on (26,22,31). That is 2.8:1 and well below the specified Ash `#B3ADC0`. Five of the six main choices look greyed out, and the same holds at 720 (170-380, 300-440). Fix: draw idle words in true Ash, about 7:1, and let the Bone fill and the arc marker carry the focus.
6. **Several screens are top-heavy, with dead zones.**
   - `r2_1080_play0`: the content ends at y 716, leaving about 280 px of bare background above the hint bar.
   - `r2_1080_play1`: the slots end at y 603, leaving a 400 px void.
   - `r2_1080_settings0`: the detail slab is empty from y 440 to y 760.
   - `r2_1080_hub`: the detail slab is empty from y 750 to y 885. It holds only the lowercase "red" and "blue" with mismatched bars (a maroon bar at 1293, 393-418 against a saturated blue bar at 1293, 470-497), and an orphaned "VS" at (1760-1776, 440-452).

   Fix: size the cards and slots to the canvas, or centre the block vertically. Give the Hub detail a roster per team under a centred VS lockup. Fill the settings detail with a live preview or the related options.
7. **The hero looks like a raw asset, not "the one warm, physical object".** The figure in `r2_1080_main` (1030-1250, 400-900) is evenly lit. No pixel on it has a Tide hue: a scan of `r2_2160_main` (2050-2550, 780-1800) found no rim at all. There is no directional warm key, and the contact shadow is barely visible: (16,12,26) under the feet against (27,17,41) elsewhere on the ring floor. At 2160 the skin texels show as blocks (crop `m2160_hero.png`). Against the crisp vector UI, it reads as a pasted sprite. Fix: add the specified rim pass and a warm key from camera-left, bring the shadow to Void 70 %, and grade the model slightly darker so it sits inside the glow.
8. **The hover states have rendering faults.**
   - WATCH sheen: the sheen is not clipped to the rounded corners. It paints a grey-white square into the transparent corner outside the radius, lower-left in `r2m3_p1_03` (1281-1292, 928-940) and upper-left in `r2m3_p1_04` (1281-1292, 888-898).
   - WATCH colour: on hover the fill fades from (197,241,61) to (207,245,90). The one vivid colour turns paler exactly when it should intensify, and no glow growth is measurable under the button.
   - Row hover (`r2m3_p0_01..06`): it adds a 3x12 px grey stub at the row's left edge (128, 508-520) that reads as a stray tick.

   Fix: clip the sheen through the corner masks, keep the Signal hue (or deepen it) and grow the glow, and drop the stub or make it a full-height rail.
9. **The server list empties and reshuffles in front of the user.**
   - `r2m2_p1_10`/`11` show 8 rows in one order (Duel 2, Far Away, 4on4 #2, CTF, ...).
   - `r2m2_p1_12` shows a single row (128-1218, 345-388) while the header still says "8 SERVERS".
   - `r2m2_p1_13` shows 8 rows again in a different order, every ping "-".

   Arrivals over time are data, but a list that collapses to one row and re-sorts within 150 ms is flicker, and the art direction promises at most one re-sort per second. Fix: keep the current rows until the new answer set replaces them, and animate re-sorts as row moves, throttled to 1 s.
10. **The "map" and "format" banners are noise that collides with text.**
    - `r2_1080_servers0`: the banner (1283-1784, 407-503) is a generic crop of the background plan, not dm3. A plan line runs into the baseline of "dm3" (1283-1410, 485), and the dotted arc grazes its left side (1360-1430, 410-500). The 2160 crop shows the same.
    - `r2_1080_demos`: a plan "x" sits on the "F" of FORMAT (1296-1310, 417-430), and the same happens at 720 (862-872, 280-290). The banner only repeats "QWD", which the file name already says.

    Fix: draw a real per-map plan or a clean abstract band, with a text-safe zone behind the label. On Demos, replace it with something informative, such as duration or the map.

## Keep

1. The type system: the forward-leaning NeoArc Display titles, Manrope body and JetBrains Mono kickers and data. It is crisp at 720, 1080 and 2160, and at 2160 it is the best-rendered part of the menu.
2. The main screen's diagonal nav on the jump arc, with numbered nodes, the Signal focus node and the description line ending in the spark. It is the menu's signature and owes nothing to any game's layout.
3. The skill cards, whose dotted arc rises with difficulty, together with the 4-step meter (Amber only on NIGHTMARE).
4. The server table craft: player counts aligned on the slash, the capacity bar, three-bar ping in Tide, Amber and Ember, and right-aligned mono numbers.
5. The shared chrome on every view: top bar, header (kicker, title, mono statistic), tab underline, keycap hint bar, 112 px margins and the 8/4 list-and-detail split.
