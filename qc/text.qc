// text.qc -- text from the glyph atlases (fontdata.qc): the atlas nearest a
// size, advances and kerning per face, pens snapped to physical pixels

// private codes in the menu's own strings
#define	CH_RARR		1
#define	CH_LARR		2
#define	CH_UARR		3
#define	CH_DARR		4
#define	CH_MDOT		5
#define	CH_BULLET	6
#define	CH_EMDASH	7
#define	CH_ELLIPS	8
#define	CH_TIMES	11
#define	CH_DEG		12
#define	CH_TRIUP	14
#define	CH_TRIDN	15
#define	CH_ENDASH	17

string	S_RARR, S_LARR, S_UARR, S_DARR, S_MDOT, S_ELLIPS, S_TRIUP, S_TRIDN, S_EMDASH, S_UPDN, S_LR;
float	t_quake;	// strings are Quake names: high bit and specials mapped

void() Text_Init =
{
	local float i;
	S_RARR = strzone (chr2str (CH_RARR));
	S_LARR = strzone (chr2str (CH_LARR));
	S_UARR = strzone (chr2str (CH_UARR));
	S_DARR = strzone (chr2str (CH_DARR));
	S_MDOT = strzone (chr2str (CH_MDOT));
	S_ELLIPS = strzone (chr2str (CH_ELLIPS));
	S_TRIUP = strzone (chr2str (CH_TRIUP));
	S_TRIDN = strzone (chr2str (CH_TRIDN));
	S_EMDASH = strzone (chr2str (CH_EMDASH));
	S_UPDN = strzone (chr2str (CH_UARR, CH_DARR));
	S_LR = strzone (chr2str (CH_LARR, CH_RARR));
	for (i = 0; i < ATL_COUNT; i++)
		precache_pic (atl_pic[i]);
};

// a Quake character as the atlases have it
float(float c) Text_QuakeChar =
{
	if (c >= 0xe000 && c < 0xe100)
		c = c - 0xe000;
	if (c >= 128 && c < 256)
		c = c - 128;
	if (c >= 128)
		return '?';
	if (c >= 32)
		return c;
	if (c >= 18 && c <= 27)
		return '0' + c - 18;
	if (c == 16)
		return '[';
	if (c == 17)
		return ']';
	if (c == 28 || c == 5 || c == 14 || c == 15)
		return CH_MDOT;
	if (c >= 29 && c <= 31)
		return '-';
	if (c == 1 || c == 2 || c == 3)
		return '-';
	return ' ';
};

// the code a glyph of s at i is drawn with
float	t_high;	// the last code came from a high-bit Quake letter
float(string s, float i) Text_Code =
{
	local float c;
	c = str2chr (s, i);
	t_high = FALSE;
	if (t_quake)
	{
		t_high = ((c >= 160 && c < 256) || (c >= 0xe0a0 && c < 0xe100));
		return Text_QuakeChar (c);
	}
	if (c >= 0xe000 && c < 0xe100)
		return Text_QuakeChar (c);
	if (c >= 128)
		return '?';
	return c;
};

// the atlas for a family at a physical pixel size; t_scale is set to the
// factor it is drawn at (1 where the size snaps to the atlas)
float	t_scale;
float	t_px;

float(float fam, float sp) Text_Atlas =
{
	local float i, first, n, best, bd, d;
	first = fam_first[fam];
	n = fam_count[fam];
	best = first;
	bd = 99999;
	for (i = first; i < first + n; i++)
	{
		d = fabs (atl_px[i] - sp);
		if (d < bd)
		{
			bd = d;
			best = i;
		}
	}
	if (bd <= sp * 0.07)
		sp = atl_px[best];
	t_px = sp;
	t_scale = sp / atl_px[best];
	return best;
};

// the kerning of the pair p c in em: a binary search in the pairs of p
float(float face, float p, float c) Text_Kern =
{
	local float lo, hi, mid, v, rc;
	if (p < 0 || p == ' ' || c == ' ')
		return 0;
	lo = kern_start[face * 128 + p];
	hi = kern_start[face * 128 + p + 1] - 1;
	while (lo <= hi)
	{
		mid = floor ((lo + hi) / 2);
		v = kern_pair[mid];
		rc = v - floor (v / 128) * 128;
		if (rc == c)
			return (floor (v / 128) - 1024) / 2000;
		if (rc < c)
			lo = mid + 1;
		else
			hi = mid - 1;
	}
	return 0;
};

