// ui.qc -- immediate-mode widgets: hit regions from the last frame, hover
// animation, views and their transitions, the common frame of every view

// ---------------------------------------------------------------- input state

#define	HIT_MAX	256
float	hit_n;
float	hit_x[HIT_MAX];
float	hit_y[HIT_MAX];
float	hit_w[HIT_MAX];
float	hit_h[HIT_MAX];
float	hit_id[HIT_MAX];
float	hot;			// id under the pointer, 0 none
float	mx, my;			// pointer, design units
float	mouse_moved;	// the pointer moved this frame
float	press_id;		// the id button 1 went down on, while held
float	last_mx, last_my;
float	cursor_fake;	// neo_cursor positions the pointer
float	key_shift, key_ctrl, key_alt;
float	snd_last;
string	toast_text;

void(float id, float x, float y, float w, float h) Hit =
{
	if (hit_n >= HIT_MAX)
		return;
	hit_x[hit_n] = x + ofs_x;
	hit_y[hit_n] = y + ofs_y;
	hit_w[hit_n] = w;
	hit_h[hit_n] = h;
	hit_id[hit_n] = id;
	hit_n = hit_n + 1;
};

float() Hit_Find =
{
	local float i;
	for (i = hit_n - 1; i >= 0; i--)
		if (mx >= hit_x[i] && mx < hit_x[i] + hit_w[i] && my >= hit_y[i] && my < hit_y[i] + hit_h[i])
			return hit_id[i];
	return 0;
};

// the region of id from the last frame: its x, y, w, h in hr_*
float	hr_x, hr_y, hr_w, hr_h;
float(float id) Hit_Rect =
{
	local float i;
	for (i = 0; i < hit_n; i++)
		if (hit_id[i] == id)
		{
			hr_x = hit_x[i];
			hr_y = hit_y[i];
			hr_w = hit_w[i];
			hr_h = hit_h[i];
			return TRUE;
		}
	return FALSE;
};

float	prev_hot;
void() Pointer_Update =
{
	local vector m;
	local string fc;
	fc = cvar_string ("neo_cursor");
	cursor_fake = (fc != "");
	if (cursor_fake)
	{
		m = stov (fc);
		mx = m_x * W;
		my = m_y * H;
	}
	else
	{
		m = getmousepos ();
		mx = m_x / pv / du;
		my = m_y / pv / du;
	}
	mouse_moved = (fabs (mx - last_mx) + fabs (my - last_my) > 0.5);
	last_mx = mx;
	last_my = my;
	prev_hot = hot;
	hot = Hit_Find ();
	if (hot && hot != prev_hot && mouse_moved && now - snd_last > 0.06)
	{
		snd_last = now;
		Snd ("neo/tick.wav");
	}
};

void() Hits_Clear = { hit_n = 0; };

// ---------------------------------------------------------------- hover

#define	HV_MAX	1024
float	hv[HV_MAX];

float(float id, float on) Hover =
{
	local float v;
	id = id - floor (id / HV_MAX) * HV_MAX;
	v = hv[id];
	v = approach (v, on, on ? 0.045 : 0.07);
	if (fabs (v - on) < 0.004)
		v = on;
	hv[id] = v;
	return v;
};

// ---------------------------------------------------------------- views

#define	V_NONE		0
#define	V_MAIN		1
#define	V_PLAY		2
#define	V_SERVERS	3
#define	V_DEMOS		4
#define	V_HUB		5
#define	V_SETTINGS	6
#define	V_ABOUT		7

#define	ID_BACK		5

#define	MOD_NONE	0
#define	MOD_QUIT	1
#define	MOD_ADDSRV	2
#define	MOD_BIND	3

float	view;
float	view_prev;
float	view_t0;		// when the current view change began
float	view_dir;		// the old view drifts: -1 left (deeper), 1 right (back)
float	modal;
float	modal_t0;
float	modal_closing;	// the modal on its way out, since modal_t0
float	exiting;		// drawing the previous view on its way out
float	first_open;		// the menu's first view: letters rise
float	trace_t0;		// the background trace drawing on

#define	EXIT_DUR	0.1
#define	ENTER_DELAY	0.05
#define	ENTER_DUR	0.32
#define	STAGGER		0.025

float	base_fade;

// element k of the view entering: sets fade and the offset, returns 0..1
float(float k) In =
{
	local float e;
	if (exiting)
	{
		fade = base_fade;
		ofs_y = 0;
		return 1;
	}
	if (reduce_motion)
	{
		e = clamp01 ((now - view_t0) / 0.12);
		fade = base_fade * e;
		ofs_y = 0;
		return e;
	}
	// a data view's header, tabs and first panels all start at 50 ms, under the
	// old view's fade: no empty frame between them
	if (view != V_MAIN)
		k = max (0, k - 2);
	e = ease_out ((now - view_t0 - ENTER_DELAY - min (k, 8) * STAGGER) / ENTER_DUR);
	fade = base_fade * e;
	ofs_y = 24 * (1 - e);
	if (ofs_y * du < 0.5)
		ofs_y = 0;
	return e;
};

