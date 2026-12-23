// bg.qc -- the backdrop: gradient, aurora, arena plan, jump traces, vignette,
// grain; a dark wash over a running game instead

// orb poses per view: x, y as fractions of the canvas, size in du, strength
float	orb_fx[4], orb_fy[4], orb_tx[4], orb_ty[4], orb_x[4], orb_y[4];
float	pose_t0;
float	pose_view;

vector(float v, float i) Orb_Pose =
{
	// a gentle walk of the light around the screen; <= 15 % between views
	local float sx, sy;
	sx = 0;
	sy = 0;
	if (v == V_SERVERS || v == V_DEMOS || v == V_HUB)
		sx = 0.10;
	else if (v == V_SETTINGS || v == V_ABOUT)
		sx = -0.08;
	else if (v == V_PLAY)
		sy = -0.06;
	if (i == 0)
		return [0.10 + sx, 0.98 + sy, 0];
	if (i == 1)
		return [0.44 - sx * 0.5, 1.06, 0];
	if (i == 2)
		return [0.92 - sx * 0.3, 0.04 - sy, 0];
	return [0.70 - sx, 0.62 + sy, 0];
};

void() Bg_Init =
{
	local float i;
	local vector p;
	for (i = 0; i < 4; i++)
	{
		p = Orb_Pose (V_MAIN, i);
		orb_fx[i] = orb_tx[i] = orb_x[i] = p_x;
		orb_fy[i] = orb_ty[i] = orb_y[i] = p_y;
	}
	pose_view = V_MAIN;
	precache_pic ("gfx/neo/bg/base.png");
	precache_pic ("gfx/neo/bg/orb.png");
	precache_pic ("gfx/neo/bg/grain.png");
	precache_pic ("gfx/neo/bg/vignette.png");
};

void() Bg_Pose =
{
	local float i, e;
	local vector p;
	if (view != pose_view && view != V_NONE)
	{
		for (i = 0; i < 4; i++)
		{
			orb_fx[i] = orb_x[i];
			orb_fy[i] = orb_y[i];
			p = Orb_Pose (view, i);
			orb_tx[i] = p_x;
			orb_ty[i] = p_y;
		}
		pose_t0 = now;
		pose_view = view;
	}
	e = ease_inout ((now - pose_t0) / 2.4);
	if (reduce_motion)
		e = 1;
	for (i = 0; i < 4; i++)
	{
		orb_x[i] = lerp (orb_fx[i], orb_tx[i], e);
		orb_y[i] = lerp (orb_fy[i], orb_ty[i], e);
	}
};

// a picture made for the standard scales drawn 1:1 where it can be
void(string base_name, float a) Bg_Scaled =
{
	local float si, k, f, w, h, x, y;
	local string p;
	si = Scale_Index ();
	k = scale_k[si];
	f = du / k;
	if (fabs (f - 1) < 0.12)
		f = 1;
	w = rint (1920 * k * f);
	h = rint (1080 * k * f);
	x = rint ((pw - w) / 2);
	y = rint ((ph - h) / 2);
	p = strcat (base_name, scale_tag[si], ".png");
	Pic_V ([x * pv, y * pv, 0], [w * pv, h * pv, 0], p, C_WHITE, a * fade, 0);
};

float	bg_hk;
// a rectangle of the picture, design units
void(string base_name, float a, float x0, float y0, float x1, float y1) Bg_Rect =
{
	x0 = max (x0, 0);
	y0 = max (y0, 0);
	x1 = min (x1, W);
	y1 = min (y1, H);
	if (x1 <= x0 || y1 <= y0 || a <= 0.002)
		return;
	Clip_Px (rint (x0 * du), rint (y0 * du), rint (x1 * du), rint (y1 * du));
	Bg_Scaled (base_name, a);
	drawresetcliparea ();
};

// on data screens nothing of the line art under the slabs or in their
// gutters: columns x0 to x1 from y0 down, less the content box grown by 24 du
void(string base_name, float a, float x0, float x1, float y0) Bg_Around =
{
	local float bx0, bx1, by0, by1;
	bx0 = MARGIN - 24;
	bx1 = W - MARGIN + 24;
	by0 = max (y0, 257);
	by1 = H - 88;
	Bg_Rect (base_name, a, x0, y0, x1, by0);
	Bg_Rect (base_name, a, x0, by1, x1, H);
	Bg_Rect (base_name, a, x0, by0, min (x1, bx0), by1);
	Bg_Rect (base_name, a, max (x0, bx1), by0, x1, by1);
};

void(string base_name, float a, float cx0, float cx1) Bg_ScaledClip =
{
	if (cx1 <= cx0)
		return;
	// under the same mask as the still lines from its first frame: nothing of
	// the trace crosses the title block, nor the slabs
	Bg_Around (base_name, a, cx0, cx1, 274);
};

// the picture clipped to a band of rows, full width
void(string base_name, float a, float y0, float y1) Bg_Band =
{
	if (y1 <= y0 || a <= 0.002)
		return;
	Clip_Px (0, rint (y0 * du), pw, rint (y1 * du));
	Bg_Scaled (base_name, a);
	drawresetcliparea ();
};

// the line art under the content; on data screens it fades out across the
// header band so titles and tabs sit on clean ground
float	bg_hk_from, bg_hk_to, bg_hk_t0;
// the picture clipped to a band of columns, full height
void(string base_name, float a, float x0, float x1) Bg_Cols =
{
	if (x1 <= x0 || a <= 0.002)
		return;
	Clip_Px (rint (x0 * du), 0, rint (x1 * du), ph);
	Bg_Scaled (base_name, a);
	drawresetcliparea ();
};

