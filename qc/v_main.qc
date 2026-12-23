// v_main.qc -- the main screen: the navigation set along a jump arc that lands
// at the hero, one description slot, three live tiles

#define	NAV_COUNT	6
#define	ID_NAV		20
#define	ID_ABOUT	27
#define	ID_CARD		30
#define	ID_HERO		35

string	nav_label[NAV_COUNT] = {"PLAY", "SERVERS", "DEMOS", "HUB", "SETTINGS", "QUIT"};
string	nav_desc[7] = {
	"A new game, or one you saved. Pick a skill and drop in.",
	"Live servers, filtered by ping and players. Join or watch.",
	"Your recorded matches, ready to replay.",
	"Recent matches from the Hub, downloaded and played in one step.",
	"Video, sound, controls and your player.",
	"Leave the arena.",
	"Who made this menu, and the typefaces it sets."
};
float	nav_focus;		// 0..5 nav, 6 about, 7..9 tiles
float	nav_last;		// the nav item the tiles return to
float	nav_desc_t0;	// when the description last changed
float	nav_desc_k;		// the item the description shows, plus one
float	nav_desc_old;	// the one it showed before, plus one
float	mk_y;			// the focus marker's height on the arc
float	mk_from, mk_to, mk_t0;

void(float v, float dir) Go;
void(float m) Modal_Open;
void() Demos_Newest;
string	newest_demo;
float	newest_demo_t;
float	servers_seen, players_seen;
float	mc_servers, mc_players;
void() Settings_OpenPlayer;
void(string name) Demo_Play;

// the arc: launch (arc_x0, arc_y0), apex (arc_ax, arc_ay), landing on the
// mark in front of the hero's feet (hero_cx, land_y); two parabolas meeting
// at the apex
float	arc_x0, arc_y0, arc_ax, arc_ay, arc_c1, arc_c2, hero_cx, hero_fy, land_y;
float	main_dy;		// screens taller than 16:9 centre the composition
float	hero_h, hero_rx;	// the hero's height and his ring's half width

void() Main_Layout =
{
	main_dy = max (0, (H - 1080) / 2);
	arc_x0 = MARGIN + 8;
	// a narrow screen has a smaller hero, 64 du clear of the tiles
	hero_h = (W < 1760) ? 440 : 520;
	hero_rx = 280 * hero_h / 380;
	// the arc keeps its shape on any screen: its run within 15 % of 16:9's
	hero_cx = bound (arc_x0 + 898, MARGIN - 112 + (W - 2 * MARGIN + 224) * 0.6, arc_x0 + 1215);
	hero_cx = min (hero_cx, W - MARGIN - 340 - 64 - 0.2 * hero_h);
	hero_fy = 868 + main_dy;
	land_y = hero_fy + 53 * hero_h / 520;
	arc_y0 = 900 + main_dy;
	arc_ay = 172 + main_dy;
	arc_ax = lerp (arc_x0, hero_cx, 0.47);
	arc_c1 = (arc_y0 - arc_ay) / ((arc_ax - arc_x0) * (arc_ax - arc_x0));
	arc_c2 = (land_y - arc_ay) / ((hero_cx - arc_ax) * (hero_cx - arc_ax));
};

// x on the rising branch at height y
float(float y) Arc_XUp = { return arc_ax - sqrt (max (0, y - arc_ay) / arc_c1); };

// height at x
float(float x) Arc_Y =
{
	if (x < arc_ax)
		return arc_ay + arc_c1 * (x - arc_ax) * (x - arc_ax);
	return arc_ay + arc_c2 * (x - arc_ax) * (x - arc_ax);
};

float(float i) Nav_DotY = { return main_dy + ((i < NAV_COUNT) ? 314 + i * 80 : 786); };

void() Main_Activate =
{
	if (nav_focus == 0)
		Go (V_PLAY, -1);
	else if (nav_focus == 1)
		Go (V_SERVERS, -1);
	else if (nav_focus == 2)
		Go (V_DEMOS, -1);
	else if (nav_focus == 3)
		Go (V_HUB, -1);
	else if (nav_focus == 4)
		Go (V_SETTINGS, -1);
	else if (nav_focus == 5)
		Modal_Open (MOD_QUIT);
	else if (nav_focus == 6)
		Go (V_ABOUT, -1);
	else if (nav_focus == 7)
		Go (V_SERVERS, -1);
	else if (nav_focus == 8)
	{
		if (newest_demo != "")
			Demo_Play (newest_demo);
		else
			Go (V_DEMOS, -1);
	}
	else if (nav_focus == 9)
		Settings_OpenPlayer ();
};

