// draw.qc -- drawing in design units: rectangles snapped to physical pixels,
// pictures, rounded rectangles from corner discs, shadows, clipping, icons

string	disc_f[RADII_COUNT];
string	dot_pic[8];
string	disc_s[RADII_COUNT];
string	icon_pic[ICON_SIZES];
string	ring_pic[4];
string	contour_pic[4];
float	clip_on;
float	clip_x, clip_y, clip_w, clip_h;		// current clip, design units
float	fade;								// global alpha factor (view exits)
float	ofs_x, ofs_y;
float	draw_flag;							// 1 additive
float	add_ok;								// additive light is wanted (neo_additive); the one switch

void() Draw_Init =
{
	local float i;
	for (i = 0; i < RADII_COUNT; i++)
	{
		disc_f[i] = strzone (strcat ("gfx/neo/c/f", ftos (radii[i]), ".png"));
		disc_s[i] = strzone (strcat ("gfx/neo/c/s", ftos (radii[i]), ".png"));
		precache_pic (disc_f[i]);
		precache_pic (disc_s[i]);
	}
	for (i = 2; i < 8; i++)
	{
		dot_pic[i] = strzone (strcat ("gfx/neo/c/d", ftos (i), ".png"));
		precache_pic (dot_pic[i]);
	}
	for (i = 0; i < ICON_SIZES; i++)
	{
		icon_pic[i] = strzone (strcat ("gfx/neo/ic/i", ftos (icon_px[i]), ".png"));
		precache_pic (icon_pic[i]);
	}
	for (i = 0; i < 4; i++)
	{
		ring_pic[i] = strzone (strcat ("gfx/neo/fx/ring_", scale_tag[i], ".png"));
		contour_pic[i] = strzone (strcat ("gfx/neo/bg/contour_", scale_tag[i], ".png"));
	}
	fade = 1;
};

// the three primitives every drawing goes through, in virtual coordinates.
// With neo_fallbacks on, a fill is a white picture and source rectangles get a
// hair more than their size, for a client that rounds fills to whole virtual
// units or cuts source rectangles to whole texels; off, the plain builtins.
#define	WHITE_PIC	"gfx/neo/fx/white.png"
#define	SUB_EPS		0.00001
float	fb_on;		// neo_fallbacks, read once a frame

void(vector pos, vector size, vector rgb, float a) Fill_V =
{
	if (fb_on)
		drawsubpic (pos, size, WHITE_PIC, '0.25 0.25 0', '0.5 0.5 0', rgb, a, draw_flag);
	else
		drawfill (pos, size, rgb, a, draw_flag);
};

void(vector pos, vector size, string pic, vector sp, vector ss, vector rgb, float a, float flag) Sub_V =
{
	if (fb_on)
	{
		sp_x = sp_x + SUB_EPS;
		sp_y = sp_y + SUB_EPS;
		ss_x = ss_x + SUB_EPS;
		ss_y = ss_y + SUB_EPS;
	}
	drawsubpic (pos, size, pic, sp, ss, rgb, a, flag);
};

void(vector pos, vector size, string pic, vector rgb, float a, float flag) Pic_V =
{
	if (fb_on)
		drawsubpic (pos, size, pic, [SUB_EPS, SUB_EPS, 0], [1 + SUB_EPS, 1 + SUB_EPS, 0], rgb, a, flag);
	else
		drawpic (pos, pic, size, rgb, a, flag);
};

// a picture drawn stretched whose opposite edges differ: its source inset by
// half a texel, so a client that repeats textures at the edges cannot bleed
// one edge into the other
void(vector pos, vector size, string pic, vector rgb, float a, float flag) Pic_Stretch =
{
	local vector s;
	s = drawgetimagesize (pic);
	if (s_x < 2 || s_y < 2)
	{
		Pic_V (pos, size, pic, rgb, a, flag);
		return;
	}
	drawsubpic (pos, size, pic, [0.5 / s_x, 0.5 / s_y, 0], [1 - 1 / s_x, 1 - 1 / s_y, 0], rgb, a, flag);
};