void() In_Done = { fade = base_fade; ofs_y = 0; };

// ---------------------------------------------------------------- frame

#define	COLW	(W - 2 * MARGIN - 11 * 24) / 12
float(float c) ColX = { return MARGIN + c * (COLW + 24); };
float(float n) ColW = { return n * COLW + (n - 1) * 24; };

// a keycap's own width, without its label
float(string key) Keycap_W = { return max (28, T_Width (key, FAM_M, 13, 0.06) + 18); };

// a large keycap, 56 du tall; returns its width
float(float x, float y, string k) BigCap =
{
	local float w;
	w = max (56, T_Width (k, FAM_B, 22, 0.04) + 36);
	D_RRect (x, y, w, 56, 12, C_SLAB, 1);
	D_RStroke (x, y, w, 56, 12, 1, C_BONE, 0.35);
	D_HLine (x + 10, y + 50, w - 20, C_BONE, 0.15);
	T_DrawA (x + w / 2, y + 36, k, FAM_B, 22, C_BONE, 1, 0.04, 1);
	return w;
};

// a keycap with a label; returns the width used
float(float x, float y, string key, string label) Keycap =
{
	local float kw, w;
	kw = Keycap_W (key);
	D_RRect (x, y - 19, kw, 26, 6, C_WHITE, 0.035);
	D_RStroke (x, y - 19, kw, 26, 6, 1, C_WHITE, 0.18);
	T_DrawA (x + kw / 2, y - 1, key, FAM_M, 13, C_BONE, 0.92, 0.06, 1);
	w = kw + 10;
	if (label != "")
		w = w + T_Draw (x + w, y, label, FAM_U, 15, C_ASH, 1, 0) + 28;
	return w;
};

