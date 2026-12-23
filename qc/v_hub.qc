// v_hub.qc -- recent matches from the Hub (a PostgREST service) through
// uri_get and the JSON builtins; WATCH downloads the demo, writes it under
// data/ and plays it

#define	HUB_MAX		40
#define	HUB_MODES	6
#define	HUB_SPANS	5
#define	HUB_TIMEOUT	30
#define	ID_HB_MODE	40		// 40..45
#define	ID_HB_SPAN	60		// 60..64
#define	ID_HB_SEARCH	50
#define	ID_HB_WATCH	53
#define	ID_HB_SCORES	54
#define	ID_HB_ROW	100

string	hub_modenames[HUB_MODES] = {"ALL", "1ON1", "2ON2", "4ON4", "WIPEOUT", "CTF"};
string	hub_modes[HUB_MODES] = {"", "1on1", "2on2", "4on4", "wipeout", "ctf"};
string	hub_spannames[HUB_SPANS] = {"24H", "7D", "30D", "1Y", "ANY TIME"};
float	hub_spans[HUB_SPANS] = {1, 7, 30, 365, 0};

string	hb_when[HUB_MAX], hb_mode[HUB_MAX], hb_map[HUB_MAX], hb_a[HUB_MAX], hb_b[HUB_MAX], hb_score[HUB_MAX];
string	hb_server[HUB_MAX], hb_tag[HUB_MAX], hb_sha[HUB_MAX];
float	hb_more_sides[HUB_MAX];
float	hb_fa[HUB_MAX], hb_fb[HUB_MAX], hb_teams[HUB_MAX];
float	hb_n, hb_pos, hb_first, hb_page, hb_more;
float	hb_lastid, hb_reqid, hb_reqtime, hb_dlid, hb_dlt0, hb_reqpage;
string	hb_applied, hb_error, hb_search;
float	hb_search_on;
float	hb_rowseen;
float	hb_tzofs, hb_today;

void() Hub_Init =
{
	registercvar ("hub_api_url", "https://ncsphkjfominimxztjip.supabase.co/rest/v1/v1_games", CVAR_ARCHIVED);
	registercvar ("hub_api_key", "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5jc3Boa2pmb21pbmlteHp0amlwIiwicm9sZSI6ImFub24iLCJpYXQiOjE2OTY5Mzg1NjMsImV4cCI6MjAxMjUxNDU2M30.NN6hjlEW-qB4Og9hWAVlgvUdwrbBO13s8OkAJuBGVbo", CVAR_ARCHIVED);
	registercvar ("hub_demo_url", "https://d.quake.world", CVAR_ARCHIVED);
	registercvar ("hub_showscores", "0", CVAR_ARCHIVED);
	registercvar ("hub_mode", "", CVAR_ARCHIVED);
	registercvar ("hub_timeframe", "30", CVAR_ARCHIVED);
};

void() Hub_Clock =
{
	local float today, minutes;
	tokenize (strftime (1, "%Y %m %d %H %M"));
	today = Days (stof (argv (0)), stof (argv (1)), stof (argv (2)));
	minutes = stof (argv (3)) * 60 + stof (argv (4));
	tokenize (strftime (0, "%Y %m %d %H %M"));
	hb_tzofs = (today - Days (stof (argv (0)), stof (argv (1)), stof (argv (2)))) * 1440 + minutes - stof (argv (3)) * 60 - stof (argv (4));
	hb_today = today;
};

string(float days) Hub_Since =
{
	tokenize (strftime (0, "%Y %m %d %H %M %S"));
	Civil_FromDays (Days (stof (argv (0)), stof (argv (1)), stof (argv (2))) - days);
	return strcat (sprintf ("%04d-%02d-%02dT", cal_year, cal_month, cal_day), sprintf ("%02d:%02d:%02dZ", stof (argv (3)), stof (argv (4)), stof (argv (5))));
};

