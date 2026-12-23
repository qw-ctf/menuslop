# NEO — art direction (v2)

## Concept: AFTERGLOW / THE ARC

The menu is the moment after the frag: the arena has gone quiet, the air still
warm. A near-black violet void is lit from below by a slow, breathing aurora
(ember, orchid, tide). Under everything lies the faint floor plan of an arena
that is on no real map, and over it the dotted traces of jump arcs — the
rocket-jump parabola is the menu's one motif: it is the mark (an arc through a
hoop), the focus marker of the navigation, the path the hero's spark flies,
and the trace that draws itself across the plan each time a view opens.
Content sits on dark, honest slabs with hairline edges. Display type is
NeoArc Display, the menu's own forward-leaning cut (12°) of an open display
face, wide and heavy like a launch; UI text is a calm grotesque; data is a
monospace like instrument read-outs. One acid-lime colour, **Signal**, marks
the focused element and the one primary action of a view — nothing else.
The player's own figure stands on a platform ring: the one warm, physical
object in a cool, graphic world. Motion is fast to start and slow to settle,
never bouncy.

Plan-stage mock-ups (v1, before critic round 0; superseded where this text
differs): `mockups\mock_main.png`, `mockups\mock_servers.png`,
`mockups\mock_player.png`.

## Palette

| Token | Value | Use |
|---|---|---|
| Void | `#08070D` | clear colour, deepest background |
| Night | `#100C1A` → `#07060B` | base gradient top → bottom |
| Slab | `#141120` at 92 % | panels (in game: 94 %) |
| Hairline | white 9 % / 12 % / 18 % | panel edge / control edge / keycap edge |
| Wash | white 3.5 % / 5 % / 7 % | row hover / field fill / row selected |
| Bone | `#F3EEE6` | primary text, titles, selection marks |
| Ash | `#B3ADC0` | secondary text, idle nav and tabs, bars |
| Smoke | `#8A849C` | kickers, column heads, hints (≥ 5.3:1 on slab) |
| **Signal** | `#C8F53C` | focus marker; the one primary action |
| Signal ink | `#0C0E05` | text on Signal |
| Ember | `#FF5A3C` | atmosphere; Quit, bad ping, errors only |
| Orchid | `#8A5BFF` | atmosphere only |
| Tide | `#3FD0FF` | atmosphere; good ping, connected; hero back-light and spark tail |
| Amber | `#FFB547` | mid ping, warnings, Quake high-bit name letters |

Rules: at most two Signal objects per view (focus marker + primary action).
Atmosphere colours never carry text. Player colours are the game's 14,
shown as two-tone chips (upper and lower bright quarter of each palette row)
with a 1 du Bone 20 % edge.

## Type

| Role | Face | Size du | Leading | Tracking |
|---|---|---|---|---|
| Main navigation | NeoArc Display | 48 | pitch 72 | 0 |
| Data-screen title | NeoArc Display | 48 | 0.92 | 0 |
| Card number | NeoArc Display | 40 | 0.92 | 0 |
| Wordmark | NeoArc Display | 20 | — | +0.06 em |
| Heading | Manrope 750 | 26 | 1.15 (30) | 0 |
| Button, tab | Manrope 750 | 16 | — | +0.10 em (caps) |
| Body | Manrope 600 | 18 | 1.45 (26) | 0 |
| Small | Manrope 600 | 15 | 1.45 (22) | 0 |
| Kicker | JetBrains Mono 500 | 13 | — | +0.10 em (caps only) |
| Data | JetBrains Mono 500 | 15 | 1.3 | 0 |

