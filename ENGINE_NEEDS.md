# What NEO needs from ezQuake's menu VM

Checked against the ezQuake builds of branch tips 5f4467b9 and 5fac10bb,
copied to the scratch folder and run unchanged at 1280x720 and
1920x1080. `menu_neo probe` (or `+set neo_probe 1` where the command line is
read before the menu starts) prints every declared builtin the engine lacks,
by number or by name, then the scene and switch state: FTE lacks none of the
118, ezQuake lacks one (below). All views draw in ezQuake. The Hub list
(`uri_get` + `json_*`), the demo download (`fopen`/`fwrite`) and its
`playdemo` work there too.

The scene path is on in ezQuake (`scene_ok` 1): the player model draws on
the main screen and the Player page, turns and animates, and `colormap`
1024 + shirt * 16 + pants gives the chosen colours (measured with shirt 4,
pants 12). The menu resets the clip area before `renderscene` and sets its
own again after it, so neither engine's handling of the clip around a scene
matters. The model fades by darkening: `colormod` where the lighting builtin
is missing (ezQuake honours it), scaled light levels where it is there.

## Missing builtins

| Builtin | What it would give | Fallback now |
|---|---|---|
| `addentity_lighting` (by name) | A warm key light from camera-left over a cool violet fill on the hero, so he sits in the scene's colour. | `scene_lit` is false, so the hero is added with `addentity` and lit by the engine's default model light. |

## Fallbacks, now switchable and no longer needed

One cvar, `neo_fallbacks` (default 1), switches all three in draw.qc:
`Fill_V` draws every fill as a `drawsubpic` of `gfx/neo/fx/white.png`, and
`Sub_V`/`Pic_V` add 0.00001 to source rectangles. With `neo_fallbacks 0`
they are plain `drawfill`, `drawpic` and `drawsubpic`.

Measured on 5f4467b9 at 1280x720 (canvas 800x450), seven screens (main,
play, servers, demos, hub, controls, player) with the fallbacks on and off:
every pixel within 3 levels of the other run, except the clock's minute,
the Hub's relative times and the background trace that runs on view entry,
which are time-driven. Hairlines, rounded corners and atlas glyphs are the
same both ways, so the rounding and truncation the fallbacks covered are
gone. Captures: `e5on_*.png`, `e5off_*.png` and `diff_e5_*.png` (difference
times 8) in the scratch `neo\shots` folder.

Additive drawing (flag 1) no longer depends on the engine: `neo_additive`
(default 1) alone decides, read once a frame into `add_ok`. It is used for the
background's light orbs and the primary button's hover light.

Additive light now matches. With 5fac10bb and the clock frozen (`a6f_*` FTE,
`a6e_*` ezQuake, About and Hub at 1280x720, Hub at 1920x1080 with the pointer on
WATCH): the mean of three background areas lit by the orbs differs by at most
1 level, and the band under the hovered WATCH button by at most 1 level.

## Behaviour that still differs

| What | Visual effect | What the menu does |
|---|---|---|
| Picture edges: ezQuake repeats a texture at its edges, the reference clamps. | A stretched picture whose opposite edges differ picks up half a texel of the other edge. | `Pic_Stretch` insets the source by half a texel (size from `drawgetimagesize`); used for the base gradient, the only stretched picture with differing edges. The orb, glow, halo, shadow, spark and vignette pictures have matching edges. |
| ezQuake's 2D drawing is about 0.16 % taller than FTE's: rows match at the top, then sit 1 px lower from about y 300 and 2 px lower past about y 940 at 1920x1080 (1 px lower from y 310 at 1280x720); columns match. Measured on the frozen Hub and About frames. | Half the screen is one pixel lower than in FTE; hairlines and glyphs stay crisp, so nobody would see it without a diff. | Nothing in the menu; reported for the engine. |
| A negative size on one axis: the reference draws nothing, ezQuake mirrors. | None in the menu. | Every drawing helper returns at a size of zero or less, and clip sizes are clamped at zero. |
| The engine draws the module's cursor picture at the real pointer itself. | Same as FTE for a user. The test harness's fake cursor is a second pointer in captures only. | None needed. |

## Not needed

The probe found no other missing builtin. Text, clipping (`drawsetcliparea`),
the scene builtins (#90, #91, #200, #300, #302, #303, #304),
the server browser builtins, `search_*` with file times, `strftime`,
`cvar_description`, key binding builtins, `uri_get`, the JSON builtins and
`fwrite` all behave as in FTE for what the menu does with them.