// an ISO 8601 time as text for a row: today's time, else the day and time
string(string iso) Hub_When =
{
	local float days, minutes, zone, k, c, day, mins;
	if (strlen (iso) < 16)
		return "";
	k = 19;
	zone = 0;
	for (c = str2chr (iso, k); c == '.' || (c >= '0' && c <= '9'); c = str2chr (iso, k))
		k = k + 1;
	if (c == '+' || c == '-')
		zone = ((c == '-') ? -1 : 1) * (stof (substring (iso, k + 1, 2)) * 60 + stof (substring (iso, k + 4, 2)));
	days = Days (stof (substring (iso, 0, 4)), stof (substring (iso, 5, 2)), stof (substring (iso, 8, 2)));
	minutes = stof (substring (iso, 11, 2)) * 60 + stof (substring (iso, 14, 2)) - zone + hb_tzofs;
	day = days + floor (minutes / 1440);
	mins = minutes - floor (minutes / 1440) * 1440;
	return When_Text (day, mins, hb_today);

};

float() Hub_ModeIndex =
{
	local string m;
	local float i;
	m = strtolower (cvar_string ("hub_mode"));
	for (i = 0; i < HUB_MODES; i++)
		if (hub_modes[i] == m)
			return i;
	return 0;
};

float() Hub_SpanIndex =
{
	local float d, i;
	d = cvar ("hub_timeframe");
	if (d <= 0)
		return HUB_SPANS - 1;
	for (i = 0; i < HUB_SPANS - 1; i++)
		if (hub_spans[i] >= d)
			return i;
	return HUB_SPANS - 2;
};

string(string text) Hub_FTS =
{
	local float n, k;
	local string out, word;
	n = tokenizebyseparator (text, " ");
	out = "";
	for (k = 0; k < n; k++)
	{
		n = tokenizebyseparator (text, " ");
		word = strreplace ("'", "", argv (k));
		if (word == "")
			continue;
		out = strcat (out, (out == "") ? "" : " & ", "'", word, "'");
	}
	return out;
};

string() Hub_Settings =
{
	return strcat (strcat (cvar_string ("hub_api_url"), "\n", cvar_string ("hub_api_key")), "\n", cvar_string ("hub_mode"), "\n", strcat (cvar_string ("hub_timeframe"), "\n", hb_search));
};

string(float page) Hub_URL =
{
	local string url, f, mode;
	local float days;
	mode = strtolower (cvar_string ("hub_mode"));
	days = cvar ("hub_timeframe");
	url = strcat (cvar_string ("hub_api_url"), "?select=id,timestamp,mode,matchtag,map,teams,players,demo_sha256,",
		"server_hostname&order=timestamp.desc", sprintf ("&offset=%d&limit=%d", page * HUB_MAX, HUB_MAX + 1));
	if (mode != "")
		url = strcat (url, "&mode=eq.", uri_escape (mode));
	if (days > 0)
		url = strcat (url, "&timestamp=gte.", uri_escape (Hub_Since (days)));
	f = Hub_FTS (hb_search);
	if (f != "")
		url = strcat (url, "&players_fts=fts.", uri_escape (f));
	return strcat (url, "&apikey=", uri_escape (cvar_string ("hub_api_key")));
};

void(float page) Hub_Fetch =
{
	hb_applied = Keep (hb_applied, Hub_Settings ());
	hb_error = Keep (hb_error, "");
	if (cvar_string ("hub_api_url") == "")
	{
		hb_error = Keep (hb_error, "No Hub to ask: hub_api_url is empty.");
		return;
	}
	hb_lastid = hb_lastid + 1;
	hb_reqpage = page;
	if (!uri_get (Hub_URL (page), hb_lastid))
	{
		hb_error = Keep (hb_error, "The request could not be made.");
		hb_reqid = 0;
		return;
	}
	hb_reqid = hb_lastid;
	hb_reqtime = time;
};

string(jsonnode node, string key) Hub_Str =
{
	local jsonnode c;
	c = json_find_object_child (node, key);
	if not (c)
		return "";
	if (itof (json_get_value_type (c)) != JSON_TYPE_STRING)
		return "";
	return json_get_string (c);
};

string(float status) Hub_Failed =
{
	switch (status)
	{
	case 900: return "The Hub's address was not found.";
	case 901: return "The Hub could not be reached.";
	case 902: return "The Hub refused the connection.";
	case 903: return "The Hub's answer broke off.";
	case 904:
	case 905: return "The Hub's certificate was not trusted.";
	}
	return sprintf ("The request failed (%d).", status);
};