void(float x, float y, float w, float h, float id, float k, float idx) Card_Back =
{
	local float hv1, foc;
	foc = (nav_focus == idx);
	hv1 = Hover (id, hot == id || foc);
	In (k);
	Hit (id, x, y, w, h);
	Panel (x, y, w, h);
	D_RRect (x, y, w, h, 14, C_WHITE, 0.035 * hv1);
	if (foc)
		D_RStroke (x, y, w, h, 14, 2, C_SIGNAL, hv1);
	else if (hv1 > 0.01)
		D_RStroke (x, y, w, h, 14, 1, C_BONE, 0.3 * hv1);
};

// the description slot by the launch: index line and two lines of text
void(float nf, float a, float dy) Main_Desc =
{
	local string s;
	s = strcat (((nf < 6) ? strcat ("0", ftos (nf + 1)) : "07"), "  ", S_MDOT, "  ", (nf < 6) ? nav_label[nf] : "ABOUT");
	T_Draw (arc_x0 + 30, arc_y0 - 10 + dy, s, FAM_M, 13, C_ASH, 0.85 * a, 0.12);
	// wrapped short of the hero's ring
	T_Wrap (arc_x0 + 30, arc_y0 + 20 + dy, nav_desc[nf], FAM_U, 19, C_BONE, 0.9 * a, hero_cx - 424 - arc_x0 - 30, 26, 2);
};

// a tile's body: one value and one small line under the kicker
void(float x, float y, float w, string v, string small) Card_Body =
{
	T_Draw (x + 24, y + 64, T_Fit (v, FAM_B, 20, 0, w), FAM_B, 20, C_BONE, 1, 0);
	T_Draw (x + 24, y + 86, T_Fit (small, FAM_U, 15, 0, w), FAM_U, 15, C_ASH, 1, 0);
};

// a tile with nothing to show yet: the value quiet, in Ash
void(float x, float y, float w, string v, string small) Card_Quiet =
{
	T_Draw (x + 24, y + 64, T_Fit (v, FAM_B, 20, 0, w), FAM_B, 20, C_ASH, 0.9, 0);
	T_Draw (x + 24, y + 86, T_Fit (small, FAM_U, 15, 0, w), FAM_U, 15, C_ASH, 0.8, 0);
};

void() Main_Cards =
{
	local float x, y, w, h, n;
	local string s;
	w = 340;
	h = 104;
	x = W - MARGIN - w;
	// servers online
	y = 176 + main_dy;
	Card_Back (x, y, w, h, ID_CARD, 6, 7);
	Kicker (x + 24, y + 28, "SERVERS ONLINE");
	// a view on its way out keeps the figures it had
	if (!exiting)
	{
		mc_servers = servers_seen;
		mc_players = players_seen;
	}
	if (mc_servers > 0)
		Card_Body (x, y, w - 48, strcat (ftos (mc_players), (mc_players == 1) ? " player" : " players"), strcat ("on ", ftos (mc_servers), (mc_servers == 1) ? " server" : " servers"));
	else
		Card_Quiet (x, y, w - 48, "Not checked yet", "Enter to look");
	D_Icon (IC_ARROW_R, x + w - 44, y + 16, 20, C_ASH, 0.8);
	In_Done ();
	// latest demo
	y = 296 + main_dy;
	Card_Back (x, y, w, h, ID_CARD + 1, 7, 8);
	Kicker (x + 24, y + 28, "LATEST DEMO");
	if (newest_demo != "")
	{
		s = newest_demo;
		if (strstrofs (s, "demos/") == 0)
			s = substring (s, 6, -1);
		Card_Body (x, y, w - 90, s, "Enter to watch");
	}
	else
		Card_Quiet (x, y, w - 48, "No demos yet", "Record one in a match");
	D_Icon (IC_PLAY, x + w - 44, y + 16, 20, C_ASH, 0.8);
	In_Done ();
	// you
	y = 416 + main_dy;
	Card_Back (x, y, w, h, ID_CARD + 2, 8, 9);
	Kicker (x + 24, y + 28, "YOU");
	// the tile size of the one chip shape, on the name's line
	ColourChip (x + 24, y + 46, 14, 22, cvar ("topcolor"), cvar ("bottomcolor"));
	t_quake = TRUE;
	s = cvar_string ("name");
	if (s == "")
		s = "player";
	T_Draw (x + 54, y + 64, T_Fit (s, FAM_B, 20, 0, w - 120), FAM_B, 20, C_BONE, 1, 0);
	t_quake = FALSE;
	T_Draw (x + 54, y + 86, (cvar_string ("team") == "") ? "No team" : strcat ("Team ", cvar_string ("team")), FAM_U, 15, C_ASH, 1, 0);
	D_Icon (IC_USER, x + w - 44, y + 16, 20, C_ASH, 0.8);
	In_Done ();
};