// the hint bar: pairs of key and label separated by '|'
void(string hints) HintBar =
{
	local float n, i, x, y;
	local string k, l;
	// it leaves with its view and enters with the new one's panels
	In (2);
	ofs_y = 0;
	x = MARGIN;
	y = H - 60;
	n = tokenizebyseparator (hints, "|");
	for (i = 0; i + 1 < n; i = i + 2)
	{
		n = tokenizebyseparator (hints, "|");
		k = argv (i);
		l = argv (i + 1);
		x = x + Keycap (x, y, k, l);
	}
	// a toast takes the version's place
	if (toast_text == "")
		T_DrawA (W - MARGIN, y - 1, strcat ("NEO ", NEO_VERSION), FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	In_Done ();
};

void(float x, float y, float w, float h, float a) Chip =
{
	D_RRect (x, y, w, h, h / 2, C_WHITE, 0.05 * a);
	D_RStroke (x, y, w, h, h / 2, 1, C_WHITE, 0.10 * a);
};

vector(float c, float upper) PlayerColour;

// a two-tone player colour chip
void(float x, float y, float w, float h, float top, float bottom) ColourChip =
{
	D_RRect (x, y, w, h, 3, PlayerColour (top, 1), 1);
	D_Fill (x, y + h / 2, w, h / 2 - 3, PlayerColour (bottom, 0), 1);
	D_RRect (x, y + h / 2, w, h / 2, 3, PlayerColour (bottom, 0), 1);
	D_RStroke (x, y, w, h, 3, 1, C_BONE, 0.2);
};

void() TopBar =
{
	local float x, w, st;
	local string s, nm;
	local vector dot;
	D_Icon (IC_MARK, MARGIN - 2, 51, 30, C_BONE, 1);
	w = T_Draw (MARGIN + 40, 74, "QUAKEWORLD", FAM_D, 20, C_BONE, 1, 0.06);
	T_Draw (MARGIN + 40 + w + 14, 73, "ARENA CLIENT", FAM_M, 13, C_SMOKE, 1, 0.1);
	x = W - MARGIN;
	s = strftime (TRUE, "%H:%M");
	x = x - T_DrawA (x, 73, s, FAM_M, 15, C_ASH, 1, 0, 2) - 28;
	nm = cvar_string ("name");
	if (nm == "")
		nm = "player";
	t_quake = TRUE;
	nm = T_Fit (nm, FAM_B, 16, 0, 220);
	w = T_Width (nm, FAM_B, 16, 0) + 58;
	Chip (x - w, 50, w, 34, 1);
	ColourChip (x - w + 16, 59, 10, 16, cvar ("topcolor"), cvar ("bottomcolor"));
	T_Draw (x - w + 36, 73, nm, FAM_B, 16, C_BONE, 1, 0);
	t_quake = FALSE;
	x = x - w - 12;
	st = clientstate ();
	dot = C_SMOKE;
	if (isdemo ())
	{
		s = "DEMO";
		dot = C_AMBER;
	}
	else if (st == 2)
	{
		s = "CONNECTED";
		dot = C_TIDE;
	}
	else
		s = "OFFLINE";
	w = T_Width (s, FAM_M, 13, 0.1) + 46;
	Chip (x - w, 50, w, 34, 0.8);
	D_RRect (x - w + 15, 64, 6, 6, 3, dot, 1);
	if (st == 2)
		D_Glow (x - w + 18, 67, 9, dot, 0.5 + 0.2 * sin (now * 3));
	T_Draw (x - w + 30, 72, s, FAM_M, 13, C_ASH, 1, 0.1);
};

// the title block of a data screen: kicker, title wiped in, statistic
string	nav_label_s[5] = {"PLAY", "SERVERS", "DEMOS", "HUB", "SETTINGS"};

// the outline numeral of a screen, behind its header; e is its entry
float	num_x0;		// the numeral's left foot, or -1
void(string title, float e) Numeral =
{
	local float i, k, si, w, h;
	num_x0 = -1;
	k = -1;
	for (i = 0; i < 5; i++)
		if (title == nav_label_s[i])
			k = i;
	if (title == "ABOUT")
		k = 5;
	if (k < 0)
		return;
	si = Scale_Index ();
	w = num_w[si * NUM_COUNT + k] / du;
	h = num_h[si * NUM_COUNT + k] / du;
	if (fabs (du - scale_k[si]) < 0.01)
	{
		w = num_w[si * NUM_COUNT + k] / scale_k[si];
		h = num_h[si * NUM_COUNT + k] / scale_k[si];
	}
	// no taller than 148: it starts below the top bar's band
	if (h > 148)
	{
		w = w * 148 / h;
		h = 148;
	}
	// in the header's empty middle, clear of every line of text, ending at the
	// search column
	num_x0 = W - MARGIN - 400 - w;
	D_Pic (W - MARGIN - 400 - w + 48 * (1 - e), 244 - h, w, h, strcat ("gfx/neo/num/", num_name[k], "_", scale_tag[si], ".png"), C_BONE, 0.06 * e);
};

void(float x, float y, float w, float hgt, vector rgb, float a, float mode) Skill_Arc;

// the title block of a data screen: kicker, title and statistic enter as one
// group, the title wiped in from the left; over the numeral the view's own
// jump, drawn on as the view comes in
void(string kicker, string title, string stat) Header =
{
	local float w, e, ne, we, jx;
	e = In (0);
	ne = e;
	if (!exiting && !reduce_motion)
		ne = ease_out ((now - view_t0 - ENTER_DELAY) / 0.7);
	Numeral (title, ne);
	if (num_x0 > 0)
	{
		jx = W - MARGIN - 384;
		w = (exiting || reduce_motion) ? 1 : ease_inout ((now - view_t0 - ENTER_DELAY) / 0.9);
		if (w > 0)
		{
			// its ring and cross end 8 du above the tab rule, the apex at y 104
			Clip_Push (num_x0 - 24, 80, (jx - num_x0 + 48) * w, 190);
			Skill_Arc (num_x0, 236, jx - num_x0, 132, C_BONE, 0.18, 3);
			Clip_Pop ();
		}
	}
	T_Draw (MARGIN, 128, kicker, FAM_M, 13, C_ASH, 0.85, 0.12);
	if (!exiting && !reduce_motion && first_open)
	{
		t_stag_t = now - view_t0 - ENTER_DELAY;
		t_stag_step = 0.022;
		t_stag_dur = 0.38;
		t_stag_rise = 14;
	}
	// from the main screen the title waits for the chosen word to go (100 ms)
	we = e;
	if (!exiting && !reduce_motion && view_prev == V_MAIN)
		we = ease_out ((now - view_t0 - 0.1) / ENTER_DUR);
	if (!exiting && !reduce_motion && we < 0.999)
	{
		// the wipe's edge leans 12 degrees with the type, feathered over 6 du,
		// as the main screen's fill
		// the statistic inside the same wipe, its edge passing it as it ends
		w = T_Width (title, FAM_D, 48, 0);
		if (we > 0)
		{
			Wipe_Begin (MARGIN - 12, 120, 84, MARGIN - 12 + (w + 24 + T_Width (stat, FAM_M, 15, 0) + 58) * we, 186);
			while (Wipe_Next ())
			{
				T_Draw (MARGIN - 2, 186, title, FAM_D, 48, C_BONE, 1, 0);
				T_Draw (MARGIN + w + 24, 186, stat, FAM_M, 15, C_ASH, 1, 0);
			}
		}
	}
	else
	{
		w = T_Draw (MARGIN - 2, 186, title, FAM_D, 48, C_BONE, 1, 0);
		T_Draw (MARGIN + w + 24, 186, stat, FAM_M, 15, C_ASH, 1, 0);
	}
	t_stag_t = -1;
	In_Done ();
};

// tabs with a sliding underline; tab_room keeps the rule clear of a search
// column at the right (its width, set before the call)
float	tab_ux, tab_uw, tab_view, tab_room;
void(float idbase, string tabs, float active, float focused) Tabs =
{
	local float n, i, x, w, h, tx, tw, y;
	local string t;
	In (1);
	y = 236;
	n = tokenizebyseparator (tabs, "|");
	x = MARGIN;
	tx = x;
	tw = 0;
	for (i = 0; i < n; i++)
	{
		n = tokenizebyseparator (tabs, "|");
		t = argv (i);
		w = T_Width (t, FAM_B, 16, 0.1);
		h = Hover (idbase + i, hot == idbase + i);
		Hit (idbase + i, x - 12, y - 28, w + 24, 44);
		if (i == active)
			T_Draw (x, y, t, FAM_B, 16, C_BONE, 1, 0.1);
		else
			T_Draw (x, y, t, FAM_B, 16, vlerp (C_ASH, C_BONE, h), 0.8 + 0.2 * h, 0.1);
		if (i == active)
		{
			tx = x;
			tw = w;
		}
		x = x + w + 40;
	}
	if (tab_view != view)
	{
		tab_ux = tx;
		tab_uw = tw;
		tab_view = view;
	}
	tab_ux = approach (tab_ux, tx, 0.06);
	tab_uw = approach (tab_uw, tw, 0.05);
	if (fabs (tab_ux - tx) * du < 0.5)
		tab_ux = tx;
	if (fabs (tab_uw - tw) * du < 0.5)
		tab_uw = tw;
	D_Fill (tab_ux, y + 13, tab_uw, 2, focused ? C_SIGNAL : C_BONE, 1);
	D_HLine (MARGIN, y + 15, W - 2 * MARGIN - (tab_room ? tab_room + 24 : 0), C_WHITE, 0.08);
	tab_room = 0;
	In_Done ();
};

// a slab panel
void(float x, float y, float w, float h) Panel =
{
	local float f;
	// entering, the slab is solid well before its content (about 120 ms), so
	// the content never sits on glass
	f = fade;
	fade = min (1, f * 2.5);
	D_Shadow (x, y, w, h, 48, 0.5);
	D_RRect (x, y, w, h, 14, C_SLAB, in_game ? 0.94 : 0.92);
	D_RStroke (x, y, w, h, 14, 1, C_WHITE, 0.09);
	D_HLineSoft (x + 24, y + 1, w - 48, C_BONE, 0.12);
	fade = f;
};

// a primary button's face; bt_on and bt_k come from Button
float	sh_was[HV_MAX];
float	sh_t0[HV_MAX];
float	sh_e0[HV_MAX];	// the sheen of its entry
float	bt_in[HV_MAX];	// when its entry began; -1 while it waits for its slab
float	bt_on, bt_k;
void(float x, float y, float w, float h, string label, float ic, float hv1) Button_Face =
{
	local float sw, tw, sx, sc, sa, se, k;
	// hover: the lime brightens and light grows under it; where light cannot
	// be added, a thin Signal ring instead of a muddy wash
	if (add_ok)
	{
		draw_flag = 1;
		// light along its bottom edge, five glows across 70 % of its width, 24 du
		// deep (additive alpha counts twice); greener than Signal so it stays light
		// over the violet
		for (k = 0; k < 5; k++)
			D_Pic (x + w * (0.1 + 0.125 * k), y + h - 24, w * 0.3, 48, "gfx/neo/fx/glow.png", '0.72 1 0.16', 0.08 + 0.26 * hv1);
		draw_flag = 0;
	}
	else if (hv1 > 0.01)
		D_RStroke (x - 3, y - 3, w + 6, h + 6, 15, 1, C_SIGNAL, 0.35 * hv1);
	D_RRect (x, y, w, h, 12, vlerp (C_SIGNAL, C_SIGNAL_HI, hv1), 1);
	// the sheen on its entry, or each time it comes on
	// the entry's sheen crosses as the wipe ends, 180 ms; a hover's from outside, 450 ms
	sw = (now - sh_e0[bt_k]) / 0.18;
	se = TRUE;
	if (sw < 0 || sw >= 1)
	{
		se = FALSE;
		sw = (now - sh_t0[bt_k]) / 0.45;
		if (!bt_on || sh_t0[bt_k] <= 0)
			sw = 1;
	}
	if (sw >= 0 && sw < 1 && !reduce_motion)
	{
		// a band about 24 du wide leaning 12 degrees with the type; it fades out
		// towards both ends, so no edge cuts it and the corners stay clean
		sx = se ? x - 38 + ease_inout (sw) * (w - 20) : x - 120 + ease_inout (sw) * (w + 120);
		sc = sx + 48;
		sa = clamp01 ((sc - x - 10) / (w * 0.18)) * clamp01 ((x + w - 10 - sc) / (w * 0.18));
		Clip_Push (x, y, w, h);
		D_Pic (sx, y, 120, h, "gfx/neo/fx/sheen.png", C_WHITE, 0.45 * sa);
		Clip_Pop ();
	}
	tw = T_Width (label, FAM_B, 16, 0.1);
	if (ic >= 0)
	{
		T_Draw (x + (w - tw - 30) / 2, y + h / 2 + 6, label, FAM_B, 16, C_INK, 1, 0.1);
		D_Icon (ic, x + (w - tw - 30) / 2 + tw + 10 + 3 * hv1, y + h / 2 - 10, 20, C_INK, 1);
	}
	else
		T_DrawA (x + w / 2, y + h / 2 + 6, label, FAM_B, 16, C_INK, 1, 0.1, 1);
};

// a primary button
float(float id, float x, float y, float w, float h, string label, float ic, float enabled, float focused) Button =
{
	local float hv1, lift, on, wk, e, u;
	on = (enabled && (hot == id || focused));
	hv1 = Hover (id, on);
	Hit (id, x, y, w, h);
	if (!enabled)
	{
		D_RRect (x, y, w, h, 12, C_WHITE, 0.06);
		T_DrawA (x + w / 2, y + h / 2 + 6, label, FAM_B, 16, C_SMOKE, 1, 0.1, 1);
		return FALSE;
	}
	// the sheen plays once each time the button comes on, per button
	bt_k = id - floor (id / HV_MAX) * HV_MAX;
	if (on && !sh_was[bt_k])
		sh_t0[bt_k] = now;
	sh_was[bt_k] = on;
	bt_on = on;
	// the lift follows the pointer only, so buttons in a row stay level
	lift = 3 * Hover (id + 768, hot == id);
	if (lift * du < 0.5)
		lift = 0;
	y = y - lift;
	// entering, it comes last, once its slab is 80 % in; leaving, it goes first
	wk = fade;
	if (wk < 0.8)
	{
		bt_in[bt_k] = -1;
		return on;
	}
	if (bt_in[bt_k] < 0)
	{
		bt_in[bt_k] = now;
		sh_e0[bt_k] = reduce_motion ? -1 : now + 0.14;
	}
	u = reduce_motion ? 1 : (now - bt_in[bt_k]) / 0.2;
	fade = 1;
	if (u >= 1)
	{
		Button_Face (x, y, w, h, label, ic, hv1);
		fade = wk;
		return on;
	}
	// a 200 ms wipe at full strength with the 12-degree feathered edge over the
	// face and its light, never a half-faded lime, 24 du in at once
	e = ease_outc (u);
	Wipe_Begin (x - 8, y - 8, h + 40, x + 16 + (w - 8) * e, y + h + 32);
	while (Wipe_Next ())
		Button_Face (x, y, w, h, label, ic, hv1);
	fade = wk;
	return on;
};

// a secondary (outline) button; tint for its hover (Bone, or Ember for Quit)
float(float id, float x, float y, float w, float h, string label, float ic, float enabled, float focused, vector tint) Button2 =
{
	local float hv1, tw, on, fx, dz;
	on = (enabled && (hot == id || focused));
	hv1 = Hover (id, on);
	Hit (id, x, y, w, h);
	if (!enabled)
	{
		D_RStroke (x, y, w, h, 12, 1, C_WHITE, 0.08);
		T_DrawA (x + w / 2, y + h / 2 + 6, label, FAM_B, 16, C_SMOKE, 0.8, 0.1, 1);
		return FALSE;
	}
	// Ember marks a destructive action at rest too: its edge and icon, never its label
	dz = (tint == C_EMBER);
	D_RRect (x, y, w, h, 12, tint, (dz ? 0.12 : 0.08) * hv1);
	// focus: one 2 du Signal edge in the hairline's place, as every other focus
	if (focused)
		D_RStroke (x, y, w, h, 12, 2, C_SIGNAL, 1);
	else if (dz)
		D_RStroke (x, y, w, h, 12, 1, C_EMBER, 0.6 + 0.3 * hv1);
	else
		D_RStroke (x, y, w, h, 12, 1, vlerp (C_WHITE, tint, hv1), 0.18 + 0.5 * hv1);
	tw = T_Width (label, FAM_B, 16, 0.1);
	if (ic >= 0)
	{
		fx = x + (w - tw - 30) / 2;
		D_Icon (ic, fx, y + h / 2 - 10, 20, dz ? C_EMBER : vlerp (C_BONE, tint, hv1), 1);
		T_Draw (fx + 30, y + h / 2 + 6, label, FAM_B, 16, dz ? C_BONE : vlerp (C_BONE, tint, hv1), 1, 0.1);
	}
	else
		T_DrawA (x + w / 2, y + h / 2 + 6, label, FAM_B, 16, vlerp (C_BONE, tint, hv1), 1, 0.1, 1);
	return on;
};

// a list row's highlight; sel: 1 selected, 2 selected and focused
void(float id, float x, float y, float w, float h, float sel) RowBack =
{
	local float hv1, s;
	hv1 = Hover (id, hot == id);
	s = Hover (id + 512, sel > 0);
	// rows sit 2 du apart (4 for the tall ones): each takes its half of the gap,
	// so the pointer is never between rows
	Hit (id, x, y - ((h > 50) ? 2 : 1), w, h + ((h > 50) ? 4 : 2));
	if (hv1 > 0.01 || s > 0.01)
		D_RRect (x, y, w, h, 10, C_WHITE, 0.035 * hv1 * (1 - s) + 0.07 * s);
	if (s > 0.01)
		D_RRect (x, y + h / 2 - 12 * s, 3, 24 * s, 2, (sel == 2) ? C_SIGNAL : C_BONE, s);
	// hover previews the rail: short and faint, in its slot
	else if (hv1 > 0.01)
		D_RRect (x, y + h / 2 - 8 * hv1, 2, 16 * hv1, 1, C_BONE, 0.3 * hv1);
};

void(float x, float y, float h, float first, float visible, float total) Scrollbar =
{
	local float th, ty;
	if (total <= visible)
		return;
	th = max (24, h * visible / total);
	ty = y + (h - th) * first / max (1, total - visible);
	D_RRect (x, y, 3, h, 2, C_WHITE, 0.05);
	D_RRect (x, ty, 3, th, 2, C_WHITE, 0.3);
};

void(float id, float x, float y, float on, float focused) Toggle =
{
	local float k;
	// one Bone knob in every state; on fills the track Ash, Signal only under
	// the keyboard focus
	k = Hover (id + 256, on);
	D_RRect (x, y, 44, 24, 12, C_WHITE, 0.1 * (1 - k));
	if (k > 0.01)
		D_RRect (x, y, 44, 24, 12, focused ? C_SIGNAL : C_ASH, (focused ? 1 : 0.7) * k);
	D_RStroke (x, y, 44, 24, 12, 1, C_WHITE, 0.18 * (1 - k));
	D_RRect (x + 3 + 20 * k, y + 3, 18, 18, 9, C_VOID, 0.3);
	D_RRect (x + 4 + 20 * k, y + 4, 16, 16, 8, C_BONE, 1);
};

void(float id, float x, float y, float w, float v, float focused) Slider =
{
	local float hv1;
	v = clamp01 (v);
	hv1 = Hover (id, hot == id || press_id == id || focused);
	// the knob's travel inset by its radius: it never passes the track's ends
	D_RRect (x, y - 2, w, 4, 2, C_WHITE, 0.12);
	D_RRect (x, y - 2, 8 + (w - 16) * v, 4, 2, focused ? C_SIGNAL : C_ASH, focused ? 1 : 0.8);
	D_Glow (x + 8 + (w - 16) * v, y, 18, C_BONE, 0.12 * hv1);
	D_RRect (x + (w - 16) * v, y - 8, 16, 16, 8, C_BONE, 1);
};

float	caret_t;
void(float id, float x, float y, float w, float h, string text, string placeholder, float focused) Field =
{
	local float hv1, f, tw, blink, hw;
	hv1 = Hover (id, hot == id);
	f = Hover (id + 512, focused);
	Hit (id, x, y, w, h);
	// opaque enough that nothing behind shows through
	D_RRect (x, y, w, h, 12, C_SLAB, 0.92);
	D_RRect (x, y, w, h, 12, C_WHITE, 0.05 + 0.02 * hv1);
	D_RStroke (x, y, w, h, 12, 1, C_WHITE, 0.12 + 0.08 * hv1);
	if (f > 0.01)
		D_RStroke (x, y, w, h, 12, 2, C_SIGNAL, f);
	// focused, not yet editing: say how to edit, inside the field
	hw = 0;
	if (focused == 1)
		hw = T_DrawA (x + w - 16, y + h / 2 + 6, "Enter to edit", FAM_U, 15, C_SMOKE, f, 0, 2) + 16;
	t_quake = TRUE;
	if (text == "")
	{
		if (placeholder != "")
			T_Draw (x + 20, y + h / 2 + 7, placeholder, FAM_U, 18, C_SMOKE, 1, 0);
		tw = 0;
	}
	else
		tw = T_Draw (x + 20, y + h / 2 + 7, T_Fit (text, FAM_U, 18, 0, w - 44 - hw), FAM_U, 18, C_BONE, 1, 0);
	t_quake = FALSE;
	// focused 1 rings it, 2 edits it: the caret
	if (focused == 2)
	{
		blink = 0.5 + 0.5 * cos ((now - caret_t) * 5);
		D_Fill (x + 21 + tw, y + h / 2 - 12, 2, 24, C_SIGNAL, 0.3 + 0.7 * blink);
	}
};

string(string s, float c, float maxlen) Edit_Char =
{
	caret_t = now;
	if (c < 32 || c == 127 || strlen (s) >= maxlen)
		return s;
	return strcat (s, chr2str (c));
};

string(string s) Edit_Back =
{
	caret_t = now;
	if (strlen (s) <= 0)
		return s;
	return substring (s, 0, strlen (s) - 1);
};

void(float x, float y, string s) Kicker = { T_Draw (x, y, s, FAM_M, 13, C_ASH, 0.85, 0.12); };

// a search pill
void(float id, float x, float y, float w, string text, string placeholder, float focused) Search =
{
	local float hv1, f, tw;
	hv1 = Hover (id, hot == id);
	f = Hover (id + 512, focused);
	Hit (id, x, y, w, 40);
	D_RRect (x, y, w, 40, 20, C_SLAB, 0.92);
	D_RRect (x, y, w, 40, 20, C_WHITE, 0.05 + 0.02 * hv1);
	D_RStroke (x, y, w, 40, 20, 1, C_WHITE, 0.12 + 0.06 * hv1);
	if (f > 0.01)
		D_RStroke (x, y, w, 40, 20, 2, C_SIGNAL, f);
	D_Icon (IC_SEARCH, x + 14, y + 10, 20, C_ASH, 1);
	if (text == "")
	{
		T_Draw (x + 44, y + 26, placeholder, FAM_U, 16, C_SMOKE, 1, 0);
		tw = 0;
	}
	else
		tw = T_Draw (x + 44, y + 26, T_Fit (text, FAM_U, 16, 0, w - 90), FAM_U, 16, C_BONE, 1, 0);
	if (focused)
		D_Fill (x + 45 + tw, y + 10, 2, 20, C_SIGNAL, 0.3 + 0.7 * (0.5 + 0.5 * cos ((now - caret_t) * 5)));
	else
		Keycap (x + w - 38, y + 27, "/", "");
};

// a choice stepper of fixed width ending at r: chevrons at its ends, the value
// centred between, so nothing moves as the value changes
void(float r, float y, string v, float foc) Stepper =
{
	// the chevrons' ink, not their boxes, spans r - 136 to r
	D_Icon (IC_CHEV_L, r - 142, y + 18, 20, foc ? C_BONE : C_ASH, foc ? 1 : 0.8);
	D_Icon (IC_CHEV_R, r - 14, y + 18, 20, foc ? C_BONE : C_ASH, foc ? 1 : 0.8);
	T_DrawA (r - 68, y + 35, T_Fit (v, FAM_M, 15, 0, 92), FAM_M, 15, C_BONE, 1, 0, 1);
};

// a field of a detail grid: kicker over its value, one style everywhere
void(float x, float y, string k, string v, float w) KV =
{
	Kicker (x, y, k);
	T_Draw (x, y + 30, T_Fit (v, FAM_B, 18, 0, w), FAM_B, 18, C_BONE, 1, 0);
};

// the same for a field with no value
void(float x, float y, string k, string none) KV_None =
{
	Kicker (x, y, k);
	T_Draw (x, y + 30, none, FAM_B, 18, C_ASH, 0.7, 0);
};

// a toast at the bottom right; one raised with IC_REFRESH is busy, a turning
// ring of dots, until Toast_Done gives its answer
float	toast_t0;
float	toast_ic;
float	toast_busy, toast_w;
void(string s, float ic) Toast =
{
	toast_text = Keep (toast_text, s);
	toast_t0 = now;
	toast_ic = ic;
	toast_busy = (ic == IC_REFRESH);
	toast_w = 0;
};

// the busy toast answered: its text and a check, in place, for 2 s more
void(string s) Toast_Done =
{
	if (!toast_busy)
		return;
	toast_busy = FALSE;
	toast_text = Keep (toast_text, s);
	toast_ic = IC_CHECK;
	toast_t0 = max (toast_t0, now - 1.0);
};

void() Toast_Draw =
{
	local float e, x, w, k;
	if (toast_text == "")
		return;
	// a toast raised by a view change waits for the view's last stagger
	k = now - toast_t0;
	if (toast_t0 >= view_t0)
		k = now - max (toast_t0, view_t0 + ENTER_DELAY + 6 * STAGGER);
	if (k < 0)
		return;
	if (k > 3.4)
	{
		toast_text = Keep (toast_text, "");
		return;
	}
	e = ease_out (k / 0.3) * (1 - ease_in ((k - 3.0) / 0.4));
	fade = e;
	w = T_Width (toast_text, FAM_U, 16, 0) + 72;
	if (toast_w <= 0 || reduce_motion)
		toast_w = w;
	toast_w = approach (toast_w, w, 0.05);
	w = toast_w;
	x = W - MARGIN - w;
	ofs_y = 12 * (1 - e);
	// in the hint bar's row, right, where the version stands
	D_Shadow (x, H - 86, w, 40, 24, 0.5);
	D_RRect (x, H - 86, w, 40, 20, '0.09 0.08 0.13', 0.97);
	D_RStroke (x, H - 86, w, 40, 20, 1, C_WHITE, 0.12);
	if (toast_busy && !reduce_motion)
	{
		// a turn every 1.2 s, the dots behind the head fading out
		for (k = 0; k < 10; k++)
		{
			e = (now / 1.2 - k / 10) * 6.28318;
			D_Dot (x + 26 + 7 * cos (e), H - 66 + 7 * sin (e), 3, C_BONE, 1 - k / 10);
		}
	}
	else
		D_Icon (toast_ic, x + 16, H - 76, 20, C_BONE, 1);
	Clip_Push (x, H - 86, w - 12, 40);
	T_Draw (x + 46, H - 60, toast_text, FAM_U, 16, C_BONE, 1, 0);
	Clip_Pop ();
	ofs_y = 0;
	fade = 1;
};

// a short list closed by a fall: a dotted arc from under its last row to the
// slab's inner bottom-right corner, one shape (the run twice the drop, ending
// on the corner's cross), drawn on as the view comes in; none under 120 du
float	le_col;		// a column edge for the next list end to start on, or 0
void(float x0, float y0, float x1, float y1) List_End =
{
	local float u, p, px, py, lx, ly, acc;
	u = le_col;
	le_col = 0;
	if (y1 - y0 < 120)
		return;
	x0 = max (x0, x1 - 2 * (y1 - y0));
	// on the list's column edge where the run stays within 1.8 to 2.2 drops
	if (u > 0 && x1 - u >= 1.8 * (y1 - y0) && x1 - u <= 2.2 * (y1 - y0))
		x0 = u;
	p = (exiting || reduce_motion) ? 1 : ease_out ((now - view_t0 - ENTER_DELAY) / 0.9);
	lx = x0;
	ly = y0;
	acc = 10;
	for (u = 0; u <= p; u = u + 0.002)
	{
		px = x0 + (x1 - x0) * u;
		py = y0 + (y1 - y0) * u * u;
		acc = acc + sqrt ((px - lx) * (px - lx) + (py - ly) * (py - ly));
		lx = px;
		ly = py;
		if (acc < 10)
			continue;
		acc = 0;
		D_Dot (px, py, 2, C_SMOKE, 0.35);
	}
	D_RStroke (x0 - 5, y0 - 5, 10, 10, 5, 1, C_SMOKE, 0.5);
	if (p >= 0.999)
	{
		D_HLine (x1 - 6, y1, 12, C_SMOKE, 0.6);
		D_VLine (x1, y1 - 6, 12, C_SMOKE, 0.6);
	}
};

// a jump over a floor from x to x + w. mode 0: a faint dotted path; 1: a 2 du
// stroke up to the apex, its tail fading towards the launch, the fall dotted,
// with launch and landing marks; 2: as 1 with a spark at the apex
// mode -1: a family member drawn behind another, dotted on a 10 du pitch and
// left out within 40 du of the shared launch and landing; 0 dotted; 1 and 2
// a card's own, its rise a stroke and its fall dotted at half strength
void(float x, float y, float w, float hgt, vector rgb, float a, float mode) Skill_Arc =
{
	local float u, s, acc, gap, px, py, d, fam, st, sol;
	u = 0;
	acc = 0;
	fam = (mode < 0);
	if (fam)
		mode = 0;
	gap = (mode || fam) ? 10 : 12;
	while (u <= 1)
	{
		px = x + w * u;
		py = y - hgt * 4 * u * (1 - u);
		// the stroke: beads a physical pixel apart, so it reads as a line; mode 3
		// dots the rise too, solid only in the last 48 du before the apex
		sol = (mode && u <= 0.5);
		if (mode == 3 && sol)
			sol = ((px - x - w / 2) * (px - x - w / 2) + (py - y + hgt) * (py - y + hgt) < 2304);
		if (sol)
			D_DotF (px, py, 2.4, rgb, a * (0.06 + 0.94 * 4 * u * u));
		else if (acc <= 0)
		{
			if (!fam || ((px - x) * (px - x) + (py - y) * (py - y) > 1600 && (px - x - w) * (px - x - w) + (py - y) * (py - y) > 1600))
				D_Dot (px, py, 2.2, rgb, a * (mode ? 0.5 : 1));
			acc = gap;
		}
		d = w * w + (4 * hgt * (1 - 2 * u)) * (4 * hgt * (1 - 2 * u));
		st = sol ? min (1.4, 1 / du) : 1.4;
		s = st / sqrt (max (d, 1));
		acc = acc - st;
		u = u + s;
	}
	if (!mode)
		return;
	D_RStroke (x - 6, y - 6, 12, 12, 6, 1, rgb, a);
	D_HLine (x + w - 6, y, 12, rgb, a * 0.6);
	D_VLine (x + w, y - 6, 12, rgb, a * 0.6);
	if (mode == 2)
	{
		D_Spark (x + w / 2, y - hgt, 22, C_BONE, a * 0.7);
		D_Dot (x + w / 2, y - hgt, 7, C_BONE, a);
	}
};