void(jsonnode row, float at) Hub_ReadRow =
{
	local jsonnode sides, side;
	local float ns, fa, fb;
	local string a, b;
	fa = fb = 0;
	a = b = "";
	hb_when[at] = Keep (hb_when[at], Hub_When (Hub_Str (row, "timestamp")));
	hb_mode[at] = Keep (hb_mode[at], strtoupper (Hub_Str (row, "mode")));
	hb_map[at] = Keep (hb_map[at], Hub_Str (row, "map"));
	hb_server[at] = Keep (hb_server[at], Hub_Str (row, "server_hostname"));
	hb_tag[at] = Keep (hb_tag[at], Hub_Str (row, "matchtag"));
	hb_sha[at] = Keep (hb_sha[at], Hub_Str (row, "demo_sha256"));
	sides = json_find_object_child (row, "teams");
	if (itof (json_get_length (sides)) < 2)
		sides = json_find_object_child (row, "players");
	ns = itof (json_get_length (sides));
	if (ns > 0)
	{
		side = json_get_child_at_index (sides, ftoi (0));
		a = Hub_Str (side, "name");
		fa = json_get_float (json_find_object_child (side, "frags"));
	}
	if (ns > 1)
	{
		side = json_get_child_at_index (sides, ftoi (1));
		b = Hub_Str (side, "name");
		fb = json_get_float (json_find_object_child (side, "frags"));
	}
	hb_a[at] = Keep (hb_a[at], a);
	hb_b[at] = Keep (hb_b[at], b);
	hb_more_sides[at] = max (0, ns - 2);
	hb_fa[at] = fa;
	hb_fb[at] = fb;
	hb_teams[at] = (itof (json_get_length (json_find_object_child (row, "teams"))) >= 2);
	hb_score[at] = Keep (hb_score[at], (ns == 2) ? sprintf ("%d : %d", fa, fb) : "");
};

void(string body) Hub_Parse =
{
	local jsonnode root;
	local float n, at;
	root = json_parse (body);
	if not (root)
	{
		hb_error = Keep (hb_error, "The Hub's answer is not JSON.");
		return;
	}
	if (itof (json_get_value_type (root)) != JSON_TYPE_ARRAY)
	{
		hb_error = Keep (hb_error, strcat ("The Hub answered: ", Hub_Str (root, "message")));
		json_free (root);
		return;
	}
	Hub_Clock ();
	n = itof (json_get_length (root));
	hb_more = (n > HUB_MAX);
	n = min (n, HUB_MAX);
	for (at = 0; at < n; at++)
		Hub_ReadRow (json_get_child_at_index (root, ftoi (at)), at);
	json_free (root);
	hb_n = n;
	hb_page = hb_reqpage;
	hb_pos = 0;
	hb_first = 0;
	hb_rowseen = now;
};

void(float status, string data, int bytes) Hub_Downloaded;

void(float id, float status, string data, int bytes) URI_Get_Callback =
{
	if (hb_dlid && id == hb_dlid)
	{
		Hub_Downloaded (status, data, bytes);
		return;
	}
	if (!hb_reqid || id != hb_reqid)
		return;
	hb_reqid = 0;
	if (status >= 900)
		hb_error = Keep (hb_error, Hub_Failed (status));
	else if (status && (status < 200 || status >= 300))
		hb_error = Keep (hb_error, sprintf ("The Hub answered %d.", status));
	else if (data == "")
		hb_error = Keep (hb_error, "No answer from the Hub.");
	else
		Hub_Parse (data);
};

string(float i) Hub_DemoURL =
{
	return sprintf ("%s/%s/%s.mvd.gz", cvar_string ("hub_demo_url"), substring (hb_sha[i], 0, 3), hb_sha[i]);
};

void(float i) Hub_Download =
{
	if (hb_dlid || i < 0 || i >= hb_n)
		return;
	if (hb_sha[i] == "")
	{
		Toast ("The Hub has no demo of this match", IC_INFO);
		return;
	}
	if (!checkbuiltin (fwrite))
	{
		Toast ("This client cannot save downloads", IC_WARN);
		return;
	}
	hb_lastid = hb_lastid + 1;
	if (!uri_get (Hub_DemoURL (i), hb_lastid))
	{
		Toast ("The download could not be started", IC_WARN);
		return;
	}
	hb_dlid = hb_lastid;
	hb_dlt0 = now;
	Snd ("neo/select.wav");
};