// on the main screen the line art keeps clear of the navigation column
float	bg_nk, bg_nk_from, bg_nk_to, bg_nk_t0;
void(string base_name, float a) Bg_Lines =
{
	local float j, an, ad;
	// the main screen's mask and the data screens' cross-fade, each whole from
	// the view's first frame: nothing shows through either while they change
	an = a * bg_nk;
	ad = a * (1 - bg_nk);
	if (an > 0.002)
	{
		for (j = 0; j < 4; j++)
			Bg_Cols (base_name, an * (j + 0.5) / 4, 700 + j * 20, 720 + j * 20);
		Bg_Cols (base_name, an, 780, W + 1000);
	}
	if (ad <= 0.002)
		return;
	// clean above y 226 and, over the content columns, down to the slabs; in
	// the outer margins a ramp from 226 to 274
	for (j = 0; j < 4; j++)
	{
		Bg_Rect (base_name, ad * (j + 0.5) / 4, 0, 226 + j * 12, MARGIN - 24, 238 + j * 12);
		Bg_Rect (base_name, ad * (j + 0.5) / 4, W - MARGIN + 24, 226 + j * 12, W, 238 + j * 12);
	}
	Bg_Around (base_name, ad, 0, W, 274);
};

void() Bg_Draw =
{
	local float i, t, s, a, wx, x, y, add, hk;
	local vector c;
	fade = 1;
	if (in_game)
	{
		Fill_V ('0 0 0', [vw, vh, 0], C_VOID, 0.72);
		Pic_V ('0 0 0', [vw, vh, 0], "gfx/neo/bg/vignette.png", C_WHITE, 0.8, 0);
		return;
	}
	Pic_Stretch ('0 0 0', [vw, vh, 0], "gfx/neo/bg/base.png", C_WHITE, 1, 0);
	Bg_Pose ();
	add = add_ok;
	hk = (view != V_MAIN && view != V_NONE);
	if (hk != bg_hk_to)
	{
		bg_hk_from = bg_hk;
		bg_hk_to = hk;
		bg_hk_t0 = now;
	}
	bg_hk = lerp (bg_hk_from, bg_hk_to, reduce_motion ? 1 : ease_inout ((now - bg_hk_t0) / 0.3));
	hk = (view == V_MAIN);
	if (hk != bg_nk_to)
	{
		bg_nk_from = bg_nk;
		bg_nk_to = hk;
		bg_nk_t0 = now;
	}
	bg_nk = lerp (bg_nk_from, bg_nk_to, reduce_motion ? 1 : ease_inout ((now - bg_nk_t0) / 0.3));
	t = reduce_motion ? 0 : now;
	for (i = 0; i < 4; i++)
	{
		x = orb_x[i] * W + 40 * sin (t * (0.11 + i * 0.023) + i * 1.7);
		y = orb_y[i] * H + 30 * cos (t * (0.09 + i * 0.019) + i * 2.3);
		if (i == 0)
		{
			// on data screens the one light that shows round the slabs, twice as
			// strong; on every screen its dim end warm magenta rather than rust
			c = '1 0.3 0.45';
			s = 1500;
			a = 0.42 * (1 + 0.9 * bg_hk);
		}
		else if (i == 1)
		{
			c = C_ORCHID;
			s = 1300;
			a = 0.36;
		}
		else if (i == 2)
		{
			c = C_TIDE;
			s = 1150;
			a = 0.24;
		}
		else
		{
			c = C_ORCHID;
			s = 950;
			a = 0.12;
		}
		a = a * (0.9 + 0.1 * sin (t * 0.5 + i));
		if (add)
		{
			draw_flag = 1;
			D_Pic (x - s / 2, y - s / 2, s, s, "gfx/neo/bg/orb.png", c * a * 0.8, 1);
			draw_flag = 0;
		}
		else
			D_Pic (x - s / 2, y - s / 2, s, s, "gfx/neo/bg/orb.png", c, min (a, 0.6));
	}
	Bg_Lines ("gfx/neo/bg/plan_", 0.06);
	// the main screen's own arc is the only one there
	Bg_Lines ("gfx/neo/bg/arcs_", 0.07 * bg_hk);
	// the trace that runs across the arcs once per view
	if (!reduce_motion)
	{
		wx = lerp (-300, W + 300, ease_inout ((now - trace_t0) / 1.4));
		if (now - trace_t0 < 1.4)
		{
			Bg_ScaledClip ("gfx/neo/bg/arcs_", 0.10 * bg_hk, wx - 300, wx - 160);
			Bg_ScaledClip ("gfx/neo/bg/arcs_", 0.20 * bg_hk, wx - 160, wx - 60);
			Bg_ScaledClip ("gfx/neo/bg/arcs_", 0.34 * bg_hk, wx - 60, wx);
		}
	}
	Pic_V ('0 0 0', [vw, vh, 0], "gfx/neo/bg/vignette.png", C_WHITE, 0.9, 0);
};

// grain over everything, 1:1, re-offset at 24 Hz
void() Grain_Draw =
{
	local float gt, gx, gy, x, y;
	if (in_game)
		return;
	gt = floor (now * 24);
	gx = fmodp (gt * 137, 512);
	gy = fmodp (gt * 311, 512);
	if (reduce_motion)
		gx = gy = 0;
	for (y = -gy; y < ph; y = y + 512)
		for (x = -gx; x < pw; x = x + 512)
			Pic_V ([x * pv, y * pv, 0], [512 * pv, 512 * pv, 0], "gfx/neo/bg/grain.png", C_WHITE, 0.02, 0);
};
