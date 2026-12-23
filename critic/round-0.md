# Critic round 0 — the plan (ART_DIRECTION.md v1 + three mock-ups)

Fresh critic (Opus), given only the direction document, the three mock-ups and
the user's request. Verdict **FAIL**.

| Criterion | Score |
|---|---|
| Typography | 5 |
| Hierarchy | 5 |
| Spacing and grid | 5 |
| Colour | 4 |
| Originality | 4 |
| Motion (planned) | 6 |
| Consistency | 5 |
| Legibility 1280x720 | 4 |
| Legibility 1920x1080 | 6 |
| Legibility 3840x2160 | 6 |
| Overall polish | 5 |

## Ten most damaging flaws (critic's order) and what was done

1. Hero figure too big, flat-lit, spins to show its back, callouts slide off
   the body. → 380 du tall, ±28° sway on 16 s at three-quarter rest, warm key
   + Tide rim (addentity_lighting where present), Orchid back-glow sprite,
   contact shadow; callouts pinned to the ring's ends; drag inertia 350 ms
   half-life.
2. Signal used decoratively (up to 10 marks a view). → at most two Signal
   objects per view: the focus marker and the one primary action. Capacity
   bars Ash, sort caret Bone, tab underline Bone (Signal only while the tab row
   has focus), swatch selection Bone ring with Void gap, comet/callouts Bone.
3. Idle hollow nav unreadable. → idle words solid Ash 45 %, focus fills Bone
   from the left; 48 du on a 72 du pitch; hollow only under the fill.
4. Muddy aurora, glass reads as flat boxes, frozen blur would not match. →
   additive orbs where the client has additive drawing (pre-scaled tints),
   alpha fallback; aurora on every data screen; frost dropped: honest panel
   #141120 at 92 % with a 1 du Bone 6 % top line.
5. Sizes below minimum at 720p, Smoke contrast, no leading, tracking on
   lowercase. → kicker 13 du (≤0.10 em), data 15, tabs 16; every size clamped
   to 10 physical px; Smoke #8A849C; leading table; tracking only on caps.
6. Ember overloaded. → Ember only for Quit, bad ping, errors; full servers
   Bone 55 %; offline dot Smoke.
7. Grid ignored, dead zones. → servers 112–1235 / 1259–1808; player form
   cols 1–4, notes 5–6, preview 7–12; main nav from y 240 plus a strip of
   three live cards.
8. Header too tall, names repeat. → data-screen title 48 du, header 200 du;
   kicker = parent section, first tab BROWSE; settings statistic.
9. Server data presentation. → right-aligned mono numbers, counts aligned on
   the slash, rules line instead of repeated tiles, roster grouped by team
   with totals, brighter two-tone chips with an edge, Quake name characters
   mapped (high-bit letters tinted Amber, symbols to glyphs).
10. Generic "dark tech" kit, no QuakeWorld identity. → new motif THE ARC (the
   rocket-jump parabola): mark = parabola through a ring; background = faint
   trajectory traces over a map plan instead of contours; nav focus = arc
   glyph; display face = NeoArc Display, an own 12° forward-leaning cut of
   Unbounded (OFL modified + renamed).

Motion notes adopted: no text scaling (modal rises 12 du, content fades);
title clip wipe 220 ms only (letter rise only on first open); exits drift by
direction (back → right, tabs by index), enter starts 90 ms into the exit,
settle ≤ 600 ms; embers cut; sweep replaced by the trajectory trace drawing
itself once per view; grain 24 Hz at 2 %; comet = continuous tapered tail in
Bone/Tide; no trailing cursor ring; sheen once per 3 s; hover sound ≤ 1 per
60 ms; server rows fade in, re-sort ≤ 1/s, selection stays put; aurora re-pose
2.4 s cubic in-out, ≤ 15 % travel; movement ends when < 0.5 px remains.
Not adopted: levelshot banner (would be game art; the rules allow only own
pictures) — replaced by a map-plan graphic of the motif with the map name.