void(float status, string data, int bytes) Hub_Downloaded =
{
	local float n, f, written;
	local string name;
	n = itof (bytes);
	name = "hub_demo.mvd";
	hb_dlid = 0;
	if (view != V_HUB || !menu_open)
		return;
	if (status || n <= 0)
	{
		Toast (sprintf ("The demo could not be downloaded (%d)", status), IC_WARN);
		return;
	}
	if (str2chr (data, 0) == 0x1f && str2chr (data, 1) == 0x8b)
		name = "hub_demo.mvd.gz";
	f = fopen (name, FILE_WRITE);
	if (f < 0)
	{
		Toast (strcat ("data/", name, " could not be opened"), IC_WARN);
		return;
	}
	written = itof (fwrite (f, data, bytes));
	fclose (f);
	if (written != n)
	{
		Toast (strcat ("data/", name, " could not be written"), IC_WARN);
		return;
	}
	localcmd (sprintf ("playdemo data/%s\n", name));
	Menu_Close ();
};

void() Hub_Enter =
{
	hb_search_on = FALSE;
	if (Hub_Settings () != hb_applied && !hb_reqid)
		Hub_Fetch (0);
};

void() Hub_Update =
{
	if (!hb_search_on && Hub_Settings () != hb_applied && !hb_reqid)
		Hub_Fetch (0);
	if (hb_reqid && time - hb_reqtime > HUB_TIMEOUT)
	{
		hb_reqid = 0;
		hb_error = Keep (hb_error, "The Hub did not answer in time.");
	}
};

// a side's colour: named colours by name, others by a hash; all of one lightness
vector(string name) Hub_SideColour =
{
	local float i, n;
	local string lo;
	lo = strtolower (name);
	if (lo == "red" || lo == "crimson") return '0.88 0.37 0.33';
	if (lo == "blue" || lo == "cobalt") return '0.40 0.56 0.96';
	if (lo == "green" || lo == "moss") return '0.42 0.78 0.50';
	if (lo == "yellow" || lo == "gold" || lo == "lemon") return '0.92 0.77 0.32';
	if (lo == "purple" || lo == "plum") return '0.70 0.50 0.92';
	if (lo == "teal") return '0.32 0.78 0.78';
	if (lo == "orange" || lo == "rust") return '0.94 0.58 0.32';
	if (lo == "pink" || lo == "rose") return '0.92 0.50 0.70';
	n = 0;
	for (i = 0; i < strlen (lo); i++)
		n = n + str2chr (lo, i) * (i + 1);
	switch (fmodp (n, 8))
	{
	case 0: return '0.88 0.37 0.33';
	case 1: return '0.40 0.56 0.96';
	case 2: return '0.42 0.78 0.50';
	case 3: return '0.92 0.77 0.32';
	case 4: return '0.70 0.50 0.92';
	case 5: return '0.32 0.78 0.78';
	case 6: return '0.94 0.58 0.32';
	}
	return '0.92 0.50 0.70';
};

// one side of the lockup, centred on cx: a bar as wide as the name, the name
// in NeoArc caps stepped down to fit w, then the score's slot, kept when the
// score is hidden
// the largest name size at which a name fits w
float(string name, float w) Hub_NameSize =
{
	local float sz;
	name = strtoupper (name);
	sz = 40;
	while (sz > 24 && T_Width (name, FAM_D, sz, 0) > w)
		sz = sz - 4;
	return sz;
};

// both sides of a lockup at one size
float	hb_nsz;
void(float cx, float y, float w, string name, float frags, float show, float scored) Hub_Side =
{
	local float sz, nw, q, n;
	local vector col;
	col = Hub_SideColour (name);
	name = strtoupper (name);
	sz = hb_nsz;
	name = T_Fit (name, FAM_D, sz, 0, w);
	nw = T_Width (name, FAM_D, sz, 0);
	T_DrawA (cx, y + 52, name, FAM_D, sz, C_BONE, 1, 0, 1);
	D_RRect (cx - nw / 2, y, nw, 6, 3, col, 1);
	if (show && scored)
		T_DrawA (cx, y + 116, ftos (frags), FAM_D, 40, C_BONE, 1, 0, 1);
	else
	{
		// hidden: an eye struck through holds the slot, on the score's line
		D_Icon (IC_EYE, cx - 12, y + 90, 24, C_ASH, 0.45);
		n = max (8, rint (26 * du));
		for (q = 0; q <= n; q++)
			D_DotF (cx - 9 + 18 * q / n, y + 111 - 18 * q / n, 2, C_ASH, 0.3);
	}
};