// the standard scale nearest du: 0 720p, 1 1080p, 2 1440p, 3 2160p
float() Scale_Index =
{
	local float i, best, bd, d;
	best = 0;
	bd = 999;
	for (i = 0; i < 4; i++)
	{
		d = fabs (du - scale_k[i]);
		if (d < bd)
		{
			bd = d;
			best = i;
		}
	}
	return best;
};

// physical edge of a design coordinate
float(float v) Px = { return rint (v * du); };

void(float x, float y, float w, float h, vector rgb, float a) D_Fill =
{
	local float x0, y0, x1, y1;
	a = a * fade;
	if (a <= 0.002 || w <= 0 || h <= 0)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	x0 = rint (x * du);
	y0 = rint (y * du);
	x1 = rint ((x + w) * du);
	y1 = rint ((y + h) * du);
	if (x1 <= x0 || y1 <= y0)
		return;
	Fill_V ([x0 * pv, y0 * pv, 0], [(x1 - x0) * pv, (y1 - y0) * pv, 0], rgb, a);
};

// a rectangle in physical pixels, for hairlines
void(float x0, float y0, float w, float h, vector rgb, float a) D_FillP =
{
	a = a * fade;
	if (a <= 0.002 || w <= 0 || h <= 0)
		return;
	Fill_V ([x0 * pv, y0 * pv, 0], [w * pv, h * pv, 0], rgb, a);
};

void(float x, float y, float w, float h, string pic, vector rgb, float a) D_Pic =
{
	a = a * fade;
	if (a <= 0.002 || w <= 0 || h <= 0)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	Pic_V ([x * du * pv, y * du * pv, 0], [w * du * pv, h * du * pv, 0], pic, rgb, a, draw_flag);
};

void(float x, float y, float w, float h, string pic, float sx, float sy, float sw, float sh, vector rgb, float a) D_Sub =
{
	a = a * fade;
	if (a <= 0.002 || w <= 0 || h <= 0)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	Sub_V ([x * du * pv, y * du * pv, 0], [w * du * pv, h * du * pv, 0], pic, [sx, sy, 0], [sw, sh, 0], rgb, a, draw_flag);
};

// in physical pixels
void(float x, float y, float w, float h, string pic, float sx, float sy, float sw, float sh, vector rgb, float a) D_SubP =
{
	a = a * fade;
	if (a <= 0.002)
		return;
	Sub_V ([x * pv, y * pv, 0], [w * pv, h * pv, 0], pic, [sx, sy, 0], [sw, sh, 0], rgb, a, 0);
};

// the corner disc for a physical radius: the largest that fits
float(float rp) Disc_Index =
{
	local float i;
	for (i = RADII_COUNT - 1; i > 0; i--)
		if (radii[i] <= rp)
			return i;
	return 0;
};

