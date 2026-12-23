// v_demos.qc -- the demos in the game's search path: a list with search,
// newest first, and a detail slab with PLAY

#define	DM_MAX		400
#define	ID_DM_ROW	100
#define	ID_DM_SEARCH	50
#define	ID_DM_PLAY	53
#define	ID_DM_SORT	55

float	dm_n;
string	dm_name[DM_MAX];
float	dm_size[DM_MAX];
float	dm_t[DM_MAX];		// seconds since 2000, local time
float	dm_order[DM_MAX];
float	dm_vis;				// entries passing the search
float	dm_pos, dm_first;
string	dm_search;
float	dm_search_on;
float	dm_sortname;
float	dm_lastclick, dm_lastid;

// days since 2000-03-01 of a civil date (proleptic Gregorian)
float(float y, float m, float d) Days =
{
	local float era, yoe, doy, doe;
	if (m <= 2)
		y = y - 1;
	era = floor (y / 400);
	yoe = y - era * 400;
	doy = floor ((153 * (m + ((m > 2) ? -3 : 9)) + 2) / 5) + d - 1;
	doe = yoe * 365 + floor (yoe / 4) - floor (yoe / 100) + doy;
	return era * 146097 + doe;
};

float	cal_year, cal_month, cal_day;
void(float z) Civil_FromDays =
{
	local float era, doe, yoe, doy, mp;
	era = floor (z / 146097);
	doe = z - era * 146097;
	yoe = floor ((doe - floor (doe / 1460) + floor (doe / 36524) - floor (doe / 146096)) / 365);
	doy = doe - (365 * yoe + floor (yoe / 4) - floor (yoe / 100));
	mp = floor ((5 * doy + 2) / 153);
	cal_day = doy - floor ((153 * mp + 2) / 5) + 1;
	cal_month = (mp < 10) ? mp + 3 : mp - 9;
	cal_year = yoe + era * 400 + ((cal_month <= 2) ? 1 : 0);
};

// "YYYY-MM-DD HH:MM:SS" as seconds
float(string s) Stamp =
{
	if (strlen (s) < 19)
		return 0;
	return Days (stof (substring (s, 0, 4)), stof (substring (s, 5, 2)), stof (substring (s, 8, 2))) * 86400
		+ stof (substring (s, 11, 2)) * 3600 + stof (substring (s, 14, 2)) * 60 + stof (substring (s, 17, 2));
};

string(float secs) Age =
{
	if (secs < 0)
		return "";
	if (secs < 3600)
		return strcat (ftos (max (1, floor (secs / 60))), " min ago");
	if (secs < 86400)
		return strcat (ftos (floor (secs / 3600)), " h ago");
	if (secs < 86400 * 60)
		return strcat (ftos (floor (secs / 86400)), " days ago");
	return strcat (ftos (floor (secs / (86400 * 30))), " months ago");
};

string(float bytes) Size =
{
	if (bytes >= 1048576)
		return sprintf ("%.1f MB", bytes / 1048576);
	return sprintf ("%d KB", max (1, floor (bytes / 1024)));
};

void(string pattern) Demos_Scan1 =
{
	local float h, n, i;
	h = search_begin (pattern, TRUE, TRUE);
	if (h < 0)
		return;
	n = search_getsize (h);
	for (i = 0; i < n && dm_n < DM_MAX; i++)
	{
		dm_name[dm_n] = Keep (dm_name[dm_n], search_getfilename (h, i));
		dm_size[dm_n] = search_getfilesize (h, i);
		dm_t[dm_n] = Stamp (search_getfilemtime (h, i));
		dm_n = dm_n + 1;
	}
	search_end (h);
};

void() Demos_Sort =
{
	local float i, k, a, b, before;
	for (i = 0; i < dm_n; i++)
		dm_order[i] = i;
	for (i = 1; i < dm_n; i++)
	{
		k = i;
		while (k > 0)
		{
			a = dm_order[k - 1];
			b = dm_order[k];
			if (dm_sortname)
				before = strcasecmp (dm_name[a], dm_name[b]) <= 0;
			else
				before = dm_t[a] >= dm_t[b];
			if (before)
				break;
			dm_order[k - 1] = b;
			dm_order[k] = a;
			k = k - 1;
		}
	}
};

void() Demos_Scan =
{
	dm_n = 0;
	Demos_Scan1 ("*.mvd");
	Demos_Scan1 ("*.qwd");
	Demos_Scan1 ("*.mvd.gz");
	Demos_Scan1 ("*.qwd.gz");
	Demos_Scan1 ("demos/*.mvd");
	Demos_Scan1 ("demos/*.qwd");
	Demos_Scan1 ("demos/*.mvd.gz");
	Demos_Scan1 ("demos/*.qwd.gz");
	Demos_Sort ();
};