NeoArc Display is Unbounded 800 sheared 12° and renamed (OFL 1.1 allows a
modified, renamed version; `fonts/unbounded/OFL.txt`); Manrope and JetBrains
Mono are OFL too (`fonts/*/OFL.txt`). Glyphs come from pre-rendered atlases
(`gfx/neo/f/`) on a size ladder around each role at 720p, 1080p, 1440p and
2160p, so text is drawn 1:1 (snapped when within 7 %) at every common
resolution. Manrope text is never under 12 physical pixels and mono under 11,
so the Small and Data roles grow at 720p; layouts keep the slack for it.
Icons are never under 12 physical pixels (grown about their centre). Advances and kerning (40×40 classes from the fonts' kern
tables) are generated into `qc/fontdata.qc`; pens snap to whole pixels. Text
is never scaled in an animation. Quake names: high-bit letters are drawn as
plain letters tinted Amber; Quake's brackets, digits and dots map to glyphs.

## Grid and spacing

- 1 du = 1 px at 1920×1080; `du = min(height/1080, width/1600)`. Canvas 1080 du
  tall, ≥ 1600 du wide; the layout lives on a stage at most 1920 du wide,
  centred: extra width at 21:9 goes to the outer margins, where the aurora is.
- Base step 8 du; spacing 4, 8, 12, 16, 24, 32, 48, 64, 96.
- Margins 112 du left/right (more past the 1920 du stage); top bar at y 50;
  hint bar baseline at H − 60.
- Rows: each takes its half of the gap to the next for the pointer, so no y
  falls between rows; text 16 du right of the rail (32 du into the slab) in lists and forms
  alike, values ending 32 du before the slab's edge; rules run with the text
  column. A slab's toolbar (the Hub's chips) sits at the 32 du padding, its
  rule 16 du under it, column heads 24 du under the rule.
- 12 columns, 24 du gutters (column ≈ 115 du at 1920). Lists 8 columns,
  detail 4 (servers: 112–1235 / 1259–1808).
- Data screens: kicker y 128 (the ← MAIN link on its baseline), title baseline 186, tabs baseline 236, content
  from y 280 (header 200 du).
- Radii: panels 14, controls 12, chips pill, rows 10, swatches 9, keycaps 6.
- Rest positions snap to physical pixels; a moving element stops moving when
  less than 0.5 px remains.

## Component library

- **Top bar**: mark (a jump landing in a flat ring) + `QUAKEWORLD` wordmark + `ARENA
  CLIENT` kicker; right: connection chip (dot Smoke offline, Tide connected,
  Amber demo), player chip (two-tone colour chip + name), clock.
- **Header**: kicker = parent section (`MULTIPLAYER`), title = view
  (`SERVERS`), statistic in mono on the title's baseline; the search pill (40 du) centred on
  the tab labels' line, at the same place on views without tabs.
- **Tabs**: Manrope 750 16 caps; active Bone with a 2 du Bone underline that
  slides between tabs (220 ms); the underline turns Signal only while the tab
  row has keyboard focus.
- **Slab panel**: radius 14, Slab fill, hairline 9 %, a 1 du Bone 6 % top line,
  a wide soft shadow.
- **List row**: 44 du; hover wash 3.5 % (never more) and a 2 du Bone 30 % rail
  preview; selected wash 7 % + 3 du Bone rail;
  the focused row's rail is Signal. Numbers right-aligned in mono; player
  counts aligned on the slash.
- **Capacity bar**: 64×4 du, Ash 70 % fill; full = Bone 55 %.
- **Ping**: three bars + ms in the server list; elsewhere the ms alone, in the
  same colours: Tide < 50, Amber < 100, Ember above.
- **Primary button**: Signal, Signal-ink caps label and arrow; hover lifts
  3 du, brightens to `#D4FF55` and grows a light along its bottom edge (added, a lime greener than Signal so it stays
  light over the violet, 70 % of its width and 24 du deep, even along its length, peaking near 28 % at the edge, inside the slab's padding;
  where light is not added, a 1 du Signal 35 % ring instead of a wash); a
  sheen (a 24 du band leaning 12° with the type) crosses it once each time it
  comes on, fading out 18 % from each end. On a view's entry it comes last:
  once its slab is 80 % in, a 200 ms wipe at full strength (24 du in at
  once, the 12° feathered edge), the sheen crossing it once as the wipe ends
  (140 ms after the wipe starts, 180 ms across);
  on exit it goes first, so the lime never shows without its slab and never
  half-faded.