// the advance of code c in physical pixels at sp; a space keeps a quarter em
// and 4 px, so word gaps survive small sizes
float(float face, float c, float sp) Text_AdvPx =
{
	local float a;
	a = face_adv[face * 128 + c] * sp;
	if (c == ' ')
		a = max (a, max (0.26 * sp, 4));
	return a;
};

// width in design units; track in em
float(string s, float fam, float size, float track) T_Width =
{
	local float i, n, c, p, face, w, caps, sp;
	n = strlen (s);
	if (!n)
		return 0;
	size = max (size, ((fam == FAM_M) ? 11 : ((fam == FAM_U || fam == FAM_B) ? 12 : 10)) / du);
	face = fam_face[fam];
	Text_Atlas (fam, size * du);
	sp = t_px;
	caps = (atl_caps[fam_first[fam]] || fam == FAM_H || fam == FAM_G);
	w = 0;
	p = -1;
	for (i = 0; i < n; i++)
	{
		c = Text_Code (s, i);
		if (caps && c >= 'a' && c <= 'z')
			c = c - 32;
		if (p >= 0)
			w = w + Text_AdvPx (face, p, sp) + Text_Kern (face, p, c) * sp + track * sp;
		p = c;
	}
	w = w + Text_AdvPx (face, p, sp);
	return w / du;
};
// draws s with its baseline at y; returns the width in design units.
// rise and fadein give per-letter motion: letter k is offset by
// rise * (1 - e_k) and faded by e_k where e_k comes from t_stagger.
float	t_stag_t;		// seconds since the reveal began, < 0 for none
float	t_stag_step;	// delay per letter
float	t_stag_dur;		// each letter's duration
float	t_stag_rise;	// design units

float(float x, float y, string s, float fam, float size, vector rgb, float a, float track) T_Draw =
{
	local float i, n, c, p, face, caps, atl, sp, sc, pen, base, gx, gy, cw, ch, cols, rows, slot, col, row;
	local float tr, e, la, dy;
	local string pic;
	n = strlen (s);
	if (!n)
		return 0;
	a = a * fade;
	size = max (size, ((fam == FAM_M) ? 11 : ((fam == FAM_U || fam == FAM_B) ? 12 : 10)) / du);
	face = fam_face[fam];
	sp = size * du;
	atl = Text_Atlas (fam, sp);
	sp = t_px;
	sc = t_scale;
	caps = atl_caps[atl];
	pic = atl_pic[atl];
	cols = atl_cols[atl];
	rows = atl_rows[atl];
	cw = atl_cw[atl] * sc;
	ch = atl_ch[atl] * sc;
	pen = (x + ofs_x) * du;
	base = rint ((y + ofs_y) * du);
	tr = track * sp;
	p = -1;
	for (i = 0; i < n; i++)
	{
		c = Text_Code (s, i);
		if ((caps || fam == FAM_H || fam == FAM_G) && c >= 'a' && c <= 'z')
			c = c - 32;
		if (p >= 0)
			pen = pen + Text_AdvPx (face, p, sp) + Text_Kern (face, p, c) * sp + tr;
		if (caps)
			slot = slot_caps[c];
		else
			slot = slot_full[c];
		if (slot >= 0 && c != ' ' && a > 0.002)
		{
			la = a;
			dy = 0;
			if (t_stag_t >= 0 && t_stag_dur > 0)
			{
				e = ease_out ((t_stag_t - i * t_stag_step) / t_stag_dur);
				la = a * e;
				dy = t_stag_rise * (1 - e) * du;
			}
			if (la > 0.002 && c == '|')
			{
				// the face's bar is an I at cap height: a light hairline from
				// descender to ascender instead, so it reads as a separator
				gx = max (1, rint (sp * 0.06));
				Sub_V ([(rint (pen + Text_AdvPx (face, c, sp) / 2) - floor (gx / 2)) * pv, (base - rint (0.86 * sp) + rint (dy)) * pv, 0], [gx * pv, rint (1.1 * sp) * pv, 0], "gfx/neo/fx/white.png", '0 0 0', '1 1 0', rgb, la * 0.5, 0);
			}
			else if (la > 0.002)
			{
				row = floor (slot / cols);
				col = slot - row * cols;
				gx = rint (pen) - atl_ox[atl] * sc;
				gy = base - atl_oy[atl] * sc + rint (dy);
				Sub_V ([gx * pv, gy * pv, 0], [cw * pv, ch * pv, 0], pic, [col / cols, row / rows, 0], [1 / cols, 1 / rows, 0], t_high ? (C_AMBER * (0.6 + 0.4 * rgb_x)) : rgb, la, 0);
			}
		}
		p = c;
	}
	// the advance of the last glyph
	pen = pen + Text_AdvPx (face, p, sp);
	return pen / du - x;
};