void() Demos_Newest =
{
	local float i, best, bt;
	Demos_Scan ();
	best = -1;
	bt = -1;
	for (i = 0; i < dm_n; i++)
		if (dm_t[i] > bt)
		{
			bt = dm_t[i];
			best = i;
		}
	newest_demo = Keep (newest_demo, (best >= 0) ? dm_name[best] : "");
};

void(string name) Demo_Play =
{
	if (name == "" || strstrofs (name, "\"") >= 0 || strstrofs (name, ";") >= 0)
		return;
	localcmd (sprintf ("playdemo \"%s\"\n", name));
	Menu_Close ();
};

// the entry shown at row r of the filtered list, -1 none
float	dm_vis_idx[DM_MAX];
void() Demos_Filter =
{
	local float i, k;
	dm_vis = 0;
	for (i = 0; i < dm_n; i++)
	{
		k = dm_order[i];
		if (dm_search != "" && strstrofs (strtolower (dm_name[k]), strtolower (dm_search)) < 0)
			continue;
		dm_vis_idx[dm_vis] = k;
		dm_vis = dm_vis + 1;
	}
	dm_pos = bound (0, dm_pos, max (0, dm_vis - 1));
};

void() Demos_Enter =
{
	Demos_Scan ();
	Demos_Filter ();
	dm_search_on = FALSE;
};

string	month_name[12] = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"};

string	day_name[7] = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};

// the one way a moment is written: "Today 19:32", "Yesterday 18:41", "Fri 19:21"
// within a week, "19 Dec 19:21" within the year, "19 Dec 2025" before that
string(float day, float mins, float today) When_Text =
{
	local string hm;
	local float y;
	hm = sprintf ("%02d:%02d", floor (mins / 60), mins - floor (mins / 60) * 60);
	if (day == today)
		return strcat ("Today ", hm);
	if (day == today - 1)
		return strcat ("Yesterday ", hm);
	if (day < today && day > today - 7)
		return strcat (day_name[fmodp (day - Days (2026, 12, 21), 7)], " ", hm);
	Civil_FromDays (today);
	y = cal_year;
	Civil_FromDays (day);
	if (cal_year == y)
		return sprintf ("%d %s %s", cal_day, month_name[bound (1, cal_month, 12) - 1], hm);
	return sprintf ("%d %s %d", cal_day, month_name[bound (1, cal_month, 12) - 1], cal_year);
};

// seconds from Stamp, local time
string(float st) Date_Text =
{
	local float d;
	d = floor (st / 86400);
	return When_Text (d, floor ((st - d * 86400) / 60), floor (Stamp (strftime (TRUE, "%Y-%m-%d %H:%M:%S")) / 86400));
};

string(string n) Demo_Short =
{
	if (strstrofs (n, "demos/") == 0)
		n = substring (n, 6, -1);
	return n;
};

#define	DM_BINS	24
float	dm_bin[DM_BINS];

// a library older than two years: the last year spread over the bins after
// the first, everything before it in the first
float	dm_tc;
float(float t, float t0, float t1) DM_Bin =
{
	if (dm_tc > t0)
	{
		if (t < dm_tc)
			return 0;
		return bound (1, 1 + floor ((DM_BINS - 1) * (t - dm_tc) / (t1 - dm_tc)), DM_BINS - 1);
	}
	return bound (0, floor (DM_BINS * (t - t0) / (t1 - t0)), DM_BINS - 1);
};
float(float t, float t0, float t1) DM_X01 =
{
	if (dm_tc > t0)
	{
		if (t < dm_tc)
			return 0.5 / DM_BINS;
		return (1 + (DM_BINS - 1) * (t - dm_tc) / (t1 - dm_tc)) / DM_BINS;
	}
	return (t - t0) / (t1 - t0);
};