// the dotted arc, brighter from the launch up to the marker, and a spark
// that flies it now and then; front: only its last 60 du, drawn over the hero
void(float a, float front) Main_Arc =
{
	local float x, y, px, py, acc, d, lit, t, k, tt, u, sy, skip;
	px = arc_x0;
	py = arc_y0;
	acc = 0;
	for (x = arc_x0 + 2; x <= hero_cx; x = x + 2)
	{
		y = Arc_Y (x);
		d = sqrt ((x - px) * (x - px) + (y - py) * (y - py));
		acc = acc + d;
		px = x;
		py = y;
		if (acc < 13)
			continue;
		acc = 0;
		// clear of the stops' rings and of the marker
		skip = (fabs (y - mk_y) < 16 && fabs (x - Arc_XUp (mk_y)) < 16);
		for (k = 0; k <= 6; k++)
		{
			sy = Nav_DotY (k);
			if (fabs (y - sy) < 9 && fabs (x - Arc_XUp (sy)) < 9)
				skip = TRUE;
		}
		if (x > arc_ax)
			skip = FALSE;
		if ((y > land_y - 60) != front)
			skip = TRUE;
		if (skip)
			continue;
		lit = (x < arc_ax && y >= mk_y - 2);
		if (lit)
			D_Dot (x, y, 3, C_ASH, 0.7 * a);
		else
			// the landing reads over the floor: a little brighter there
			D_Dot (x, y, 3, C_BONE, (front ? 0.45 : 0.28) * a);
	}
	// the launch ring and the apex tick
	if (!front)
	{
		D_RStroke (arc_x0 - 7, arc_y0 - 7, 14, 14, 7, 1, C_BONE, 0.45 * a);
		D_VLine (arc_ax, arc_ay - 18, 10, C_BONE, 0.35 * a);
	}
	if (reduce_motion)
		return;
	t = fmodp (now, 6) / 1.4;
	if (t > 1.3)
		return;
	for (k = 24; k >= 0; k--)
	{
		tt = t - k * 0.008;
		if (tt < 0 || tt > 1)
			continue;
		u = lerp (arc_x0, hero_cx, tt);
		y = Arc_Y (u);
		if ((y > land_y - 60 && u > arc_ax) != front)
			continue;
		if (k == 0)
		{
			D_Glow (u, y, 26, C_TIDE, 0.5 * a);
			D_Spark (u, y, 9, C_BONE, a);
		}
		else
			D_Spark (u, y, 8 - k * 0.26, C_TIDE, a * 0.7 * (1 - k / 25));
	}
};