void(float x, float y, float w, float h, float r, vector rgb, float a) D_RRect =
{
	local float x0, y0, x1, y1, rp, i;
	local string p;
	a = a * fade;
	if (w <= 0 || h <= 0)
		return;
	if (a <= 0.002)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	x0 = rint (x * du);
	y0 = rint (y * du);
	x1 = rint ((x + w) * du);
	y1 = rint ((y + h) * du);
	rp = rint (r * du);
	rp = min (rp, floor ((x1 - x0) / 2), floor ((y1 - y0) / 2));
	if (rp < 2)
	{
		Fill_V ([x0 * pv, y0 * pv, 0], [(x1 - x0) * pv, (y1 - y0) * pv, 0], rgb, a);
		return;
	}
	i = Disc_Index (rp);
	rp = radii[i];
	p = disc_f[i];
	Sub_V ([x0 * pv, y0 * pv, 0], [rp * pv, rp * pv, 0], p, '0 0 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([(x1 - rp) * pv, y0 * pv, 0], [rp * pv, rp * pv, 0], p, '0.5 0 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([x0 * pv, (y1 - rp) * pv, 0], [rp * pv, rp * pv, 0], p, '0 0.5 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([(x1 - rp) * pv, (y1 - rp) * pv, 0], [rp * pv, rp * pv, 0], p, '0.5 0.5 0', '0.5 0.5 0', rgb, a, 0);
	if (x1 - x0 > 2 * rp)
	{
		Fill_V ([(x0 + rp) * pv, y0 * pv, 0], [(x1 - x0 - 2 * rp) * pv, rp * pv, 0], rgb, a);
		Fill_V ([(x0 + rp) * pv, (y1 - rp) * pv, 0], [(x1 - x0 - 2 * rp) * pv, rp * pv, 0], rgb, a);
	}
	if (y1 - y0 > 2 * rp)
		Fill_V ([x0 * pv, (y0 + rp) * pv, 0], [(x1 - x0) * pv, (y1 - y0 - 2 * rp) * pv, 0], rgb, a);
};

// a lit top: a rounded rectangle's top corners and the band between them,
// then a picture under it to y + h, one physical row after the other
void(float x, float y, float w, float h, float r, string pic, vector rgb, float a) D_RRectLit =
{
	local float x0, y0, x1, y1, rp, i;
	local string p;
	a = a * fade;
	if (w <= 0 || h <= 0 || a <= 0.002)
		return;
	x0 = rint ((x + ofs_x) * du);
	y0 = rint ((y + ofs_y) * du);
	x1 = rint ((x + ofs_x + w) * du);
	y1 = rint ((y + ofs_y + h) * du);
	i = Disc_Index (min (rint (r * du), floor ((x1 - x0) / 2), y1 - y0));
	rp = radii[i];
	p = disc_f[i];
	Sub_V ([x0 * pv, y0 * pv, 0], [rp * pv, rp * pv, 0], p, '0 0 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([(x1 - rp) * pv, y0 * pv, 0], [rp * pv, rp * pv, 0], p, '0.5 0 0', '0.5 0.5 0', rgb, a, 0);
	Fill_V ([(x0 + rp) * pv, y0 * pv, 0], [(x1 - x0 - 2 * rp) * pv, rp * pv, 0], rgb, a);
	if (y1 - y0 > rp)
		Pic_V ([x0 * pv, (y0 + rp) * pv, 0], [(x1 - x0) * pv, (y1 - y0 - rp) * pv, 0], pic, rgb, a, 0);
};

// a 1 px outline (physical), inset by k pixels
void(float x0, float y0, float x1, float y1, float rp, vector rgb, float a) D_RStrokeP =
{
	local float i;
	local string p;
	if (rp < 2)
	{
		D_FillP (x0, y0, x1 - x0, 1, rgb, a / fade);
		D_FillP (x0, y1 - 1, x1 - x0, 1, rgb, a / fade);
		D_FillP (x0, y0 + 1, 1, y1 - y0 - 2, rgb, a / fade);
		D_FillP (x1 - 1, y0 + 1, 1, y1 - y0 - 2, rgb, a / fade);
		return;
	}
	i = Disc_Index (rp);
	rp = radii[i];
	p = disc_s[i];
	Sub_V ([x0 * pv, y0 * pv, 0], [rp * pv, rp * pv, 0], p, '0 0 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([(x1 - rp) * pv, y0 * pv, 0], [rp * pv, rp * pv, 0], p, '0.5 0 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([x0 * pv, (y1 - rp) * pv, 0], [rp * pv, rp * pv, 0], p, '0 0.5 0', '0.5 0.5 0', rgb, a, 0);
	Sub_V ([(x1 - rp) * pv, (y1 - rp) * pv, 0], [rp * pv, rp * pv, 0], p, '0.5 0.5 0', '0.5 0.5 0', rgb, a, 0);
	if (x1 - x0 > 2 * rp)
	{
		Fill_V ([(x0 + rp) * pv, y0 * pv, 0], [(x1 - x0 - 2 * rp) * pv, pv, 0], rgb, a);
		Fill_V ([(x0 + rp) * pv, (y1 - 1) * pv, 0], [(x1 - x0 - 2 * rp) * pv, pv, 0], rgb, a);
	}
	if (y1 - y0 > 2 * rp)
	{
		Fill_V ([x0 * pv, (y0 + rp) * pv, 0], [pv, (y1 - y0 - 2 * rp) * pv, 0], rgb, a);
		Fill_V ([(x1 - 1) * pv, (y0 + rp) * pv, 0], [pv, (y1 - y0 - 2 * rp) * pv, 0], rgb, a);
	}
};

// an outline of physical width wp (1 or 2 px at 1080p, more above)
void(float x, float y, float w, float h, float r, float wd, vector rgb, float a) D_RStroke =
{
	local float x0, y0, x1, y1, rp, k, n;
	a = a * fade;
	if (a <= 0.002 || w <= 0 || h <= 0)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	x0 = rint (x * du);
	y0 = rint (y * du);
	x1 = rint ((x + w) * du);
	y1 = rint ((y + h) * du);
	rp = rint (r * du);
	rp = min (rp, floor ((x1 - x0) / 2), floor ((y1 - y0) / 2));
	n = max (1, rint (wd * du));
	for (k = 0; k < n; k++)
		D_RStrokeP (x0 + k, y0 + k, x1 - k, y1 - k, rp - k, rgb, a);
};

// a soft drop shadow around a rectangle; m = spread in design units
void(float x, float y, float w, float h, float m, float a) D_Shadow =
{
	local string p;
	local float t;
	a = a * fade;
	if (a <= 0.002)
		return;
	p = "gfx/neo/fx/shadow.png";
	t = 1 / 3;
	y = y + m * 0.25;
	D_Sub (x - m, y - m, m, m, p, 0, 0, t, t, C_BLACK, a);
	D_Sub (x + w, y - m, m, m, p, 2 * t, 0, t, t, C_BLACK, a);
	D_Sub (x - m, y + h, m, m, p, 0, 2 * t, t, t, C_BLACK, a);
	D_Sub (x + w, y + h, m, m, p, 2 * t, 2 * t, t, t, C_BLACK, a);
	D_Sub (x, y - m, w, m, p, t, 0, t, t, C_BLACK, a);
	D_Sub (x, y + h, w, m, p, t, 2 * t, t, t, C_BLACK, a);
	D_Sub (x - m, y, m, h, p, 0, t, t, t, C_BLACK, a);
	D_Sub (x + w, y, m, h, p, 2 * t, t, t, t, C_BLACK, a);
	D_Sub (x, y, w, h, p, t, t, t, t, C_BLACK, a);
};

// a clip in whole pixels, passed a quarter pixel in so that a scissor's
// floor and ceil and an exact cut at pixel centres all keep exactly these
// pixels: 1 px slices side by side neither overlap nor leave a seam
void(float x0, float y0, float x1, float y1) Clip_Px =
{
	drawsetcliparea ((x0 + 0.25) * pv, (y0 + 0.25) * pv, max (0, x1 - x0 - 0.25) * pv, max (0, y1 - y0 - 0.5) * pv);
};

// clipping, design units; nested clips intersect
void(float x, float y, float w, float h) Clip_Set =
{
	local float x0, y0, x1, y1;
	w = max (0, w);
	h = max (0, h);
	x = x + ofs_x;
	y = y + ofs_y;
	if (clip_on)
	{
		x0 = max (x, clip_x);
		y0 = max (y, clip_y);
		x1 = min (x + w, clip_x + clip_w);
		y1 = min (y + h, clip_y + clip_h);
		x = x0;
		y = y0;
		w = max (0, x1 - x0);
		h = max (0, y1 - y0);
	}
	clip_on = TRUE;
	clip_x = x;
	clip_y = y;
	clip_w = w;
	clip_h = h;
	Clip_Px (rint (x * du), rint (y * du), rint ((x + w) * du), rint ((y + h) * du));
};

void() Clip_Reset =
{
	clip_on = FALSE;
	drawresetcliparea ();
};

// a clip inside the current one, undone by Clip_Pop; four deep
float	clip_sp;
float	clip_s_on[4], clip_s_x[4], clip_s_y[4], clip_s_w[4], clip_s_h[4];

void(float x, float y, float w, float h) Clip_Push =
{
	local float i;
	i = min (clip_sp, 3);
	clip_s_on[i] = clip_on;
	clip_s_x[i] = clip_x;
	clip_s_y[i] = clip_y;
	clip_s_w[i] = clip_w;
	clip_s_h[i] = clip_h;
	clip_sp = clip_sp + 1;
	Clip_Set (x, y, w, h);
};

void() Clip_Pop =
{
	local float i;
	if (clip_sp <= 0)
		return;
	clip_sp = clip_sp - 1;
	i = min (clip_sp, 3);
	clip_on = clip_s_on[i];
	clip_x = clip_s_x[i];
	clip_y = clip_s_y[i];
	clip_w = clip_s_w[i];
	clip_h = clip_s_h[i];
	if (clip_on)
		Clip_Px (rint (clip_x * du), rint (clip_y * du), rint ((clip_x + clip_w) * du), rint ((clip_y + clip_h) * du));
	else
		drawresetcliparea ();
};

// a wipe whose edge leans 12 degrees with the type and is feathered over
// 6 du: the area cut into 3 du bands, each drawn solid up to its edge, then
// as a ramp of pixel-wide slices. Wipe_Begin, then draw once for each
// Wipe_Next that returns TRUE; the edge passes ex at height yb
float	wp_x0, wp_y0, wp_ex, wp_yb, wp_sl, wp_n, wp_b, wp_j, wp_nf, wp_sw, wp_px, wp_fade, wp_open;
void(float x0, float y0, float h, float ex, float yb) Wipe_Begin =
{
	wp_x0 = x0;
	wp_y0 = y0;
	wp_ex = ex;
	wp_yb = yb;
	wp_sl = 3;
	wp_n = ceil (h / wp_sl);
	wp_sw = max (1, floor (du));
	wp_nf = max (2, rint (6 * du / wp_sw));
	wp_b = 0;
	wp_j = -2;
	wp_fade = fade;
	wp_open = FALSE;
};

float() Wipe_Next =
{
	local float sy;
	if (wp_open)
	{
		Clip_Pop ();
		wp_open = FALSE;
	}
	while (1)
	{
		wp_j = wp_j + 1;
		if (wp_j >= wp_nf)
		{
			wp_j = -1;
			wp_b = wp_b + 1;
		}
		if (wp_b >= wp_n)
		{
			fade = wp_fade;
			return FALSE;
		}
		sy = wp_y0 + wp_b * wp_sl;
		if (wp_j < 0)
		{
			wp_px = rint ((wp_ex + 0.2126 * (wp_yb - sy - wp_sl / 2) + ofs_x) * du);
			if (wp_px / du - ofs_x <= wp_x0)
				continue;
			Clip_Push (wp_x0, sy, wp_px / du - ofs_x - wp_x0, wp_sl);
			fade = wp_fade;
		}
		else
		{
			Clip_Push ((wp_px + wp_j * wp_sw) / du - ofs_x, sy, wp_sw / du, wp_sl);
			fade = wp_fade * (1 - (wp_j + 0.5) / wp_nf);
		}
		wp_open = TRUE;
		return TRUE;
	}
	return FALSE;
};

// an icon centred in a box of size s at (x, y)
void(float ic, float x, float y, float s, vector rgb, float a) D_Icon =
{
	local float sp, i, best, bd, d, cell, col, row, px, n;
	local string p;
	a = a * fade;
	if (a <= 0.002)
		return;
	// never under 12 px: grown about its centre
	if (s * du < 12)
	{
		x = x - (12 / du - s) / 2;
		y = y - (12 / du - s) / 2;
		s = 12 / du;
	}
	sp = s * du;
	best = 0;
	bd = 9999;
	for (i = 0; i < ICON_SIZES; i++)
	{
		d = fabs (icon_px[i] - sp);
		if (d < bd)
		{
			bd = d;
			best = i;
		}
	}
	px = icon_px[best];
	if (fabs (px - sp) < sp * 0.1)
		sp = px;
	cell = px + 2;
	x = x + ofs_x;
	y = y + ofs_y;
	col = ic - floor (ic / ICON_COLS) * ICON_COLS;
	row = floor (ic / ICON_COLS);
	n = ICON_COLS * cell;
	x = rint ((x + s / 2) * du - sp / 2);
	y = rint ((y + s / 2) * du - sp / 2);
	p = icon_pic[best];
	Sub_V ([x * pv, y * pv, 0], [sp * pv, sp * pv, 0], p,
		[(col * cell + 1) / n, (row * cell + 1) / (ICON_ROWS * cell), 0],
		[px / n, px / (ICON_ROWS * cell), 0], rgb, a, 0);
};

// a soft round glow centred at (x, y) with radius r
void(float x, float y, float r, vector rgb, float a) D_Glow =
{
	D_Pic (x - r, y - r, 2 * r, 2 * r, "gfx/neo/fx/glow.png", rgb, a);
};

void(float x, float y, float r, vector rgb, float a) D_Spark =
{
	D_Pic (x - r, y - r, 2 * r, 2 * r, "gfx/neo/fx/spark.png", rgb, a);
};

// a round dot at any sub-pixel position: the beads of a stroke
void(float x, float y, float d, vector rgb, float a) D_DotF =
{
	local float rp;
	a = a * fade;
	if (a <= 0.002 || d <= 0)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	rp = d * du / 2;
	Sub_V ([(x * du - rp) * pv, (y * du - rp) * pv, 0], [2 * rp * pv, 2 * rp * pv, 0], disc_f[Disc_Index (max (2, rint (rp)))], '0 0 0', '1 1 0', rgb, a, 0);
};

// a round dot of diameter d centred at (x, y); a small one is one picture
// drawn 1:1 on whole pixels, so a dotted line keeps one shape
void(float x, float y, float d, vector rgb, float a) D_Dot =
{
	local float rp, n;
	a = a * fade;
	if (a <= 0.002 || d <= 0)
		return;
	x = x + ofs_x;
	y = y + ofs_y;
	n = max (2, rint (d * du));
	if (n < 8)
	{
		Sub_V ([rint (x * du - n / 2) * pv, rint (y * du - n / 2) * pv, 0], [n * pv, n * pv, 0], dot_pic[n], '0 0 0', '1 1 0', rgb, a, 0);
		return;
	}
	rp = d * du / 2;
	Sub_V ([(x * du - rp) * pv, (y * du - rp) * pv, 0], [2 * rp * pv, 2 * rp * pv, 0], disc_f[Disc_Index (max (2, rint (rp)))], '0 0 0', '1 1 0', rgb, a, 0);
};

// n dots spaced evenly by length round an ellipse, those on its far half at
// a_back, the near half at a
void(float cx, float cy, float rx, float ry, float n, float d, vector rgb, float a, float a_back) D_DotEllipse =
{
	local float k, f, len, acc, px, py, qx, qy, step, next;
	len = 0;
	px = cx + rx;
	py = cy;
	for (k = 1; k <= 180; k++)
	{
		f = k * 6.28318 / 180;
		qx = cx + rx * cos (f);
		qy = cy + ry * sin (f);
		len = len + sqrt ((qx - px) * (qx - px) + (qy - py) * (qy - py));
		px = qx;
		py = qy;
	}
	step = len / n;
	acc = 0;
	next = 0;
	px = cx + rx;
	py = cy;
	for (k = 0; k <= 720 && next < len - step / 2; k++)
	{
		f = k * 6.28318 / 720;
		qx = cx + rx * cos (f);
		qy = cy + ry * sin (f);
		acc = acc + sqrt ((qx - px) * (qx - px) + (qy - py) * (qy - py));
		px = qx;
		py = qy;
		if (acc >= next)
		{
			D_Dot (qx, qy, d, rgb, (qy < cy) ? a_back : a);
			next = next + step;
		}
	}
};

// a horizontal hairline that fades out at both ends
void(float x, float y, float w, vector rgb, float a) D_HLineSoft =
{
	local float y0;
	x = x + ofs_x;
	y = y + ofs_y;
	y0 = rint (y * du);
	a = a * fade;
	if (a <= 0.002)
		return;
	Pic_V ([rint (x * du) * pv, y0 * pv, 0], [(rint ((x + w) * du) - rint (x * du)) * pv, pv, 0], "gfx/neo/fx/hgrad.png", rgb, a, 0);
};

// a hairline, one physical pixel, horizontal
void(float x, float y, float w, vector rgb, float a) D_HLine =
{
	x = x + ofs_x;
	y = y + ofs_y;
	D_FillP (rint (x * du), rint (y * du), rint ((x + w) * du) - rint (x * du), max (1, rint (du * 0.75)), rgb, a);
};

void(float x, float y, float h, vector rgb, float a) D_VLine =
{
	x = x + ofs_x;
	y = y + ofs_y;
	D_FillP (rint (x * du), rint (y * du), max (1, rint (du * 0.75)), rint ((y + h) * du) - rint (y * du), rgb, a);
};