// a 1 du cut leaning 12 degrees across a bar, in the inset's fill, its edges
// shaded by coverage; (x, y) its left end, w its run, design units
void(float x, float y, float w) DM_Cut =
{
	local float q, n, t, yp, r0, f, xp;
	n = rint (w * du);
	t = max (1, rint (du));
	xp = rint ((x + ofs_x) * du);
	for (q = 0; q < n; q++)
	{
		yp = (y + ofs_y) * du - (q + 0.5) * 0.2126;
		r0 = floor (yp);
		f = yp - r0;
		D_FillP (xp + q, r0, 1, 1, C_SLAB, 1 - f);
		D_FillP (xp + q, r0, 1, 1, C_WHITE, 0.035 * (1 - f));
		if (t > 1)
		{
			D_FillP (xp + q, r0 + 1, 1, t - 1, C_SLAB, 1);
			D_FillP (xp + q, r0 + 1, 1, t - 1, C_WHITE, 0.035);
		}
		D_FillP (xp + q, r0 + t, 1, 1, C_SLAB, f);
		D_FillP (xp + q, r0 + t, 1, 1, C_WHITE, 0.035 * f);
	}
};
void() Demos_Draw =
{
	local float lx, lw, dx, dw, y, h, rows, r, ry, k, id, nowt, by, u, t0, t1, kv, bh, base, hmax, j, tlw, fd, bv, bx;
	local string s, nm;
	nowt = Stamp (strftime (TRUE, "%Y-%m-%d %H:%M:%S"));
	Header ("LIBRARY", "DEMOS", strcat (ftos (dm_n), " RECORDINGS"));
	BackLink ();
	In (1);
	Search (ID_DM_SEARCH, W - MARGIN - 360, 210, 360, dm_search, "Search demos", dm_search_on);
	In_Done ();
	y = 281;
	h = H - y - 112;
	lx = ColX (0);
	lw = ColW (8);
	dx = ColX (8);
	dw = ColW (4);
	In (2);
	Panel (lx, y, lw, h);
	rows = floor ((h - 72) / 46);
	// a list that scrolls shows its next row faded under the padding
	if (dm_vis > rows && h - 16 - (64 + rows * 46) < 24)
		rows = rows - 1;
	if (dm_pos < dm_first)
		dm_first = dm_pos;
	if (dm_pos >= dm_first + rows)
		dm_first = dm_pos - rows + 1;
	dm_first = bound (0, dm_first, max (0, dm_vis - rows));
	Hit (ID_DM_SORT, lx + 24, y + 16, 200, 36);
	Hit (ID_DM_SORT + 1, lx + lw - 300, y + 16, 200, 36);
	Kicker (lx + 32, y + 40, dm_sortname ? strcat ("NAME ", S_TRIUP) : "NAME");
	T_DrawA (lx + lw - 200, y + 40, "SIZE", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	T_DrawA (lx + lw - 32, y + 40, dm_sortname ? "RECORDED" : strcat ("RECORDED ", S_TRIDN), FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	D_HLine (lx + 32, y + 56, lw - 64, C_WHITE, 0.07);
	if (!dm_vis)
		T_DrawA (lx + lw / 2, y + h / 2, (dm_n ? "No demo matches the search." : "No demos yet. Record one with the record command."), FAM_U, 18, C_ASH, 1, 0, 1);
	ry = y + 64;
	for (r = 0; r < rows && dm_first + r < dm_vis; r++)
	{
		k = dm_vis_idx[dm_first + r];
		id = ID_DM_ROW + r;
		RowBack (id, lx + 16, ry, lw - 32, 44, (dm_first + r == dm_pos) ? (dm_search_on ? 1 : 2) : 0);
		D_Icon (IC_FILM, lx + 32, ry + 12, 20, C_SMOKE, 1);
		T_Draw (lx + 64, ry + 28, T_Fit (Demo_Short (dm_name[k]), FAM_U, 17, 0, lw - 400), FAM_U, 17, C_BONE, 1, 0);
		T_DrawA (lx + lw - 200, ry + 28, Size (dm_size[k]), FAM_M, 15, C_ASH, 1, 0, 2);
		T_DrawA (lx + lw - 32, ry + 28, Age (nowt - dm_t[k]), FAM_M, 15, C_ASH, 1, 0, 2);
		ry = ry + 46;
	}
	if (dm_first + rows < dm_vis)
	{
		k = dm_vis_idx[dm_first + rows];
		fd = fade;
		fade = fd * 0.35;
		Clip_Push (lx, y, lw, h - 16);
		D_Icon (IC_FILM, lx + 32, ry + 12, 20, C_SMOKE, 1);
		T_Draw (lx + 64, ry + 28, T_Fit (Demo_Short (dm_name[k]), FAM_U, 17, 0, lw - 400), FAM_U, 17, C_BONE, 1, 0);
		T_DrawA (lx + lw - 200, ry + 28, Size (dm_size[k]), FAM_M, 15, C_ASH, 1, 0, 2);
		T_DrawA (lx + lw - 32, ry + 28, Age (nowt - dm_t[k]), FAM_M, 15, C_ASH, 1, 0, 2);
		Clip_Pop ();
		fade = fd;
	}
	if (dm_vis > 0 && dm_vis <= rows)
		List_End (lx + 32, ry + 12, lx + lw - 32, y + h - 40);
	Scrollbar (lx + lw - 12, y + 72, h - 88, dm_first, rows, dm_vis);
	In (3);
	Panel (dx, y, dw, h);
	Kicker (dx + 32, y + 40, "SELECTED DEMO");
	if (dm_vis)
	{
		k = dm_vis_idx[dm_pos];
		nm = Demo_Short (dm_name[k]);
		r = T_Wrap (dx + 32, y + 80, nm, FAM_B, 26, C_BONE, 1, dw - 64, 30, 2);
		ry = y + 80 + r * 30 - 4;
		s = "MVD";
		if (strstrofs (strtolower (nm), ".qwd") >= 0)
			s = "QWD";
		T_Draw (dx + 32, ry, (s == "MVD") ? "Multi-view recording" : "Player recording", FAM_U, 15, C_ASH, 1, 0);
		// the library on a line of time: how many demos each stretch holds, a
		// tick per demo, this one lit; it takes the room the facts leave
		by = ry + 24;
		kv = y + h - 84 - 40 - 74 - 36;
		bh = max (150, kv - 48 - by);
		D_RRect (dx + 32, by, dw - 64, bh, 10, C_WHITE, 0.035);
		Kicker (dx + 52, by + 32, "IN YOUR LIBRARY");
		T_DrawA (dx + dw - 52, by + 32, strcat (ftos (dm_n), (dm_n == 1) ? " RECORDING" : " RECORDINGS"), FAM_M, 13, C_ASH, 0.8, 0.1, 2);
		t0 = dm_t[k];
		t1 = t0;
		for (r = 0; r < dm_n; r++)
		{
			t0 = min (t0, dm_t[r]);
			t1 = max (t1, dm_t[r]);
		}
		t1 = max (t1, t0 + 1);
		dm_tc = (t1 - t0 > 730 * 86400) ? t1 - 365 * 86400 : t0 - 1;
		tlw = dw - 104;
		base = by + bh - 44;
		u = dx + 52 + tlw * DM_X01 (dm_t[k], t0, t1);
		if (bh >= 200)
		{
			for (r = 0; r < DM_BINS; r++)
				dm_bin[r] = 0;
			hmax = 1;
			for (r = 0; r < dm_n; r++)
			{
				j = DM_Bin (dm_t[r], t0, t1);
				dm_bin[j] = dm_bin[j] + 1;
				hmax = max (hmax, dm_bin[j]);
			}
			j = DM_Bin (dm_t[k], t0, t1);
			// the scale comes from the last stretch's bins; a gathered first bin
			// taller than them is cut at full height, the cut marked
			hmax = 1;
			for (r = (dm_tc > t0) ? 1 : 0; r < DM_BINS; r++)
				hmax = max (hmax, dm_bin[r]);
			for (r = 0; r < DM_BINS; r++)
				if (dm_bin[r] > 0)
				{
					// standing on the axis, square-root heights, 4 du at least
					bv = max (4, (bh - 120) * sqrt (min (dm_bin[r], hmax) / hmax));
					bx = dx + 52 + tlw * r / DM_BINS + 2;
					D_RRect (bx, base - bv, tlw / DM_BINS - 4, bv, 2, (r == j) ? C_BONE : C_ASH, (r == j) ? 1 : 0.45);
					if (dm_bin[r] > hmax)
					{
						// two cuts leaning 12 degrees, 1 du thick and 4 du apart, 24 du
						// under the top, in the inset's fill: taller than shown
						DM_Cut (bx - 1, base - bv + 24, tlw / DM_BINS - 2);
						DM_Cut (bx - 1, base - bv + 29, tlw / DM_BINS - 2);
					}
				}
			D_HLine (dx + 52, base, tlw, C_WHITE, 0.1);
			// this demo's bin, named
			bv = max (4, (bh - 120) * sqrt (min (dm_bin[j], hmax) / hmax));
			// over its bar, kept inside the inset's content edges at every size
			u = T_Width ("THIS DEMO", FAM_M, 11, 0.1) / 2;
			T_DrawA (bound (dx + 52 + u, dx + 52 + tlw * (j + 0.5) / DM_BINS, dx + 52 + tlw - u), base - bv - 10, "THIS DEMO", FAM_M, 11, C_BONE, 1, 0.1, 1);
		}
		else
		{
			D_HLine (dx + 52, base - 20, tlw, C_WHITE, 0.1);
			for (r = 0; r < dm_n; r++)
				D_VLine (dx + 52 + tlw * DM_X01 (dm_t[r], t0, t1), base - 60, 40, C_BONE, 0.25);
			D_VLine (u, base - 72, 52, C_BONE, 1);
			D_RRect (u - 5, base - 76, 10, 10, 5, C_BONE, 1);
		}
		Civil_FromDays (floor (max (t0, dm_tc) / 86400));
		T_Draw (dx + 52, by + bh - 12, sprintf ((dm_tc > t0) ? "Before %s %d" : "%s %d", month_name[bound (1, cal_month, 12) - 1], cal_year), FAM_M, 13, C_ASH, 0.8, 0.06);
		Civil_FromDays (floor (t1 / 86400));
		T_DrawA (dx + dw - 52, by + bh - 12, sprintf ("%s %d", month_name[bound (1, cal_month, 12) - 1], cal_year), FAM_M, 13, C_ASH, 0.8, 0.06, 2);
		ry = max (kv, by + bh + 48);
		KV (dx + 32, ry, "SIZE", Size (dm_size[k]), dw / 2 - 48);
		KV (dx + dw / 2, ry, "FORMAT", strcat (s, (strstrofs (strtolower (nm), ".gz") >= 0) ? ", gzip" : ""), dw / 2 - 32);
		ry = ry + 74;
		KV (dx + 32, ry, "RECORDED", Date_Text (dm_t[k]), dw - 64);
		Button (ID_DM_PLAY, dx + 32, y + h - 84, dw - 64, 52, "PLAY DEMO", IC_PLAY, TRUE, FALSE);
	}
	In_Done ();
	if (dm_search_on)
		HintBar ("TYPE|Search|ENTER|Done|ESC|Clear");
	else
		HintBar (strcat (S_UPDN, "|Select|ENTER|Play|/|Search|N|Sort|ESC|Back"));
};

float(float k, float c) Demos_Key =
{
	if (dm_search_on)
	{
		if (k == K_ESCAPE)
		{
			dm_search = Keep (dm_search, "");
			dm_search_on = FALSE;
		}
		else if (k == K_ENTER || k == K_KP_ENTER || k == K_DOWNARROW)
			dm_search_on = FALSE;
		else if (k == K_BACKSPACE)
			dm_search = Keep (dm_search, Edit_Back (dm_search));
		else if (c >= 32 && c < 127)
			dm_search = Keep (dm_search, Edit_Char (dm_search, c, 31));
		Demos_Filter ();
		return TRUE;
	}
	if (c == '/')
	{
		dm_search_on = TRUE;
		caret_t = now;
	}
	else if (c == 'n' || c == 'N')
	{
		dm_sortname = !dm_sortname;
		Demos_Sort ();
		Demos_Filter ();
	}
	else if (k == K_UPARROW || k == K_MWHEELUP)
		dm_pos = max (0, dm_pos - ((k == K_MWHEELUP) ? 3 : 1));
	else if (k == K_DOWNARROW || k == K_MWHEELDOWN)
		dm_pos = min (max (0, dm_vis - 1), dm_pos + ((k == K_MWHEELDOWN) ? 3 : 1));
	else if (k == K_PGUP)
		dm_pos = max (0, dm_pos - 10);
	else if (k == K_PGDN)
		dm_pos = min (max (0, dm_vis - 1), dm_pos + 10);
	else if (k == K_HOME)
		dm_pos = 0;
	else if (k == K_END)
		dm_pos = max (0, dm_vis - 1);
	else if (k == K_ENTER || k == K_KP_ENTER)
	{
		if (dm_vis)
			Demo_Play (dm_name[dm_vis_idx[dm_pos]]);
	}
	else
		return FALSE;
	return TRUE;
};

void(float id) Demos_Click =
{
	local float r;
	if (id == ID_DM_SEARCH)
	{
		dm_search_on = TRUE;
		caret_t = now;
	}
	else if (id == ID_DM_PLAY)
	{
		if (dm_vis)
			Demo_Play (dm_name[dm_vis_idx[dm_pos]]);
	}
	else if (id == ID_DM_SORT || id == ID_DM_SORT + 1)
	{
		dm_sortname = (id == ID_DM_SORT);
		Demos_Sort ();
		Demos_Filter ();
	}
	else if (id >= ID_DM_ROW && id < ID_DM_ROW + 50)
	{
		r = dm_first + id - ID_DM_ROW;
		dm_search_on = FALSE;
		if (dm_lastid == id && now - dm_lastclick < 0.4 && dm_pos == r)
			Demo_Play (dm_name[dm_vis_idx[r]]);
		dm_pos = r;
		dm_lastclick = now;
		dm_lastid = id;
	}
};

void() Demos_Hover = {};