void() Main_Draw =
{
	local float i, y, x, e, f, w, hv1, foc, k, target, nf, dy, ex, hold, ct, hk;
	Main_Layout ();

	// leaving, the chosen stop holds at full for 40 ms, then goes first (gone
	// by 100 ms, before the title wipes in), drifting up towards the title
	ct = now - view_t0;
	hk = ease_outc (clamp01 ((ct - 0.04) / 0.06));
	hold = 1 - hk;
	if (!exiting || reduce_motion)
		hold = -1;

	// the marker travels the arc to the focused item
	nf = (nav_focus <= 6) ? nav_focus : nav_last;
	target = Nav_DotY (nf) + (nf < NAV_COUNT ? 0 : 0);
	// 160 ms, cubic out, from wherever it was: it lands with the word's fill
	if (target != mk_to)
	{
		mk_from = mk_y;
		mk_to = target;
		mk_t0 = now;
	}
	if (mk_y <= 0 || mk_from <= 0 || reduce_motion)
		mk_y = target;
	else
		mk_y = lerp (mk_from, mk_to, ease_outc ((now - mk_t0) / 0.16));

	// the arc, then the hero landing on it
	In (0);
	Main_Arc (fade, FALSE);
	In_Done ();
	In (3);
	hero_noarc = TRUE;
	Hero_Draw (hero_cx, hero_fy, hero_h, cvar ("topcolor"), cvar ("bottomcolor"), fade, TRUE);
	hero_noarc = FALSE;
	Hit (ID_HERO, hero_cx - hero_h / 2, hero_fy - hero_h - 40, hero_h, hero_h + 40);
	In (4);
	// callouts above the ring's ends
	x = hero_rx;
	D_VLine (hero_cx - x, hero_fy - 34, 26, C_BONE, 0.3);
	D_RRect (hero_cx - x - 3, hero_fy - 3, 6, 6, 3, C_BONE, 0.8);
	T_Draw (hero_cx - x, hero_fy - 66, "SHIRT", FAM_M, 13, C_ASH, 0.85, 0.12);
	T_Draw (hero_cx - x, hero_fy - 42, strcat (pc_name[floor (bound (0, cvar ("topcolor"), 13))], "  ", ftos (floor (cvar ("topcolor")))), FAM_B, 16, C_BONE, 1, 0);
	D_VLine (hero_cx + x, hero_fy - 34, 26, C_BONE, 0.3);
	D_RRect (hero_cx + x - 3, hero_fy - 3, 6, 6, 3, C_BONE, 0.8);
	T_DrawA (hero_cx + x, hero_fy - 66, "PANTS", FAM_M, 13, C_ASH, 0.85, 0.12, 2);
	T_DrawA (hero_cx + x, hero_fy - 42, strcat (pc_name[floor (bound (0, cvar ("bottomcolor"), 13))], "  ", ftos (floor (cvar ("bottomcolor")))), FAM_B, 16, C_BONE, 1, 0, 2);
	// the arc's landing, in front of his boots on the ring's floor, where the
	// spark's flash shows
	// a dotted ellipse with the ring's foreshortening, its far half fainter,
	// and a cross laid flat on the floor
	// dots at one pitch by length: 32 on the 120x30 ellipse, 24 on the inner
	D_DotEllipse (hero_cx, land_y, 60, 15, 32, 3, C_TIDE, 0.7, 0.4);
	D_DotEllipse (hero_cx, land_y, 34, 8.5, 24, 2, C_TIDE, 0.25, 0.25);
	D_HLine (hero_cx - 12, land_y, 24, C_BONE, 0.8);
	D_VLine (hero_cx, land_y - 3, 7, C_BONE, 0.8);
	In (0);
	Main_Arc (fade, TRUE);
	In (4);
	k = fmodp (now, 6) / 1.4;
	if (!reduce_motion && k > 1 && k < 1.3)
		D_Glow (hero_cx, land_y, 30 + 70 * (k - 1), C_TIDE, 0.5 * (1 - (k - 1) / 0.3));
	In_Done ();

	// the navigation on the rising branch
	for (i = 0; i < NAV_COUNT; i++)
	{
		e = In (1 + i * 0.5);
		if (hold >= 0 && i == nav_focus)
		{
			fade = hold;
			ofs_y = -16 * hk;
		}
		dy = Nav_DotY (i);
		x = Arc_XUp (dy);
		y = dy + 17;
		foc = (nav_focus == i);
		f = Hover (ID_NAV + i, foc);
		w = T_Width (nav_label[i], FAM_D, 48, 0);
		Hit (ID_NAV + i, x - 60, dy - 40, max (w + 130, 380), 80);
		// spaced from the marker's ring, not the idle dot
		// no small label brighter than an idle word
		T_DrawA (x - 24, dy + 5, strcat ("0", ftos (i + 1)), FAM_M, 13, vlerp (C_SMOKE, C_BONE, f), 1, 0.1, 2);
		D_RStroke (x - 4, dy - 4, 8, 8, 4, 1, C_BONE, 0.5 * (1 - f));
		// the idle word, then the fill from the left
		T_Draw (x + 34, y, nav_label[i], FAM_D, 48, C_ASH, 0.84, 0);
		if (f > 0.005)
		{
			D_Pic (x + 4, dy - 60, (w + 60) * f, 90, "gfx/neo/fx/glow.png", (i == 5) ? C_EMBER : C_BONE, 0.05 * f);
			if (f > 0.995)
				T_Draw (x + 34, y, nav_label[i], FAM_D, 48, (i == 5) ? C_EMBER : C_BONE, 1, 0);
			else
			{
				// the fill's edge leans with the type and is feathered over 6 du
				ex = x + 26 + (w + 24) * ease_inout (f);
				Wipe_Begin (x + 4, dy - 50, 90, ex, y);
				while (Wipe_Next ())
					T_Draw (x + 34, y, nav_label[i], FAM_D, 48, (i == 5) ? C_EMBER : C_BONE, 1, 0);
			}
		}
	}
	In_Done ();
	// about, the last stop on the arc
	In (4);
	if (hold >= 0 && nav_focus == 6)
		fade = hold;
	dy = Nav_DotY (6);
	x = Arc_XUp (dy);
	hv1 = Hover (ID_ABOUT, hot == ID_ABOUT || nav_focus == 6);
	Hit (ID_ABOUT, x - 60, dy - 24, 260, 48);
	T_DrawA (x - 24, dy + 5, "07", FAM_M, 13, vlerp (C_SMOKE, C_BONE, hv1), 0.8 + 0.2 * hv1, 0.1, 2);
	D_RStroke (x - 4, dy - 4, 8, 8, 4, 1, C_BONE, 0.5 * (1 - hv1));
	T_Draw (x + 34, dy + 6, "ABOUT", FAM_B, 16, vlerp (C_ASH, C_BONE, hv1), 0.84 + 0.16 * hv1, 0.12);
	In_Done ();

	// the marker: a Signal ring on the arc
	In (2);
	x = Arc_XUp (mk_y);
	if (hold >= 0 && nav_focus <= 6)
	{
		fade = hold;
		// the choice acknowledged: one ring grows 16 du past the marker (expo out)
		// as it fades over 160 ms
		k = clamp01 (ct / 0.16);
		f = 1 - pow (2, -10 * k);
		D_RStroke (x - 11 - 16 * f, mk_y - 11 - 16 * f, 22 + 32 * f, 22 + 32 * f, 11 + 16 * f, 2, C_SIGNAL, 0.6 * (1 - k));
		fade = hold;
	}
	D_Glow (x, mk_y, 34, C_SIGNAL, 0.22);
	D_RStroke (x - 11, mk_y - 11, 22, 22, 11, 2, C_SIGNAL, (nav_focus <= 6) ? 1 : 0.4);
	D_RRect (x - 4, mk_y - 4, 8, 8, 4, C_SIGNAL, 1);
	In_Done ();

	// the one description slot, by the launch
	if (nf + 1 != nav_desc_k)
	{
		nav_desc_old = nav_desc_k;
		nav_desc_k = nf + 1;
		nav_desc_t0 = now;
	}
	// the old line rises out in 60 ms, then the new one rises in over 120 ms:
	// the two never stack, and the new one settles with the marker
	k = reduce_motion ? 1 : bound (0, (now - nav_desc_t0) / 0.06, 1);
	In (6);
	if (k < 1 && nav_desc_old > 0)
		Main_Desc (nav_desc_old - 1, 1 - k * k, -4 * k);
	k = reduce_motion ? 1 : ease_out (bound (0, (now - nav_desc_t0 - 0.06) / 0.12, 1));
	if (k > 0)
		Main_Desc (nf, k, 4 * (1 - k));
	In_Done ();

	Main_Cards ();
	HintBar (strcat (S_UPDN, "|Navigate|", S_LR, "|Tiles|ENTER|Select|ESC|", in_game ? "Back to game" : "Quit"));
};