// align: 0 left, 1 centre, 2 right
float(float x, float y, string s, float fam, float size, vector rgb, float a, float track, float align) T_DrawA =
{
	local float w;
	w = T_Width (s, fam, size, track);
	if (align == 1)
	{
		x = x - w / 2;
		// the display face leans right: centre its ink, not its advance
		if (fam == FAM_D)
			x = x - 0.08 * size;
	}
	else if (align == 2)
		x = x - w;
	T_Draw (x, y, s, fam, size, rgb, a, track);
	return w;
};

// s cut to fit maxw, with an ellipsis
string(string s, float fam, float size, float track, float maxw) T_Fit =
{
	local float n, lo, hi, mid;
	if (T_Width (s, fam, size, track) <= maxw)
		return s;
	n = strlen (s);
	lo = 0;
	hi = n;
	while (lo < hi)
	{
		mid = ceil ((lo + hi) / 2);
		if (T_Width (strcat (substring (s, 0, mid), S_ELLIPS), fam, size, track) <= maxw)
			lo = mid;
		else
			hi = mid - 1;
	}
	return strcat (substring (s, 0, lo), S_ELLIPS);
};

// the cap height of a family at a size, design units
float(float fam, float size) T_Cap = { return face_cap[fam_face[fam]] * size; };

// draws s word-wrapped into maxw; returns the number of lines
float(float x, float y, string s, float fam, float size, vector rgb, float a, float maxw, float lh, float maxlines) T_Wrap =
{
	local float n, i, start, lastsp, lines, j;
	local string line, rest;
	n = strlen (s);
	start = 0;
	lines = 0;
	while (start < n && lines < maxlines)
	{
		lastsp = -1;
		for (i = start; i < n; i++)
		{
			if (str2chr (s, i) == ' ')
			{
				if (T_Width (substring (s, start, i - start), fam, size, 0) > maxw)
					break;
				lastsp = i;
			}
		}
		if (i >= n && T_Width (substring (s, start, n - start), fam, size, 0) <= maxw)
			lastsp = n;
		if (lastsp <= start)
			lastsp = (i >= n) ? n : i;
		// on the last break, after a sentence's end when the rest still fits a line
		if (lastsp < n && lines < maxlines - 1)
		{
			j = lastsp - 1;
			while (j > start + 1 && !(str2chr (s, j) == ' ' && str2chr (s, j - 1) == '.'))
				j = j - 1;
			if (j > start + 1)
				if (T_Width (substring (s, j + 1, n - j - 1), fam, size, 0) <= maxw)
					lastsp = j;
		}
		// never leave one word alone on the last line: break a word earlier
		if (lastsp < n && lines < maxlines - 1)
		{
			rest = substring (s, lastsp + 1, n - lastsp - 1);
			if (strstrofs (rest, " ") < 0)
			{
				j = lastsp - 1;
				while (j > start && str2chr (s, j) != ' ')
					j = j - 1;
				if (j > start)
					if (T_Width (substring (s, j + 1, n - j - 1), fam, size, 0) <= maxw)
						lastsp = j;
			}
		}
		line = substring (s, start, lastsp - start);
		if (lines == maxlines - 1 && lastsp < n)
			line = T_Fit (substring (s, start, n - start), fam, size, 0, maxw);
		T_Draw (x, y + lines * lh, line, fam, size, rgb, a, 0);
		lines = lines + 1;
		start = lastsp + 1;
	}
	return lines;
};
