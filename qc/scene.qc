// scene.qc -- the hero: the player model in the player's colours on its
// platform ring, a spark flying the jump arc over him; a 2D stand-in where the
// client has no menu scene

vector	pc_up[14] = {'0.796 0.796 0.796', '0.482 0.373 0.137', '0.482 0.482 0.686', '0.357 0.357 0.043', '0.435 0.000 0.000', '0.592 0.373 0.106', '0.875 0.671 0.153', '0.765 0.576 0.482', '0.576 0.451 0.529', '0.639 0.373 0.514', '0.749 0.639 0.608', '0.373 0.451 0.404', '0.859 0.796 0.075', '0.075 0.075 0.875'};
vector	pc_lo[14] = {'0.545 0.545 0.545', '0.357 0.263 0.122', '0.357 0.357 0.498', '0.247 0.247 0.027', '0.310 0.000 0.000', '0.420 0.294 0.043', '0.624 0.310 0.200', '0.545 0.373 0.278', '0.420 0.294 0.341', '0.451 0.263 0.325', '0.529 0.435 0.373', '0.247 0.325 0.278', '0.608 0.514 0.027', '0.184 0.184 0.624'};
string	pc_name[14] = {"Ash", "Umber", "Lavender", "Olive", "Crimson", "Rust", "Gold", "Peach", "Plum", "Rose", "Sand", "Moss", "Lemon", "Cobalt"};

vector(float c, float upper) PlayerColour =
{
	c = floor (c);
	if (c < 0 || c > 13)
		c = 0;
	if (upper)
		return pc_up[c];
	return pc_lo[c];
};

entity	hero;
float	scene_ok;		// the client draws menu scenes
float	scene_lit;		// and lights them as asked
float	scene_skip;
float	hero_yaw;		// extra yaw from dragging, degrees
float	hero_spin;		// drag velocity, degrees per second
float	hero_dragging;
float	hero_drag_x;

void() Hero_Init =
{
	scene_ok = (checkbuiltin (spawn) && checkbuiltin (precache_model) && checkbuiltin (setmodel) && checkbuiltin (clearscene) && checkbuiltin (addentity) && checkbuiltin (renderscene) && checkbuiltin (setproperty));
	scene_lit = checkbuiltin (addentity_lighting);
	if (cvar ("neo_noscene"))
		scene_ok = FALSE;
	if (!scene_ok)
		return;
	precache_model ("progs/player.mdl");
	hero = spawn ();
	setmodel (hero, "progs/player.mdl");
	if (!hero.modelindex && hero.model == "")
		scene_ok = FALSE;
};

// the ring picture: back or front half, centred at (cx, cy), rx = half width
void(float cx, float cy, float rx, float front, float a) Ring_Half =
{
	local float w, h, si;
	local string p;
	si = Scale_Index ();
	p = ring_pic[si];
	w = rx * 2 * (796 / 760);
	h = w * (241 / 796);
	if (front)
		D_Sub (cx - w / 2, cy, w, h / 2, p, 0, 0.5, 1, 0.5, C_BONE, a);
	else
		D_Sub (cx - w / 2, cy - h / 2, w, h / 2, p, 0, 0, 1, 0.5, C_BONE, a * 0.6);
};

// the spark over the hero: a parabola from left of the ring to right
vector(float cx, float fy, float s, float t) Arc_Point =
{
	local float x0, x1, ax, ay, x, c;
	// from the ring's left end to its right end
	x0 = cx - 280 * s;
	x1 = cx + 280 * s;
	ax = cx;
	ay = fy - 470 * s;
	c = (fy - ay) / ((x0 - ax) * (x0 - ax));
	x = lerp (x0, x1, t);
	return [x, ay + c * (x - ax) * (x - ax), 0];
};