void(float k, float c) Main_Key =
{
	if (k == K_UPARROW)
	{
		if (nav_focus >= 7)
			nav_focus = max (7, nav_focus - 1);
		else
			nav_focus = max (0, nav_focus - 1);
		Snd ("neo/tick.wav");
	}
	else if (k == K_DOWNARROW)
	{
		if (nav_focus >= 7)
			nav_focus = min (9, nav_focus + 1);
		else
			nav_focus = min (6, nav_focus + 1);
		Snd ("neo/tick.wav");
	}
	else if (k == K_RIGHTARROW && nav_focus <= 6)
	{
		nav_last = nav_focus;
		nav_focus = 7;
		Snd ("neo/tick.wav");
	}
	else if (k == K_LEFTARROW && nav_focus >= 7)
	{
		nav_focus = nav_last;
		Snd ("neo/tick.wav");
	}
	else if (k == K_HOME)
		nav_focus = 0;
	else if (k == K_END)
		nav_focus = 5;
	else if (k == K_ENTER || k == K_KP_ENTER)
		Main_Activate ();
	else if (c == 'q' || c == 'Q')
		Modal_Open (MOD_QUIT);
	if (nav_focus <= 6)
		nav_last = nav_focus;
};

void(float id) Main_Click =
{
	if (id >= ID_NAV && id < ID_NAV + NAV_COUNT)
		nav_focus = id - ID_NAV;
	else if (id == ID_ABOUT)
		nav_focus = 6;
	else if (id >= ID_CARD && id < ID_CARD + 3)
		nav_focus = 7 + id - ID_CARD;
	else
		return;
	Main_Activate ();
};

// hover moves the focus
void() Main_Hover =
{
	if (!mouse_moved)
		return;
	if (hot >= ID_NAV && hot < ID_NAV + NAV_COUNT)
		nav_focus = hot - ID_NAV;
	else if (hot == ID_ABOUT)
		nav_focus = 6;
	else if (hot >= ID_CARD && hot < ID_CARD + 3)
		nav_focus = 7 + hot - ID_CARD;
	if (nav_focus <= 6)
		nav_last = nav_focus;
};