// a side's card: its colour as light from the top, 14 % falling to 4 %, and a
// 1 du edge of it along the top
void(float x, float y, float w, float h, vector col) Hub_Card =
{
	D_RRect (x, y, w, h, 10, col, 0.04);
	// the rounded top, then the ramp from the next physical row
	D_RRectLit (x, y, w, h * 0.7, 10, "gfx/neo/fx/vrampt.png", col, 0.1);
	D_Fill (x + 10, y, w - 20, 1, col, 0.35);
};

// a chip of a choice; returns its width
float(float id, float x, float y, string label, float active) Hub_Chip =
{
	local float w, h1;
	w = T_Width (label, FAM_B, 15, 0.1) + 32;
	h1 = Hover (id, hot == id);
	Hit (id, x, y, w, 36);
	if (active)
	{
		// selected, not shouting: a Bone tint and edge, the label Bone
		D_RRect (x, y, w, 36, 18, C_BONE, 0.12);
		D_RStroke (x, y, w, 36, 18, 1, C_BONE, 0.4);
		T_DrawA (x + w / 2, y + 24, label, FAM_B, 15, C_BONE, 1, 0.1, 1);
	}
	else
	{
		D_RRect (x, y, w, 36, 18, C_WHITE, 0.04 + 0.05 * h1);
		D_RStroke (x, y, w, 36, 18, 1, C_WHITE, 0.12 + 0.1 * h1);
		T_DrawA (x + w / 2, y + 24, label, FAM_B, 15, vlerp (C_ASH, C_BONE, h1), 1, 0.1, 1);
	}
	return w;
};