void(float cx, float fy, float s, float a) Arc_Draw =
{
	local float i, t, k, period, fl, tt;
	local vector p;
	// the faint dotted trace
	for (i = 0; i <= 64; i++)
	{
		p = Arc_Point (cx, fy, s, i / 64);
		D_RRect (p_x - 1.2, p_y - 1.2, 2.4, 2.4, 1.2, C_BONE, 0.16 * a);
	}
	if (reduce_motion)
		return;
	period = 7;
	fl = 1.5;
	t = fmodp (now, period) / fl;
	if (t > 1.25)
		return;
	// the head and a tapered Tide tail
	for (k = 28; k >= 0; k--)
	{
		tt = t - k * 0.009;
		if (tt < 0 || tt > 1)
			continue;
		p = Arc_Point (cx, fy, s, ease_inout (tt));
		if (k == 0)
		{
			D_Glow (p_x, p_y, 26 * s, C_TIDE, 0.5 * a);
			D_Spark (p_x, p_y, 9 * s, C_BONE, a);
		}
		else
			D_Spark (p_x, p_y, (8 - k * 0.24) * s, C_TIDE, a * 0.7 * (1 - k / 29));
	}
	// the landing flash
	if (t > 1 && t < 1.25)
	{
		p = Arc_Point (cx, fy, s, 1);
		D_Glow (p_x, p_y, (30 + 60 * (t - 1)) * s, C_TIDE, a * 0.5 * (1 - (t - 1) / 0.25));
	}
};

float	hero_noarc;	// the caller draws its own arc

// the hero, feet at (cx, fy), height in du; yaw adds to the sway
void(float cx, float fy, float height, float top, float bottom, float a, float sway) Hero_Draw =
{
	local float s, rx, vx, vy, vwid, vhgt, yaw, f, fr, fovy, fovx, dist, fw, fh;
	local string tg;
	s = height / 380;
	rx = 280 * s;
	fade = a;
	// back-glow, ring's back half, contact shadow
	D_Glow (cx, fy - 200 * s, 300 * s, C_ORCHID, 0.35);
	// a cool light behind his far shoulder against the warm key in front
	D_Glow (cx + 60 * s, fy - 270 * s, 150 * s, C_TIDE, 0.2);
	Ring_Half (cx, fy, rx, FALSE, 1);
	D_Pic (cx - 130 * s, fy - 24 * s, 260 * s, 48 * s, "gfx/neo/fx/glow.png", C_BLACK, 0.8);
	D_Pic (cx - 70 * s, fy - 12 * s, 140 * s, 24 * s, "gfx/neo/fx/glow.png", C_BLACK, 0.9);
	// the core where the boots stand
	D_Pic (cx - 46 * s, fy - 8 * s, 92 * s, 16 * s, "gfx/neo/fx/glow.png", C_VOID, 1);
	D_Pic (cx - 46 * s, fy - 8 * s, 92 * s, 16 * s, "gfx/neo/fx/glow.png", C_VOID, 1);
	scene_skip = FALSE;
	if (scene_ok)
	{
		// sway around a three-quarter rest, plus the drag
		yaw = -18 + hero_yaw;
		if (sway && !reduce_motion)
			yaw = yaw + 22 * sin (now * 2 * 3.14159 / 16);
		hero.angles = [0, yaw, 0];
		hero.origin = '0 0 0';
		hero.colormap = 1024 + floor (top) * 16 + floor (bottom);
		f = now * 10;
		fr = floor (f);
		hero.frame = 12 + fmodp (fr, 5);
		hero.frame2 = 12 + fmodp (fr + 1, 5);
		hero.lerpfrac = f - fr;
		if (reduce_motion)
			hero.lerpfrac = 0;
		// he fades by darkening, never by alpha: a see-through model shows its
		// own far side; cut once dark, before he reads as a silhouette
		if (a < 0.1)
			scene_skip = TRUE;
		hero.alpha = 1;
		hero.colormod = scene_lit ? '1 1 1' : [a, a, a];
		vhgt = 600 * s;
		vwid = 700 * s;
		vx = cx - vwid / 2;
		vy = fy - 187 * s - vhgt / 2;
		fovy = 30;
		fovx = 34.72;	// 2 atan (tan 15 * 700 / 600)
		dist = 166;
		if (!scene_skip)
		{
			clearscene ();
			setproperty (VF_MIN, [rint ((vx + ofs_x) * du) * pv, rint ((vy + ofs_y) * du) * pv, 0]);
			setproperty (VF_SIZE, [rint (vwid * du) * pv, rint (vhgt * du) * pv, 0]);
			setproperty (VF_FOV, [fovx, fovy, 0]);
			setproperty (VF_ORIGIN, [dist, 0, 16]);
			setproperty (VF_ANGLES, '4 180 0');
			// a warm key from camera-left well apart from a dark violet fill, so the
			// three-quarter form reads
			if (scene_lit)
				addentity_lighting (hero, normalize ('0.7 -0.6 0.4'), '0.25 0.21 0.35' * a, '1.05 0.86 0.64' * a);
			else
				addentity (hero);
			// a scene ignores the clip area, and clients differ in what they
			// leave set after it: none during, ours again after
			drawresetcliparea ();
			renderscene ();
			if (clip_on)
				Clip_Px (rint (clip_x * du), rint (clip_y * du), rint ((clip_x + clip_w) * du), rint ((clip_y + clip_h) * du));
			else
				drawresetcliparea ();
		}
	}
	else
	{
		// a stand-in figure in the two colours where he would stand
		tg = (du * height > 300) ? "l" : "s";
		fh = 400 * s;
		fw = 200 * s;
		D_Glow (cx, fy - 200 * s, 190 * s, PlayerColour (top, 1), 0.22);
		D_Pic (cx - fw / 2, fy - fh + 10 * s, fw, fh, strcat ("gfx/neo/fig/base_", tg, ".png"), C_WHITE, 1);
		D_Pic (cx - fw / 2, fy - fh + 10 * s, fw, fh, strcat ("gfx/neo/fig/shirt_", tg, ".png"), PlayerColour (top, 1), 1);
		D_Pic (cx - fw / 2, fy - fh + 10 * s, fw, fh, strcat ("gfx/neo/fig/pants_", tg, ".png"), PlayerColour (bottom, 0), 1);
		D_Pic (cx - fw / 2, fy - fh + 10 * s, fw, fh, strcat ("gfx/neo/fig/rim_", tg, ".png"), C_TIDE, 0.5);
	}
	Ring_Half (cx, fy, rx, TRUE, 0.85);
	if (!hero_noarc)
		Arc_Draw (cx, fy, s, 1);
	fade = 1;
};