- **Slab**: solid within about 120 ms of its entry, its content fading in on
  top, so content never sits on glass.
- **Secondary button**: hairline 18 % outline, icon + caps label; hover wash.
  A destructive one (QUIT) keeps a 1 du Ember 60 % edge and an Ember icon at
  rest, its label Bone; hover adds a 12 % Ember wash.
- **Stepper**: a fixed 136 du slot ending on the value column's edge, the
  chevrons' ink at its ends and the value centred between, so nothing moves.
  A setting that applies only while another is on is drawn in Smoke, its
  chevrons at 45 %, and can still be set ahead.
- **Lists that scroll**: the next row is drawn at 35 % under the slab's
  padding; when less than 24 du would show, the list shows a row fewer.
- **Colour chips**: one shape everywhere, a two-tone bar: 10×16 in rows and
  chips, 14×22 in tiles and the scoreboard row (a team's in its one colour);
  frags are never drawn on it.
- **Focus on a secondary button**: one 2 du Signal edge in place of its
  hairline.
- **Sort arrow**: label then arrow, ending on the values' edge, at least 8 du
  and 6 px apart.
- **Wipes with a leaning edge** (nav fill, titles, primary buttons): 3 du
  bands, each solid up to its edge, then a ramp of pixel-wide slices over 6 du;
  every clip is passed a quarter pixel inside its whole-pixel rectangle, so
  slices neither overlap nor leave a seam under any scissor rounding.
- **Sliders**: the knob's travel is inset by its radius, in rows and in the
  help pane; the pane names the default under its tick (mono 13 Smoke) where
  it clears the ends' labels.
- **Keycaps in a row**: right-aligned as a group: the last key ends on the
  value column's edge, `or` 12 du left of it, the first key 12 du left of `or`.
- **Text field**: Slab 92 % under a 5 % wash, hairline; focused = 2 du Signal
  edge and "Enter to edit" in Smoke 16 du from its right edge; editing = the
  edge and a caret.
- **Toggle, slider**: one Bone knob in every state (a toggle's knob has a 1 du
  Void 30 % edge); ON fills the track Ash 70 %, Signal only when focused; OFF
  is the field fill with a hairline.
- **Stepper chevrons**: Ash 80 % idle, Bone when focused.
- **Chip**: idle hairline 12 %; selected Bone 12 % fill, Bone 40 % edge, Bone
  label (solid Bone is kept for the help pane's value read-out only, NeoArc 36 as
  the detail slabs' values).
- **Slab padding**: 32 du on every side; a slab's action row ends 32 du above
  its bottom edge.
- **Swatch picker**: 14 two-tone 32 du squares, the row inset 5 du so the
  selection ring ends on the column's edge; selection = 2 du Bone ring with
  a 2 du Void gap; Signal ring only on the focused picker's selection; hover =
  Bone 30 % halo (no scaling).
- **Keycap hint**, **toast**, **modal** (panel rises 12 du, content fades at
  final size; backdrop dims to 95 % Void). A busy toast turns a ring of dots
  once per 1.2 s and, answered, swaps it for a check and its count in place.
- **Dots**: a small dot is one picture per pixel size, drawn 1:1 on whole
  pixels, so a dotted line keeps one shape.
- **List end**: a list ending well above its slab's bottom is closed by a fall
  of one shape (the run twice the drop, at least 120 du of drop, else nothing;
  on the list's column edge where the run stays within 1.8 to 2.2 drops):
  a dotted Smoke 35 % arc from a ring under its last row to a cross at the
  slab's inner bottom-right corner, drawn on over 900 ms.
- **Strokes** of a jump are beads one physical pixel apart at any position, so
  they read as lines at every size; dotted parts are whole-pixel dots.
- **Cursor**: own picture (`gfx/neo/cursor*.png`), hardware cursor where the
  client supports it; no trailing ring. Arrow and hand are drawn as the line
  icons are: a dark fill, a 2.2-unit Bone line round it (the hand's folded
  fingers as lines), a 1-unit Void 60 % edge outside; no Signal.
- **Icons**: 41 line icons on a 24-unit grid, 1.9-unit strokes (play is an
  outline too); at 12 and 13 px the person, the arrows, play and film are
  hand-set on whole pixels (a 4 px head 1 px clear of the shoulders, a 2 px
  arrow head, play's upright on a whole column, film's frame and uprights 1 px); the mark is
  heavier (2.4): a launch dot 1.5 times the stroke, a steep jump, and a
  landing in a flat 2.5:1 ring, the arc in front of its far rim.

## Motion language

- Curves: enter expo-out, exit quad-in, moves cubic in-out. No overshoot.
- Hover 120 ms in / 180 ms out; focus move 160 ms; tab underline 220 ms.
- View change: the old view fades and drifts 16 du (left when going deeper,
  right on Back, by index direction between tabs) over 100 ms, cubic out, so
  it is below 1 % by 80 ms; leaving the main screen, the chosen word holds
  for 40 ms and goes first (gone by 100 ms), drifting 16 du up towards the
  title, the marker sending one Signal ring out 16 du past itself (60 % to 0,
  160 ms, expo out), hint bar included, its figures frozen; the new view starts at 50 ms, header, tabs, the first panels and the hint bar together under the old view's fade, so no frame is empty (its title, coming from the main screen, at 100 ms, after the word): title (and its statistic, in the same wipe) revealed by a
  220 ms wipe whose edge leans 12° and is feathered over 6 du, as the nav fill, panels rise 24 du and fade in over 320 ms (expo out) with a
  25 ms stagger; settled within 600 ms; a toast waits for the panels. The
  model never fades by alpha: it darkens with its view. Letter-by-letter rise
  only the first time the menu opens.
- Background: on each data view's entry one jump trace draws itself across the plan
  (clip wipe, 900 ms), and the view's own jump (2 du Bone 18 %, ring to cross)
  draws on over its header numeral, from the numeral's left foot to 24 du
  before the search column, apex at y 104, its ring and cross 8 du above the tab rule;
  its rise dotted like the fall, solid only in the last 48 du before the apex, so it
  never reads as a slash through the numeral. Aurora re-poses over 2.4 s (cubic in-out, ≤ 15 % of the
  width).
- Main navigation: the focused word fills Bone from the left (160 ms) over
  the idle word (Ash 84 %), its edge leaning 12° with the type and feathered
  over 6 du; nav indices Smoke, ABOUT at the idle words' Ash 84 %, so no small
  label outshines an idle word; a Signal ring marker travels the arc to the
  focused dot in 160 ms, cubic out, landing with the word's fill, and the dots behind it light Ash; the description slot by the
  launch point never stacks two texts: the old one rises 4 du and fades out in
  60 ms (quad in), then the new one rises 4 du into place over 120 ms (expo
  out) and settles with the marker. The dotted trace leaves out its dots within
  9 du of a stop and within 16 du of the marker.
- Hero: ±28° yaw sway on a 16 s period around a three-quarter rest; drag to
  turn with a 350 ms inertia half-life; a Bone spark with a Tide tail flies the
  main arc from the launch to his feet every 6 s and lands in a Tide flash.
- Server list: new rows fade in over 120 ms; re-sorting at most once a second;
  the selected row stays selected.
- Sounds: hover tick at most once per 60 ms, none while scrolling.
- Reduce motion (`neo_reducemotion 1`): only 120 ms cross-fades; backdrop and
  hero still.

## Background and atmosphere

1. Base gradient (`bg/base.png`, dithered).
2. Aurora: four soft orbs (`bg/orb.png`) in Ember, Orchid, Tide drifting on
   40–70 s paths; additive where the client draws additively, otherwise
   alpha-blended with tints pre-scaled for it; every view keeps aurora on about
   a quarter of the screen. The Ember orb's dim end is warm magenta (hue about
   345°) on every screen, never rust; on data screens, where it is the light that
   shows round the slabs, it is twice as strong.
3. Arena plan (`bg/plan_*.png`, 1:1 lines per scale) at 6 %; on data screens
   it and the traces fade out across the header band (clean above y 226; over
   the content columns clean down to the slabs, in the outer margins a ramp
   from 226 to 274), so titles and tabs sit on clean ground; the masks are whole
   from a view's first frame, the main screen's and the data screens' cross-fading; the entry trace keeps below
   y 274 there; neither shows under the slabs or in their gutters (the content
   box grown by 24 du). On the main screen the plan fades out over the
   navigation column (x < 700, ramp to 780).
4. Jump traces (`bg/arcs_*.png`) at 10 %, one drawn on per view entry; none on
   the main screen, whose own arc is the only one there.
5. Vignette (`bg/vignette.png`).
6. Content.
7. Grain (`bg/grain.png`, 512² at 1:1, 2 %, re-offset at 24 Hz).

In game: 70 % Void wash + vignette over the game; no aurora.

## 3D elements

- Hero (main screen, player page): player model in the player's colours,
  520 du tall on main, 340 in the player preview (less where the slab is
  short or narrow: the preview's apex 48 du under the kicker line, its ring's
  ticks 32 du above the slab's edge, centred in what is left); stand frames looped with
  lerp; warm key from camera-left over a cool violet fill (custom lighting
  where the client supports it; the model fades by darkening, never by
  alpha); Orchid back-glow (600 du, 35 %) with a smaller
  Tide glow behind the far shoulder; a contact shadow of two wide layers (80 %
  and 90 %) and a solid Void core under the boots.
- Platform ring in two halves around the scene (back half before, front half
  after) so he stands inside it.
- Callouts for shirt and pants pinned to the ring's left and right ends.
- Without menu-scene support: the same ring, glow and callouts around a 2D
  stand-in figure drawn by tools/art.py, its shirt and pants layers tinted
  with the player's colours.

## Screens

**Main** — the jump arc is the layout: it launches at the bottom left (x
MARGIN, y 900), peaks at y 172 and lands at the hero's feet (x 60 % of the
width, y 868), its last 60 du drawn over him, ending on the centre of the
landing mark. PLAY, SERVERS, DEMOS, HUB, SETTINGS, QUIT (NeoArc 48, 80 du
apart) sit on dots along the rising branch, so they step left as they go down;
ABOUT is a small seventh stop. Each dot carries its index ("01".. "07"),
24 du from it, clear of the marker's ring. The arc keeps its shape on any
screen: its run stays within 15 % of its 16:9 proportion, the hero moving
rather than the arc stretching. One
description slot by the launch point. Hero on his ring with SHIRT and PANTS
callouts, and the arc's landing as a 120×30 du dotted Tide 70 % ellipse (a
68×17 Tide 25 % one inside; dots at one pitch by length, 32 and 24) with the ring's foreshortening and a cross laid flat, on the ring's floor in front of his
boots, where the spark's flash shows. On the player page the preview's arc
launches from the ring's left end and lands on its right end. A right column of three
340×104 tiles, their content block centred (18 du from each edge; an empty one says so quietly in Ash, never a bare dash): SERVERS ONLINE, LATEST DEMO (plays on
Enter), YOU (opens the player page). Taller screens centre the
composition vertically. Below 1760 du of width the hero is 440 du (his ring
with him) and stands at least 64 du clear of the tiles.

**Data screens** — kicker, title (NeoArc 48) and statistic share one
entrance; a large outline numeral of the view (01–07, Bone 6 %, at most 148 du tall so
it starts below the top bar's band) stands in the header's empty middle, ending against the search column and clear of all text;
all content panels start at y 281 and reach the bottom margin.

**Play** — NEW GAME: four skill cards that fill the page to the START row;
the names share one size, the largest of 40, 34 or 30 du at which every name
with its shear's overhang fits the inner width, and the copy one size, 18, or
15 on all four when a line would wrap; each with a 4-step Bone meter (NIGHTMARE's fourth step Ember) and the family of four jumps,
each a fixed shape (height 0.34 to 0.85 of a shared run, fitted to the card
and centred, spare width as margin): the card's own is a
2 du stroke whose tail fades towards the launch, its fall dotted at 50 %, the
others dotted on a 10 du pitch at Bone 14 %, left out within 40 du of the shared
launch and landing; an APEX read-out (mono 13 Smoke) 16 du right of the card's
own apex, 4 du above it; where the page is taller than the cards need (copy, 64 du,
the family), they take only that from the content start, START under them and the spare
height under START;
NIGHTMARE's apex sits 64 du under the text; the focused card has a
Bone spark at its apex. LOAD and SAVE: a 4×3 grid of slot slabs filling the
page; empty slots say "Empty" or "Save here". With nothing to pick, LOAD and
SAVE show one empty-state slab, a faint arc over its message (the group
centred, lifted 12 du), whose NEW GAME button takes focus. Card copy fits one line at every size.

**Servers** — tabs BROWSE / PLAYERS / FILTERS; search pill; table NAME / MAP /
PLAYERS / PING (the tab rule ends 24 du before the search column); detail
slab: name (Manrope 750 26/30), address, and under it the rules line in
Manrope 15 Ash, sentence case (Fraglimit 150 · Timelimit 20 · KTX; a limit of 0 is left out), MAP and PLAYERS in NeoArc 36 between
two rules (the second column on the slab's mid-line, as on Demos and Hub), roster grouped by team with team totals (one 28 du pitch from a header
to its players and between players; it fills to 32 du above the buttons, then
"+ N more"), JOIN (primary), WATCH/SPECTATE (as wide as its content and 20 du
either side, JOIN taking the rest); ADD SERVER modal.
FILTERS: the form, then the first servers through the filters, live; the right
pane stacked from the top: the focused filter's description, 32 du, a rule,
IN FORCE (what the filters leave out, in words, the focused filter's line
lit); SHOWING and REFRESH LIST pinned to the bottom. While answers may still
come (40 s after a refresh, 10 s after the known servers or the rows last
grew; a client can take half a minute) an empty list shows a spark flying a
small dotted arc over "Asking N servers" ("Asking the masters for servers"
while none are known) and "Rows appear as servers answer."; only after that
"No servers match" (servers known) or "No servers found" (none known).

**Demos** — list (name, size, age) + search; detail slab: name, kind, the
library on a time line (a tick per demo, the selected one lit, first and last
month at the ends, the count; when there is room it grows into a histogram of
the library by stretch of time: bars standing on the axis, square-root
heights of 4 du at least, Ash 45 %, this demo's bar full Bone under a mono
THIS DEMO, kept inside the inset's content edges at every size; no mark below the axis; a
library older than two years spreads its last year over the bins and gathers
the rest in the first, labelled Before <month year>, cut at full height with
a break when it outgrows the rest: two 1 du cuts leaning 12°, 4 du apart, 24 du
under the bar's top, their edges shaded by coverage), then SIZE / FORMAT
and RECORDED, PLAY.

**Hub** — mode chips inside the list slab; match list (WHEN and MAP in mono,
MODE in Manrope caps as the chips spell it, Smoke where the 12 px floor enlarges
it, MATCH 24 du after the widest mode as drawn, at every size; MAP right-aligned 24 du before SCORE's 96 du column so the two read
together; the list at most 1240 du wide, the rest of a wide screen going to the
detail; scores hidden until S); detail slab: a lockup of two cards on the
slab's column with a 64 du gutter, VS as a spaced mono label (15, +0.2 em) Bone 60 % in the gutter on
the names' line (168 du tall, up to 200 where the screen has the height), both names
at one size, the largest at which each fits 72 % of its card; each lit from the top by its side's colour (14 % falling
to 4 %, a 1 du 35 % top edge; side colours of one lightness): a bar as wide as the name,
the name in NeoArc caps stepping 40 to 24, and the
score's slot (NeoArc 40; while scores are hidden a 24 du eye struck through, Ash 45 %); then WHEN / MAP / SERVER / MATCH TAG / RECORDING / DEMO ID, and
WATCH: download progress, then playback. Time chips wrap to their own row when
the two chip groups would touch.

**Settings** — tabs VIDEO / AUDIO / CONTROLS / PLAYER; statistic "N OPTIONS";
rows hidden for cvars the client lacks. Help pane, stacked from the top: the setting's name and
description, 32 du, a rule, then its value drawn out (a slider's value large,
then its range as a jump up to 160 du tall across the pane, launch ring at the
low end, landing cross at the high end (hidden while the spark is on it), dots
lit up to the spark at the value, the default an 8 du Smoke tick under the
floor with its value under it, each end's label centred under its marker; a toggle's OFF/ON switch over the same jump,
whose spark travels to the landing and is ringed in Bone when ON; every choice with the
current one marked; or the bound keys as large keycaps), then, pinned to the bottom, the default and the cvar. CONTROLS: actions
with keycaps right-aligned on the value edge, Enter binds
(modal), Backspace clears; a list that scrolls shows the next row faded under
the slab's padding. PLAYER: the
form on a slab in columns 1–6, at most 880 du wide (name, team, shirt and
pants swatches spread so the last ends on the column's edge, their read-outs
right-aligned to it, AS OTHERS SEE YOU as a scoreboard row, the note 24 du
under it), the preview
stage in the rest of the width.

**About** — two slabs set alike in Small 15/22 and stacked by content with
one 24 du gap between entries, as tall as the taller needs (the spare height
at the bottom): THE MENU / MOTIF / KEYS (the keys drawn as large keycaps:
the arrow cluster, ENTER, ESC, TAB, each named under it; the mouse note on the
keycaps' row, centred on them, 32 du after TAB, under the keys where the slab is too narrow), and the typefaces (each licence's
name on its own line, never broken; the note on where the licences are after
a hairline with 24 du either side, at every size); THE ARC: a row of hops from 48 du after its text to the content edge, in the main arc's proportions (rise
about 0.6 of the width, each at least as wide as its end labels and 32 du, 24 du between one's landing
and the next launch), an odd count across the slab, the middle one lit (its fall dotted at half strength) and labelled
LAUNCH, APEX, LANDING. **Quit** — modal `LEAVE THE ARENA?`: 80 du of top padding, kicker to
title 16 du, title to line 20 du, the buttons 40 du below; a hop from the kicker
(Bone 30 %, ring to cross, 160 du run, 56 du rise: EASY's shape) over the title;
QUIT (destructive: Ember edge and icon) / STAY (default).

**Words** — one date style everywhere: "Today 19:32", "Yesterday 18:41",
"Fri 19:21" within a week, "19 Dec 19:21" within the year, "19 Dec 2025"
before; relative ages only in the Demos list's sortable column. Wrapped text
never ends on one word alone.

## Technique per effect

| Effect | Technique |
|---|---|
| Text | `drawsubpic` from glyph atlases, tinted |
| Nav glow | blurred glyph atlas, faded with the fill |
| Rounded rects | corner discs per physical radius + `drawfill` |
| Shadows | 9-slice of a blurred box |
| Reveals, wipes | `drawsetcliparea` |
| Aurora, button light | `drawpic`/`drawsubpic` with flag 1 (additive) while `neo_additive` is on; alpha-blended tints otherwise |
| Grain | 1:1 tiled `drawpic`, jumping offset |
| Hero | `clearscene`, `addentity`/`addentity_lighting`, `colormap` 1024+, `renderscene` |
| Cursor | `setcursormode(1, "gfx/neo/cursor48.png", hotspot)` |
| Captures | `neo_clock` freezes the clock, F10 steps it; `neo_cursor` fakes the pointer |