void() Hub_Draw =
{
	local float x, y, h, lx, lw, dx, dw, r, rows, ry, k, id, show, mi, si, e, seen, f0, mapx, ch, cy, mtx;
	local string s;
	if (!exiting)
		Hub_Update ();
	show = cvar ("hub_showscores");
	Header ("COMMUNITY", "HUB", hb_reqid ? strcat ("ASKING THE HUB", S_ELLIPS) : strcat (ftos (hb_n), hb_more ? "+ MATCHES" : " MATCHES"));
	BackLink ();
	In (1);
	Search (ID_HB_SEARCH, W - MARGIN - 360, 210, 360, hb_search, "Players in the match", hb_search_on);
	In_Done ();
	y = 281;
	h = H - y - 112;
	lx = ColX (0);
	// rows short enough to follow on wide screens: the spare width goes to the
	// match's detail
	lw = min (ColW (8), 1240);
	dx = lx + lw + 24;
	dw = W - MARGIN - dx;
	In (2);
	Panel (lx, y, lw, h);
	// the filter chips, the panel's toolbar
	mi = Hub_ModeIndex ();
	si = Hub_SpanIndex ();
	// the chips 32 du under the slab's top, as every slab's padding
	y = y + 32;
	x = lx + 32;
	for (k = 0; k < HUB_MODES; k++)
		x = x + Hub_Chip (ID_HB_MODE + k, x, y, hub_modenames[k], k == mi) + 8;
	// the time group on the right, or on its own row when the two would touch
	e = 0;
	for (k = 0; k < HUB_SPANS; k++)
		e = e + T_Width (hub_spannames[k], FAM_B, 15, 0.1) + 40;
	if (x + 40 > lx + lw - 32 - e)
	{
		y = y + 44;
		h = h - 44;
	}
	x = lx + lw - 32;
	for (k = HUB_SPANS - 1; k >= 0; k--)
	{
		x = x - T_Width (hub_spannames[k], FAM_B, 15, 0.1) - 32;
		Hub_Chip (ID_HB_SPAN + k, x, y, hub_spannames[k], k == si);
		x = x - 8;
	}
	// the rule 16 du under the chips, the column heads 24 du under it
	y = y + 36 + 16;
	D_HLine (lx + 32, y, lw - 64, C_WHITE, 0.07);
	y = y - 7;
	h = h - 32 - 36 - 16 + 7;
	rows = floor ((h - 72) / 46);
	if (hb_pos < hb_first)
		hb_first = hb_pos;
	if (hb_pos >= hb_first + rows)
		hb_first = hb_pos - rows + 1;
	Kicker (lx + 32, y + 40, "WHEN");
	Kicker (lx + 230, y + 40, "MODE");
	// MATCH starts 24 du after the widest mode as drawn, at every size
	mtx = lx + 230 + T_Width ("WIPEOUT", FAM_B, 13, 0.1) + 24;
	Kicker (mtx, y + 40, "MATCH");
	// MAP ends 24 du before SCORE's 96 du column: map and score read together,
	// MATCH flexes
	mapx = lx + lw - 32 - 96 - 24;
	T_DrawA (mapx, y + 40, "MAP", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	T_DrawA (lx + lw - 32, y + 40, "SCORE", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	D_HLine (lx + 32, y + 56, lw - 64, C_WHITE, 0.07);
	if (hb_error != "")
	{
		D_Icon (IC_WARN, lx + lw / 2 - 12, y + h / 2 - 60, 24, C_EMBER, 1);
		T_DrawA (lx + lw / 2, y + h / 2, hb_error, FAM_U, 18, C_BONE, 1, 0, 1);
		T_DrawA (lx + lw / 2, y + h / 2 + 30, "Press R to try again.", FAM_U, 15, C_ASH, 1, 0, 1);
	}
	else if (hb_reqid && !hb_n)
	{
		for (k = 0; k < 6; k++)
		{
			e = 0.5 + 0.5 * sin (now * 4 - k * 0.6);
			D_RRect (lx + 32, y + 76 + k * 46, lw - 64, 28, 8, C_WHITE, 0.03 + 0.03 * e);
		}
	}
	else if (!hb_n)
		T_DrawA (lx + lw / 2, y + h / 2, "No matches for these filters.", FAM_U, 18, C_ASH, 1, 0, 1);
	ry = y + 64;
	f0 = fade;
	for (r = 0; r < rows && hb_first + r < hb_n; r++)
	{
		k = hb_first + r;
		id = ID_HB_ROW + r;
		seen = reduce_motion ? 1 : ease_out ((now - hb_rowseen - r * 0.02) / 0.25);
		fade = f0 * seen;
		RowBack (id, lx + 16, ry, lw - 32, 44, (k == hb_pos) ? (hb_search_on ? 1 : 2) : 0);
		T_Draw (lx + 32, ry + 28, hb_when[k], FAM_M, 15, C_ASH, 1, 0);
		// spelled as the mode chips spell it
		// where the 12 px floor enlarges it, Smoke keeps it under the match
		T_Draw (lx + 230, ry + 28, strtoupper (hb_mode[k]), FAM_B, 13, (13 * du < 12) ? C_SMOKE : C_ASH, 1, 0.1);
		t_quake = TRUE;
		s = hb_a[k];
		if (hb_b[k] != "")
			s = strcat (s, "  vs  ", hb_b[k]);
		if (hb_more_sides[k])
			s = strcat (s, " +", ftos (hb_more_sides[k]));
		T_Draw (mtx, ry + 28, T_Fit (s, FAM_U, 17, 0, mapx - 140 - mtx - 30), FAM_U, 17, C_BONE, 1, 0);
		t_quake = FALSE;
		T_DrawA (mapx, ry + 28, T_Fit (hb_map[k], FAM_M, 15, 0, 140), FAM_M, 15, C_ASH, 1, 0, 2);
		if (show)
			T_DrawA (lx + lw - 32, ry + 28, hb_score[k], FAM_M, 15, C_BONE, 1, 0, 2);
		else if (hb_score[k] != "")
			T_DrawA (lx + lw - 32, ry + 28, S_EMDASH, FAM_U, 15, C_ASH, 0.4, 0, 2);
		ry = ry + 46;
	}
	fade = f0;
	if (hb_n > 0 && hb_n <= rows)
		List_End (lx + 32, ry + 12, lx + lw - 32, y + h - 40);
	Scrollbar (lx + lw - 12, y + 72, h - 88, hb_first, rows, hb_n);
	// the detail
	In (3);
	y = 281;
	h = H - y - 112;
	Panel (dx, y, dw, h);
	Kicker (dx + 32, y + 40, "SELECTED MATCH");
	if (hb_n)
	{
		k = hb_pos;
		T_Draw (dx + 32, y + 76, strcat (hb_mode[k], "  ", S_MDOT, "  ", strtoupper (hb_map[k])), FAM_M, 13, C_ASH, 1, 0.1);
		// the lockup: each side on its own colour, scores in reserved slots
		e = (show && hb_score[k] != "");
		t_quake = TRUE;
		// the cards take the height the facts below leave, up to twice theirs
		ch = 168 + bound (0, h - 680, 32);
		cy = y + 100 + (ch - 116) / 2;
		if (hb_b[k] != "")
		{
			// two cards on the column with a 64 du gutter; VS in the gutter on the
			// names' line, the names at most 72 % of a card and at one size
			r = (dw - 64 - 64) / 2;
			hb_nsz = min (Hub_NameSize (hb_a[k], r * 0.72), Hub_NameSize (hb_b[k], r * 0.72));
			Hub_Card (dx + 32, y + 100, r, ch, Hub_SideColour (hb_a[k]));
			Hub_Card (dx + 96 + r, y + 100, r, ch, Hub_SideColour (hb_b[k]));
			Hub_Side (dx + 32 + r / 2, cy, r * 0.72, hb_a[k], hb_fa[k], e, hb_score[k] != "");
			Hub_Side (dx + 96 + r * 1.5, cy, r * 0.72, hb_b[k], hb_fb[k], e, hb_score[k] != "");
			// VS as a spaced mono label on the names' cap-height middle: beside the
			// names a display VS reads as lower case
			t_quake = FALSE;
			T_DrawA (dx + dw / 2, cy + 52 - 0.36 * hb_nsz + 5, "VS", FAM_M, 15, C_BONE, 0.6, 0.2, 1);
		}
		else
		{
			hb_nsz = Hub_NameSize (hb_a[k], (dw - 64) * 0.8);
			Hub_Card (dx + 32, y + 100, dw - 64, ch, Hub_SideColour (hb_a[k]));
			Hub_Side (dx + dw / 2, cy, (dw - 64) * 0.8, hb_a[k], hb_fa[k], e, hb_score[k] != "");
		}
		t_quake = FALSE;
		ry = y + 132 + ch;
		Hit (ID_HB_SCORES, dx + 24, y + 100, dw - 48, ch);
		if (!show && hb_score[k] != "")
			T_DrawA (dx + dw / 2, ry, "Scores hidden. Press S to show them.", FAM_U, 15, C_ASH, 0.8, 0, 1);
		else if (hb_more_sides[k])
			T_DrawA (dx + dw / 2, ry, strcat ("and ", ftos (hb_more_sides[k]), " more"), FAM_U, 15, C_ASH, 0.8, 0, 1);
		D_HLine (dx + 32, ry + 24, dw - 64, C_WHITE, 0.07);
		// two by two
		ry = ry + 68;
		KV (dx + 32, ry, "WHEN", hb_when[k], dw / 2 - 48);
		KV (dx + dw / 2, ry, "MAP", hb_map[k], dw / 2 - 32);
		ry = ry + 74;
		t_quake = TRUE;
		KV (dx + 32, ry, "SERVER", hb_server[k], dw / 2 - 48);
		t_quake = FALSE;
		if (hb_tag[k] != "")
			KV (dx + dw / 2, ry, "MATCH TAG", hb_tag[k], dw / 2 - 32);
		else
			KV_None (dx + dw / 2, ry, "MATCH TAG", "None");
		ry = ry + 74;
		if (hb_sha[k] != "")
		{
			KV (dx + 32, ry, "RECORDING", "Multi-view demo", dw / 2 - 48);
			KV (dx + dw / 2, ry, "DEMO ID", substring (hb_sha[k], 0, 12), dw / 2 - 32);
		}
		else
			KV_None (dx + 32, ry, "RECORDING", "None kept");
		if (hb_dlid)
		{
			// the download: an indeterminate Signal bar
			D_RRect (dx + 32, y + h - 112, dw - 64, 4, 2, C_WHITE, 0.1);
			e = fmodp ((now - hb_dlt0) * 0.8, 1.4) - 0.2;
			Clip_Set (dx + 32, y + h - 112, dw - 64, 4);
			D_RRect (dx + 32 + (dw - 64) * e, y + h - 112, (dw - 64) * 0.3, 4, 2, C_SIGNAL, 1);
			Clip_Reset ();
			Button (ID_HB_WATCH, dx + 32, y + h - 84, dw - 64, 52, strcat ("DOWNLOADING", S_ELLIPS), -1, FALSE, FALSE);
		}
		else
			Button (ID_HB_WATCH, dx + 32, y + h - 84, dw - 64, 52, "WATCH", IC_PLAY, hb_sha[k] != "", FALSE);
	}
	else
		T_Wrap (dx + 32, y + 90, "Matches recorded on QuakeWorld servers, with their demos.", FAM_U, 18, C_ASH, 1, dw - 64, 26, 3);
	In_Done ();
	if (hb_search_on)
		HintBar ("TYPE|Players|ENTER|Search|ESC|Clear");
	else
		HintBar (strcat (S_UPDN, "|Select|ENTER|Watch|", S_LR, "|Mode|S|Scores|/|Search|R|Reload|ESC|Back"));
};

float(float k, float c) Hub_Key =
{
	if (hb_search_on)
	{
		if (k == K_ESCAPE)
		{
			hb_search = Keep (hb_search, "");
			hb_search_on = FALSE;
		}
		else if (k == K_ENTER || k == K_KP_ENTER)
			hb_search_on = FALSE;
		else if (k == K_BACKSPACE)
			hb_search = Keep (hb_search, Edit_Back (hb_search));
		else if (c >= 32 && c < 127)
			hb_search = Keep (hb_search, Edit_Char (hb_search, c, 40));
		return TRUE;
	}
	if (c == '/')
	{
		hb_search_on = TRUE;
		caret_t = now;
	}
	else if (c == 's' || c == 'S')
		cvar_set ("hub_showscores", cvar ("hub_showscores") ? "0" : "1");
	else if (c == 'r' || c == 'R')
		Hub_Fetch (hb_page);
	else if (k == K_LEFTARROW)
		cvar_set ("hub_mode", hub_modes[fmodp (Hub_ModeIndex () - 1, HUB_MODES)]);
	else if (k == K_RIGHTARROW)
		cvar_set ("hub_mode", hub_modes[fmodp (Hub_ModeIndex () + 1, HUB_MODES)]);
	else if (k == K_TAB)
		cvar_set ("hub_timeframe", ftos (hub_spans[fmodp (Hub_SpanIndex () + (key_shift ? -1 : 1), HUB_SPANS)]));
	else if (k == K_UPARROW || k == K_MWHEELUP)
		hb_pos = max (0, hb_pos - 1);
	else if (k == K_DOWNARROW || k == K_MWHEELDOWN)
		hb_pos = min (max (0, hb_n - 1), hb_pos + 1);
	else if (k == K_PGDN && hb_more && !hb_reqid)
		Hub_Fetch (hb_page + 1);
	else if (k == K_PGUP && hb_page > 0 && !hb_reqid)
		Hub_Fetch (hb_page - 1);
	else if (k == K_ENTER || k == K_KP_ENTER)
		Hub_Download (hb_pos);
	else
		return FALSE;
	return TRUE;
};

void(float id) Hub_Click =
{
	if (id >= ID_HB_MODE && id < ID_HB_MODE + HUB_MODES)
		cvar_set ("hub_mode", hub_modes[id - ID_HB_MODE]);
	else if (id >= ID_HB_SPAN && id < ID_HB_SPAN + HUB_SPANS)
		cvar_set ("hub_timeframe", ftos (hub_spans[id - ID_HB_SPAN]));
	else if (id == ID_HB_SEARCH)
	{
		hb_search_on = TRUE;
		caret_t = now;
	}
	else if (id == ID_HB_SCORES)
		cvar_set ("hub_showscores", cvar ("hub_showscores") ? "0" : "1");
	else if (id == ID_HB_WATCH)
		Hub_Download (hb_pos);
	else if (id >= ID_HB_ROW && id < ID_HB_ROW + 50)
	{
		hb_search_on = FALSE;
		hb_pos = hb_first + id - ID_HB_ROW;
	}
};

void() Hub_Hover = {};