// the colour callouts pinned to the ring's ends
void(float cx, float fy, float height, float top, float bottom) Hero_Callouts =
{
	local float s, rx;
	s = height / 380;
	rx = 280 * s;
	D_HLine (cx - rx - 60, fy, 44, C_BONE, 0.3);
	T_DrawA (cx - rx - 72, fy - 6, "SHIRT", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	T_DrawA (cx - rx - 72, fy + 18, strcat (pc_name[floor (top)], " ", ftos (floor (top))), FAM_B, 16, C_BONE, 1, 0, 2);
	D_HLine (cx + rx + 16, fy, 44, C_BONE, 0.3);
	T_Draw (cx + rx + 72, fy - 6, "PANTS", FAM_M, 13, C_SMOKE, 1, 0.1);
	T_Draw (cx + rx + 72, fy + 18, strcat (pc_name[floor (bottom)], " ", ftos (floor (bottom))), FAM_B, 16, C_BONE, 1, 0);
};

// drag to turn, inertia with a 350 ms half-life
void() Hero_Physics =
{
	if (hero_dragging)
	{
		hero_spin = approach (hero_spin, (mx - hero_drag_x) / max (dt, 0.001) * 0.6, 0.03);
		hero_yaw = hero_yaw + (mx - hero_drag_x) * 0.6;
		hero_drag_x = mx;
	}
	else if (dt > 0)
	{
		hero_yaw = hero_yaw + hero_spin * dt;
		hero_spin = hero_spin * pow (0.5, dt / 0.35);
	}
};
