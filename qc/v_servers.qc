// v_servers.qc -- the server browser over the engine's server list
// (hostcache): browse, players across servers, filters

#define	ID_SB_TAB		40
#define	ID_SB_SEARCH	50
#define	ID_SB_REFRESH	51
#define	ID_SB_ADD		52
#define	ID_SB_JOIN		53
#define	ID_SB_WATCH		54
#define	ID_SB_HEAD		55		// 55..58 column heads
#define	ID_SB_ROW		100		// 100..149
#define	ID_SB_OPT		400		// filters 400..419
#define	ID_SB_PL		150		// player rows 150..199

float	sb_tab;
float	sb_focus_tabs;		// the tab row has the keyboard
float	sb_search_on;		// typing goes to the search
string	sb_search;
float	sb_pos, sb_first;
string	sb_seladdr;
float	sb_count;			// servers in the view
float	sb_total;
float	sb_refreshtime, sb_resorttime, sb_scanned;
float	sb_changetime;	// when the known servers grew or the view gained rows
string	sb_seenaddrs;		// " addr  addr ": servers already shown once
string	sb_settings;
float	sb_serial;
float	sb_lastclick, sb_lastclick_id;
float	sb_rowseen[50];		// when a row index first showed its server (fade in)
string	sb_rowaddr[50];
float	sb_optpos;

float	key_ping, key_map, key_name, key_address, key_numplayers, key_maxplayers, key_numspectators, key_gamedir,
	key_freeplayers, key_isproxy, key_player0, key_version, key_status, key_timelimit, key_fraglimit, key_qtvstream,
	key_teamplay, key_progs, key_deathmatch;

void() Servers_Init =
{
	RegA ("sb_hideempty", "1");
	RegA ("sb_hidenotempty", "0");
	RegA ("sb_hidefull", "0");
	RegA ("sb_hidehighping", "0");
	RegA ("sb_pinglimit", "80");
	RegA ("sb_showproxies", "0");
	RegA ("sb_hideqtv", "0");
	RegA ("sb_sortservers", "3");
	RegA ("sb_autohide", "1");
	Reg ("neo_autorefresh", "1");
	key_ping = gethostcacheindexforkey ("ping");
	key_map = gethostcacheindexforkey ("map");
	key_name = gethostcacheindexforkey ("name");
	key_address = gethostcacheindexforkey ("cname");
	key_numplayers = gethostcacheindexforkey ("numplayers");
	key_maxplayers = gethostcacheindexforkey ("maxplayers");
	key_numspectators = gethostcacheindexforkey ("numspectators");
	key_gamedir = gethostcacheindexforkey ("gamedir");
	key_freeplayers = gethostcacheindexforkey ("freeplayers");
	key_isproxy = gethostcacheindexforkey ("isproxy");
	key_player0 = gethostcacheindexforkey ("player0");
	key_version = gethostcacheindexforkey ("*version");
	key_progs = gethostcacheindexforkey ("*progs");
	key_status = gethostcacheindexforkey ("status");
	key_teamplay = gethostcacheindexforkey ("teamplay");
	key_timelimit = gethostcacheindexforkey ("timelimit");
	key_fraglimit = gethostcacheindexforkey ("fraglimit");
	key_deathmatch = gethostcacheindexforkey ("deathmatch");
	key_qtvstream = gethostcacheindexforkey ("qtvstream");
};

string(float key, float i) SB_Get = { return gethostcachestring (key, i); };
float(float key, float i) SB_Num = { return gethostcachenumber (key, i); };
float(float i) SB_Players = { return max (0, SB_Num (key_numplayers, i) - SB_Num (key_numspectators, i)); };
float(float i) SB_Max = { local float m; m = SB_Num (key_maxplayers, i); return (m <= 0 || m > 99) ? 99 : m; };
string(float i) SB_Name =
{
	local string n;
	n = SB_Get (key_name, i);
	if (n == "")
		n = SB_Get (key_address, i);
	if (!strncasecmp (SB_Get (key_version, i), "qwfwd", 5))
		n = strcat ("Proxy ", n);
	return n;
};

// players read from server i's player r: userid frags time ping "name" "skin" top bottom
float	rp_frags, rp_ping, rp_spec, rp_top, rp_bottom;
string	rp_name;
float(vector c) SB_NearestColour =
{
	local float k, d, best, bd;
	if (c_x > 1 || c_y > 1 || c_z > 1)
		c = c * (1 / 255);
	bd = 99;
	for (k = 0; k < 14; k++)
	{
		d = vlen (c - PlayerColour (k, 1));
		d = min (d, vlen (c - PlayerColour (k, 0)));
		if (d < bd)
		{
			bd = d;
			best = k;
		}
	}
	return best;
};

float(float i, float r) SB_ReadPlayer =
{
	local string text;
	local float q;
	text = SB_Get (key_player0 + r, i);
	if (text == "")
		return FALSE;
	tokenize (text);
	rp_frags = stof (argv (1));
	rp_ping = stof (argv (3));
	rp_spec = (rp_frags == -9999);
	rp_name = argv (4);
	q = strstrofs (text, "'");
	if (q >= 0)
	{
		// the colours as 'r g b' 'r g b': the nearest of the fourteen
		rp_top = SB_NearestColour (stov (substring (text, q + 1, -1)));
		q = strstrofs (text, "'", strstrofs (text, "'", q + 1) + 1);
		rp_bottom = SB_NearestColour (stov (substring (text, q + 1, -1)));
		return TRUE;
	}
	rp_top = stof (argv (6));
	rp_bottom = stof (argv (7));
	if (rp_top > 13)
		rp_top = 13;
	if (rp_bottom > 13)
		rp_bottom = 13;
	return TRUE;
};

float(string address) SB_Find =
{
	local float i;
	if (address == "")
		return -1;
	for (i = 0; i < sb_count; i++)
		if (SB_Get (key_address, i) == address)
			return i;
	return -1;
};

void(float i) SB_Select =
{
	sb_pos = bound (0, i, max (0, sb_count - 1));
	sb_seladdr = Keep (sb_seladdr, sb_count ? SB_Get (key_address, sb_pos) : "");
};

// answers may still be on their way: a client can take half a minute to get
// every server's details, so 40 s after a refresh, and 10 s after any growth
float() SB_Waiting =
{
	if (!sb_scanned)
		return FALSE;
	return (time - sb_refreshtime < 40 || time - sb_changetime < 10);
};

// the waiting state: a spark flying a small arc, and what is being asked
void(float cx, float cy, string what) SB_Asking =
{
	local float t, k, u;
	Skill_Arc (cx - 70, cy, 140, 80, C_BONE, 0.35, 0);
	if (!reduce_motion)
	{
		t = fmodp (now, 1.8) / 1.4;
		for (k = 10; k >= 0; k--)
		{
			u = t - k * 0.012;
			if (u < 0 || u > 1)
				continue;
			if (k == 0)
			{
				D_Glow (cx - 70 + 140 * u, cy - 320 * u * (1 - u), 22, C_TIDE, 0.45);
				D_Spark (cx - 70 + 140 * u, cy - 320 * u * (1 - u), 7, C_BONE, 1);
			}
			else
				D_Spark (cx - 70 + 140 * u, cy - 320 * u * (1 - u), 6 - k * 0.4, C_TIDE, 0.6 * (1 - k / 11));
		}
	}
	T_DrawA (cx, cy + 48, what, FAM_B, 20, C_BONE, 1, 0, 1);
	T_DrawA (cx, cy + 78, "Rows appear as servers answer.", FAM_U, 16, C_ASH, 1, 0, 1);
};

void() SB_Resort =
{
	local float i, p;
	// the count reads the answers that arrived; the sort then includes them
	sb_total = gethostcachevalue (SLIST_HOSTCACHETOTALCOUNT);
	resorthostcache ();
	sb_serial = sb_serial + 1;
	// once a second; sooner only when new servers have answered
	sb_resorttime = time + 1;
	sb_count = gethostcachevalue (SLIST_HOSTCACHEVIEWCOUNT);
	// test hook: rows held back for this many seconds after a refresh
	if (time - sb_refreshtime < cvar ("neo_test_sbhold"))
		sb_count = 0;
	i = SB_Find (sb_seladdr);
	if (i >= 0)
		sb_pos = i;
	else
		SB_Select (sb_pos);
	p = 0;
	for (i = 0; i < sb_count; i++)
		p = p + SB_Players (i);
	players_seen = p;
	servers_seen = sb_count;
};

float(float digit) SB_SortKey =
{
	switch (digit)
	{
	case '1':	return key_name;
	case '3':	return key_ping;
	case '5':	return key_map;
	case '6':	return key_numplayers;
	}
	return -1;
};

void() SB_Arrange =
{
	local string sort;
	local float i, c, key, reverse, proxies, empty, notempty;
	sort = cvar_string ("sb_sortservers");
	key = -1;
	reverse = FALSE;
	proxies = cvar ("sb_showproxies");
	empty = cvar ("sb_hideempty");
	notempty = cvar ("sb_hidenotempty");
	resethostcachemasks ();
	if (empty && notempty)
		sethostcachemasknumber (SLIST_MASK_AND, key_isproxy, 0, SLIST_TEST_NOTEQUAL);
	else if (empty)
	{
		sethostcachemasknumber (SLIST_MASK_AND, key_numplayers, 0, SLIST_TEST_GREATER);
		sethostcachemasknumber (SLIST_MASK_OR, key_numspectators, 0, SLIST_TEST_GREATER);
		sethostcachemasknumber (SLIST_MASK_OR, key_isproxy, 0, SLIST_TEST_NOTEQUAL);
	}
	else if (notempty)
	{
		sethostcachemasknumber (SLIST_MASK_AND, key_numplayers, 0, SLIST_TEST_EQUAL);
		sethostcachemasknumber (SLIST_MASK_AND, key_numspectators, 0, SLIST_TEST_EQUAL);
		sethostcachemasknumber (SLIST_MASK_OR, key_isproxy, 0, SLIST_TEST_NOTEQUAL);
	}
	if (sb_search != "")
		sethostcachemaskstring (SLIST_MASK_AND, key_name, sb_search, SLIST_TEST_CONTAINS);
	if (!proxies)
		sethostcachemasknumber (SLIST_MASK_AND, key_isproxy, 0, SLIST_TEST_EQUAL);
	else if (proxies == 2)
		sethostcachemasknumber (SLIST_MASK_AND, key_isproxy, 0, SLIST_TEST_NOTEQUAL);
	if (cvar ("sb_hidehighping"))
		sethostcachemasknumber (SLIST_MASK_AND, key_ping, cvar ("sb_pinglimit"), SLIST_TEST_LESSEQUAL);
	if (cvar ("sb_hidefull"))
		sethostcachemasknumber (SLIST_MASK_AND, key_freeplayers, 0, SLIST_TEST_GREATER);
	for (i = 0; i < strlen (sort) && key < 0; i++)
	{
		c = str2chr (sort, i);
		if (c == '-')
			reverse = TRUE;
		else
			key = SB_SortKey (c);
	}
	if (key < 0)
		key = key_ping;
	sethostcachesort (key, reverse ? SLIST_SORT_DESCENDING : 0);
	SB_Resort ();
};

void() SB_CheckSettings =
{
	local string s;
	s = strcat (sb_search, " ", cvar_string ("sb_sortservers"), " ", cvar_string ("sb_hideempty"), cvar_string ("sb_hidenotempty"));
	s = strcat (s, cvar_string ("sb_hidefull"), cvar_string ("sb_hidehighping"), " ", cvar_string ("sb_pinglimit"), cvar_string ("sb_showproxies"));
	if (s == sb_settings)
		return;
	sb_settings = Keep (sb_settings, s);
	SB_Arrange ();
};

void() SB_Refresh =
{
	refreshhostcache (FALSE);
	sb_refreshtime = time;
	sb_resorttime = time + 1;
	sb_scanned = TRUE;
	Toast ("Asking the masters for servers", IC_REFRESH);
};

void(float spectate) SB_Connect =
{
	local string address;
	address = SB_Get (key_address, sb_pos);
	if (address == "" || !sb_count)
		return;
	localcmd (sprintf ("%s %s\n", spectate ? "observe" : "join", address));
	if (cvar ("sb_autohide"))
		Menu_Close ();
};

void() SB_Watch =
{
	local string stream;
	stream = SB_Get (key_qtvstream, sb_pos);
	if (stream == "")
	{
		SB_Connect (TRUE);
		return;
	}
	localcmd (sprintf ("qtvplay %s\n", stream));
	if (cvar ("sb_autohide"))
		Menu_Close ();
};

void() Servers_AddServer =
{
	if (modal_text == "" || strstrofs (modal_text, ";") >= 0 || strstrofs (modal_text, "\"") >= 0)
		return;
	if (checkcommand ("addserver"))
		localcmd (sprintf ("addserver %s\n", modal_text));
	else
		localcmd (sprintf ("connect %s\n", modal_text));
	Toast (strcat ("Added ", modal_text), IC_CHECK);
	sb_resorttime = time + 1;
};

void(float tab) Servers_SetTab = { sb_tab = bound (0, tab, 2); };

void() Servers_Enter =
{
	sb_focus_tabs = FALSE;
	sb_search_on = FALSE;
	if (!sb_scanned && cvar ("neo_autorefresh"))
		SB_Refresh ();
	SB_CheckSettings ();
};

void(float d) SB_Move =
{
	SB_Select (sb_pos + d);
	Snd ("neo/tick.wav");
};

// ---------------------------------------------------------------- drawing

vector(float ping) Ping_Colour =
{
	if (ping < 50)
		return C_TIDE;
	if (ping < 100)
		return C_AMBER;
	return C_EMBER;
};

void(float x, float y, float ping) Ping_Bars =
{
	local float i, n;
	local vector c;
	c = Ping_Colour (ping);
	n = (ping < 50) ? 3 : (ping < 100) ? 2 : 1;
	if (ping < 0 || ping >= 999)
		n = 0;
	for (i = 0; i < 3; i++)
		D_Fill (x + i * 6, y - 5 - i * 4, 4, 5 + i * 4, (i < n) ? c : C_WHITE, (i < n) ? 1 : 0.15);
};

// the list column positions
float	sbc_map, sbc_pl, sbc_bar, sbc_ping, sbc_end;

void(float x, float y, float w, float h) SB_DrawList =
{
	local float i, r, rows, ry, id, ping, pl, mx_, f0, sel, cnt, seen, sg;
	local string addr, s;
	rows = floor ((h - 72) / 46);
	if (sb_pos < sb_first)
		sb_first = sb_pos;
	if (sb_pos >= sb_first + rows)
		sb_first = sb_pos - rows + 1;
	sb_first = bound (0, sb_first, max (0, sb_count - rows));
	sbc_end = x + w - 32;
	sbc_ping = sbc_end - 92;
	sbc_bar = sbc_ping - 104;
	sbc_pl = sbc_bar - 20;
	sbc_map = sbc_pl - 230;
	// column heads
	Kicker (x + 32, y + 40, "NAME");
	Kicker (sbc_map, y + 40, "MAP");
	s = cvar_string ("sb_sortservers");
	cnt = str2chr (s, 0);
	if (cnt == '-')
		cnt = str2chr (s, 1);
	Hit (ID_SB_HEAD, x + 24, y + 16, 300, 36);
	Hit (ID_SB_HEAD + 1, sbc_map - 8, y + 16, 120, 36);
	Hit (ID_SB_HEAD + 2, sbc_pl - 100, y + 16, 110, 36);
	Hit (ID_SB_HEAD + 3, sbc_end - 60, y + 16, 66, 36);
	s = (str2chr (cvar_string ("sb_sortservers"), 0) == '-') ? S_TRIDN : S_TRIUP;
	// the arrow clearly apart from the label's own letter gaps, 6 px at least
	sg = max (8, 6 / du);
	if (cnt == '1')
		T_Draw (x + 32 + T_Width ("NAME", FAM_M, 13, 0.1) + sg, y + 39, s, FAM_M, 11, C_BONE, 1, 0);
	else if (cnt == '5')
		T_Draw (sbc_map + T_Width ("MAP", FAM_M, 13, 0.1) + sg, y + 39, s, FAM_M, 11, C_BONE, 1, 0);
	// a right-aligned head keeps its arrow inside the column: label, then arrow,
	// ending on the values' edge
	else if (cnt == '6')
	{
		T_DrawA (sbc_pl, y + 39, s, FAM_M, 11, C_BONE, 1, 0, 2);
		T_DrawA (sbc_pl - T_Width (s, FAM_M, 11, 0) - sg, y + 40, "PLAYERS", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	}
	else
	{
		T_DrawA (sbc_end, y + 39, s, FAM_M, 11, C_BONE, 1, 0, 2);
		T_DrawA (sbc_end - T_Width (s, FAM_M, 11, 0) - sg, y + 40, "PING", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	}
	if (cnt != '6')
		T_DrawA (sbc_pl, y + 40, "PLAYERS", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	if (cnt == '1' || cnt == '5' || cnt == '6')
		T_DrawA (sbc_end, y + 40, "PING", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	D_HLine (x + 32, y + 56, w - 64, C_WHITE, 0.07);
	if (!sb_count)
	{
		if (SB_Waiting ())
			SB_Asking (x + w / 2, y + h / 2, (sb_total > 0) ? sprintf ("Asking %d servers", sb_total) : "Asking the masters for servers");
		else if (sb_scanned && sb_total > 0)
			T_DrawA (x + w / 2, y + h / 2, "No servers match. Loosen the filters or refresh.", FAM_U, 18, C_ASH, 1, 0, 1);
		else if (sb_scanned)
			T_DrawA (x + w / 2, y + h / 2, "No servers found. Check the connection, then refresh.", FAM_U, 18, C_ASH, 1, 0, 1);
		else
			T_DrawA (x + w / 2, y + h / 2, "Press SPACE to look for servers.", FAM_U, 18, C_ASH, 1, 0, 1);
		return;
	}
	ry = y + 64;
	f0 = fade;
	for (r = 0; r < rows && sb_first + r < sb_count; r++)
	{
		i = sb_first + r;
		id = ID_SB_ROW + r;
		addr = SB_Get (key_address, i);
		if (sb_rowaddr[r] != addr)
		{
			sb_rowaddr[r] = Keep (sb_rowaddr[r], addr);
			// a server new to the list fades in; a reordered one does not
			if (strstrofs (sb_seenaddrs, strcat (" ", addr, " ")) < 0)
			{
				sb_seenaddrs = Keep (sb_seenaddrs, strcat (sb_seenaddrs, " ", addr, " "));
				sb_rowseen[r] = now;
			}
			else
				sb_rowseen[r] = -1;
		}
		seen = clamp01 ((now - sb_rowseen[r]) / 0.12);
		fade = f0 * seen;
		sel = (i == sb_pos) ? ((sb_focus_tabs || sb_search_on) ? 1 : 2) : 0;
		RowBack (id, x + 16, ry, w - 32, 44, sel);
		t_quake = TRUE;
		T_Draw (x + 32, ry + 28, T_Fit (SB_Name (i), FAM_U, 17, 0, sbc_map - x - 56), FAM_U, 17, (sel || hot == id) ? C_BONE : '0.87 0.85 0.89', 1, 0);
		t_quake = FALSE;
		T_Draw (sbc_map, ry + 28, T_Fit (SB_Get (key_map, i), FAM_M, 15, 0, 150), FAM_M, 15, C_ASH, 1, 0);
		pl = SB_Players (i);
		mx_ = SB_Max (i);
		// counts aligned on the slash
		T_DrawA (sbc_pl - 28, ry + 28, ftos (pl), FAM_M, 15, pl ? C_BONE : C_SMOKE, 1, 0, 2);
		T_Draw (sbc_pl - 26, ry + 28, strcat ("/", ftos (mx_)), FAM_M, 15, C_SMOKE, 1, 0);
		D_RRect (sbc_bar, ry + 20, 64, 4, 2, C_WHITE, 0.10);
		if (pl)
			D_RRect (sbc_bar, ry + 20, max (4, 64 * min (pl, mx_) / mx_), 4, 2, (pl >= mx_) ? C_BONE : C_ASH, (pl >= mx_) ? 0.55 : 0.7);
		ping = SB_Num (key_ping, i);
		if (ping >= 0xfffd)
			ping = 999;
		Ping_Bars (sbc_ping, ry + 29, ping);
		T_DrawA (sbc_end, ry + 28, (ping >= 999) ? "-" : ftos (min (ping, 999)), FAM_M, 15, C_ASH, 1, 0, 2);
		ry = ry + 46;
	}
	fade = f0;
	if (sb_count > 0 && sb_count <= rows)
		le_col = sbc_map;
		List_End (x + 32, ry + 12, x + w - 32, y + h - 40);
	Scrollbar (x + w - 12, y + 72, h - 88, sb_first, rows, sb_count);
};

// team groups of the roster: by bottom colour
float	ro_n;
float	ro_frags[32], ro_top[32], ro_bottom[32], ro_ping[32], ro_spec[32];
string	ro_name[32];
float	ro_order[32];
float	ro_teams;

void(float i) SB_ReadRoster =
{
	local float r, a, b, t, j, k, ta, tb;
	ro_n = 0;
	ro_teams = (SB_Num (key_teamplay, i) > 0);
	for (r = 0; r < 32; r++)
	{
		if (!SB_ReadPlayer (i, r))
			break;
		ro_frags[ro_n] = rp_frags;
		ro_top[ro_n] = rp_top;
		ro_bottom[ro_n] = rp_bottom;
		ro_ping[ro_n] = rp_ping;
		ro_spec[ro_n] = rp_spec;
		ro_name[ro_n] = Keep (ro_name[ro_n], rp_name);
		ro_order[ro_n] = ro_n;
		ro_n = ro_n + 1;
	}
	// order: players before spectators, by team (bottom colour), by frags
	for (j = 1; j < ro_n; j++)
	{
		k = j;
		while (k > 0)
		{
			a = ro_order[k - 1];
			b = ro_order[k];
			ta = ro_spec[a] * 1000 + ro_teams * ro_bottom[a];
			tb = ro_spec[b] * 1000 + ro_teams * ro_bottom[b];
			if (ta < tb || (ta == tb && ro_frags[a] >= ro_frags[b]))
				break;
			ro_order[k - 1] = b;
			ro_order[k] = a;
			k = k - 1;
		}
	}
};

float	ro_for_serial, ro_for_pos;
string	ro_mark;		// the roster name picked on the PLAYERS tab

void(float x, float y, float w, float h) SB_DrawDetail =
{
	local float i, r, ry, o, team, tf, j, lines, bx, by, teams, hdr, bw;
	local string s, nm;
	Kicker (x + 32, y + 40, "SELECTED SERVER");
	if (!sb_count)
	{
		T_Wrap (x + 32, y + 90, "Nothing selected yet.", FAM_U, 18, C_ASH, 1, w - 64, 26, 2);
		return;
	}
	i = sb_pos;
	t_quake = TRUE;
	nm = SB_Name (i);
	lines = T_Wrap (x + 32, y + 80, nm, FAM_B, 26, C_BONE, 1, w - 64, 30, 2);
	t_quake = FALSE;
	ry = y + 80 + lines * 30 - 4;
	T_Draw (x + 32, ry, SB_Get (key_address, i), FAM_M, 15, C_SMOKE, 1, 0);
	// the rules under the address, as a line of text (a limit of 0 is no
	// limit: left out)
	s = "";
	if (stof (SB_Get (key_fraglimit, i)) > 0)
		s = strcat ("Fraglimit ", SB_Get (key_fraglimit, i));
	if (stof (SB_Get (key_timelimit, i)) > 0)
		s = strcat (s, (s == "") ? "" : strcat ("  ", S_MDOT, "  "), "Timelimit ", SB_Get (key_timelimit, i));
	if (SB_Get (key_gamedir, i) != "")
		s = strcat (s, (s == "") ? "" : strcat ("  ", S_MDOT, "  "), strtoupper (SB_Get (key_gamedir, i)));
	if (s != "")
	{
		ry = ry + 26;
		T_Draw (x + 32, ry, T_Fit (s, FAM_U, 15, 0, w - 64), FAM_U, 15, C_ASH, 1, 0);
	}
	// the map and the room left, set large between two rules
	by = ry + 20;
	D_HLine (x + 32, by, w - 64, C_WHITE, 0.07);
	Kicker (x + 32, by + 34, "MAP");
	T_Draw (x + 30, by + 82, T_Fit (SB_Get (key_map, i), FAM_D, 36, 0, w / 2 - 56), FAM_D, 36, C_BONE, 1, 0);
	// the second column on the slab's mid-line, as on Demos and Hub
	Kicker (x + w / 2, by + 34, "PLAYERS");
	T_Draw (x + w / 2, by + 82, sprintf ("%d/%d", SB_Players (i), SB_Max (i)), FAM_D, 36, C_BONE, 1, 0);
	D_HLine (x + 32, by + 104, w - 64, C_WHITE, 0.07);
	ry = by + 104 + 34;
	// the roster, grouped by team with their totals
	if (ro_for_serial != sb_serial || ro_for_pos != sb_pos || fmodp (floor (now), 2) == 0)
	{
		SB_ReadRoster (i);
		ro_for_serial = sb_serial;
		ro_for_pos = sb_pos;
	}
	Kicker (x + 32, ry, "ROSTER");
	T_DrawA (x + w - 32, ry, "FRAGS", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	ry = ry + 12;
	teams = (SB_Num (key_teamplay, i) > 0);
	team = -1;
	// rows stop 32 above the buttons, keeping room for the "more" line; one
	// 28 du pitch from a team's header to its players and between players
	by = y + h - 84;
	for (r = 0; r < ro_n; r++)
	{
		o = ro_order[r];
		hdr = (teams && !ro_spec[o] && ro_bottom[o] != team) ? 38 : 0;
		if (ry + hdr + 28 + ((r < ro_n - 1) ? 22 : 0) > by - 32)
			break;
		// in team games a header per team: its colour and its total
		if (hdr)
		{
			team = ro_bottom[o];
			tf = 0;
			for (j = 0; j < ro_n; j++)
				if (!ro_spec[j] && ro_bottom[j] == team)
					tf = tf + ro_frags[j];
			D_HLine (x + 32, ry + 8, w - 64, C_WHITE, 0.06);
			// the players' chip shape, in the team's one colour
			ColourChip (x + 32, ry + 18, 10, 16, team, team);
			T_Draw (x + 52, ry + 32, strtoupper (pc_name[bound (0, team, 13)]), FAM_B, 13, vlerp (C_BONE, PlayerColour (team, 1), 0.35), 1, 0.1);
			T_DrawA (x + w - 32, ry + 32, ftos (tf), FAM_M, 15, C_BONE, 1, 0, 2);
			ry = ry + 38;
		}
		if (ro_mark != "" && ro_name[o] == ro_mark)
			D_RRect (x + 16, ry + 2, w - 32, 28, 8, C_WHITE, 0.07);
		ColourChip (x + 32, ry + 8, 10, 16, ro_top[o], ro_bottom[o]);
		t_quake = TRUE;
		T_Draw (x + 54, ry + 22, T_Fit (ro_name[o], FAM_U, 16, 0, w - 170), FAM_U, 16, ro_spec[o] ? C_SMOKE : C_BONE, 1, 0);
		t_quake = FALSE;
		T_DrawA (x + w - 32, ry + 22, ro_spec[o] ? "spec" : ftos (ro_frags[o]), FAM_M, 15, ro_spec[o] ? C_SMOKE : C_ASH, 1, 0, 2);
		ry = ry + 28;
	}
	if (r < ro_n)
		T_Draw (x + 54, ry + 20, strcat ("+ ", ftos (ro_n - r), " more"), FAM_U, 15, C_SMOKE, 1, 0);
	if (!ro_n)
		T_Draw (x + 32, ry + 24, "No players.", FAM_U, 16, C_SMOKE, 1, 0);
	// actions: the secondary as wide as its content and 20 du either side
	bx = x + 32;
	s = (SB_Get (key_qtvstream, i) != "") ? "WATCH" : "SPECTATE";
	bw = max (160, T_Width (s, FAM_B, 16, 0.1) + 30 + 40);
	Button (ID_SB_JOIN, bx, by, w - 64 - bw - 12, 52, "JOIN", IC_ARROW_R, TRUE, FALSE);
	Button2 (ID_SB_WATCH, x + w - 32 - bw, by, bw, 52, s, IC_EYE, TRUE, FALSE, C_BONE);
};

// players across the servers of the view
#define	PL_MAX	200
float	pl_n, pl_serial, pl_first, pl_pos;
float	pl_srv[PL_MAX], pl_frags[PL_MAX], pl_top[PL_MAX], pl_bottom[PL_MAX], pl_ping[PL_MAX];
string	pl_name[PL_MAX];

void() PL_Gather =
{
	local float i, r;
	pl_n = 0;
	for (i = 0; i < sb_count && pl_n < PL_MAX; i++)
		for (r = 0; r < 32 && pl_n < PL_MAX; r++)
		{
			if (!SB_ReadPlayer (i, r))
				break;
			if (rp_spec)
				continue;
			pl_srv[pl_n] = i;
			pl_frags[pl_n] = rp_frags;
			pl_top[pl_n] = rp_top;
			pl_bottom[pl_n] = rp_bottom;
			pl_ping[pl_n] = rp_ping;
			pl_name[pl_n] = Keep (pl_name[pl_n], rp_name);
			pl_n = pl_n + 1;
		}
	pl_serial = sb_serial;
};

void(float x, float y, float w, float h) PL_Draw =
{
	local float r, rows, ry, k, id, fd, n;
	if (pl_serial != sb_serial)
		PL_Gather ();
	rows = floor ((h - 72) / 46);
	// a list that scrolls shows its next row faded under the padding
	if (pl_n > rows && h - 16 - (64 + rows * 46) < 24)
		rows = rows - 1;
	pl_pos = bound (0, pl_pos, max (0, pl_n - 1));
	if (pl_pos < pl_first)
		pl_first = pl_pos;
	if (pl_pos >= pl_first + rows)
		pl_first = pl_pos - rows + 1;
	Kicker (x + 32, y + 40, "PLAYER");
	Kicker (x + w * 0.42, y + 40, "SERVER");
	T_DrawA (x + w - 132, y + 40, "FRAGS", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	T_DrawA (x + w - 32, y + 40, "PING", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	D_HLine (x + 32, y + 56, w - 64, C_WHITE, 0.07);
	if (!pl_n)
	{
		if (SB_Waiting ())
			SB_Asking (x + w / 2, y + h / 2, (sb_total > 0) ? sprintf ("Asking %d servers", sb_total) : "Asking the masters for servers");
		else
			T_DrawA (x + w / 2, y + h / 2, "No players on the servers listed.", FAM_U, 18, C_ASH, 1, 0, 1);
		return;
	}
	ry = y + 64;
	n = rows + (pl_first + rows < pl_n);
	fd = fade;
	Clip_Push (x, y, w, h - 16);
	for (r = 0; r < n && pl_first + r < pl_n; r++)
	{
		k = pl_first + r;
		id = ID_SB_PL + r;
		if (r == rows)
			fade = fd * 0.35;
		else
			RowBack (id, x + 16, ry, w - 32, 44, (k == pl_pos) ? 2 : 0);
		ColourChip (x + 32, ry + 14, 10, 16, pl_top[k], pl_bottom[k]);
		t_quake = TRUE;
		T_Draw (x + 54, ry + 28, T_Fit (pl_name[k], FAM_U, 17, 0, w * 0.42 - 70), FAM_U, 17, C_BONE, 1, 0);
		T_Draw (x + w * 0.42, ry + 28, T_Fit (SB_Name (pl_srv[k]), FAM_U, 16, 0, w * 0.58 - 200), FAM_U, 16, C_ASH, 1, 0);
		t_quake = FALSE;
		T_DrawA (x + w - 132, ry + 28, ftos (pl_frags[k]), FAM_M, 15, C_ASH, 1, 0, 2);
		T_DrawA (x + w - 32, ry + 28, ftos (pl_ping[k]), FAM_M, 15, Ping_Colour (pl_ping[k]), 1, 0, 2);
		ry = ry + 46;
	}
	fade = fd;
	Clip_Pop ();
	if (pl_n <= rows)
		List_End (x + 32, ry + 12, x + w - 32, y + h - 40);
	Scrollbar (x + w - 12, y + 72, h - 88, pl_first, rows, pl_n);
};

// filters
#define	SBO_COUNT	7
string	sbo_label[SBO_COUNT] = {"Hide empty servers", "Hide servers with players", "Hide full servers", "Hide high ping", "Ping limit", "Proxies", "Sort by"};
string	sbo_help[SBO_COUNT] = {
	"Servers nobody is playing on stay out of the list.",
	"Only empty servers: for practice or a fresh start.",
	"Servers with no free player slot stay out of the list.",
	"Servers above the ping limit stay out of the list.",
	"The highest ping shown when high pings are hidden.",
	"Proxies relay games: hidden, shown, or only proxies.",
	"The order of the list. Click a column head to change it too."
};

string(float k) SBO_Value =
{
	local float v;
	local string s;
	if (k == 4)
		return strcat (cvar_string ("sb_pinglimit"), " ms");
	if (k == 5)
	{
		v = cvar ("sb_showproxies");
		return (v == 2) ? "Only" : (v == 1) ? "Shown" : "Hidden";
	}
	if (k == 6)
	{
		s = cvar_string ("sb_sortservers");
		v = str2chr (s, 0);
		if (v == '-')
			v = str2chr (s, 1);
		return (v == '1') ? "Name" : (v == '5') ? "Map" : (v == '6') ? "Players" : "Ping";
	}
	return "";
};

string(float k) SBO_Cvar =
{
	switch (k)
	{
	case 0: return "sb_hideempty";
	case 1: return "sb_hidenotempty";
	case 2: return "sb_hidefull";
	case 3: return "sb_hidehighping";
	}
	return "";
};

void(float k, float dir) SBO_Change =
{
	local float v;
	local string s;
	if (k <= 3)
		cvar_set (SBO_Cvar (k), cvar (SBO_Cvar (k)) ? "0" : "1");
	else if (k == 4)
		cvar_set ("sb_pinglimit", ftos (bound (20, cvar ("sb_pinglimit") + dir * 10, 400)));
	else if (k == 5)
		cvar_set ("sb_showproxies", ftos (fmodp (cvar ("sb_showproxies") + dir, 3)));
	else if (k == 6)
	{
		s = cvar_string ("sb_sortservers");
		v = str2chr (s, 0);
		if (v == '-')
			v = str2chr (s, 1);
		v = (v == '3') ? 0 : (v == '1') ? 1 : (v == '5') ? 2 : 3;
		v = fmodp (v + dir, 4);
		cvar_set ("sb_sortservers", (v == 0) ? "3" : (v == 1) ? "1" : (v == 2) ? "5" : "-6");
	}
	Snd ("neo/toggle.wav");
};

void(float x, float y, float w, float h) SBO_Draw =
{
	local float k, ry, id, on, foc, dep, fd;
	ry = y + 24;
	fd = fade;
	for (k = 0; k < SBO_COUNT; k++)
	{
		id = ID_SB_OPT + k;
		foc = (sb_optpos == k && !sb_focus_tabs);
		// the ping limit applies only while high pings are hidden: quieter
		// until then, still free to set ahead
		dep = (k == 4 && !cvar (SBO_Cvar (3)));
		RowBack (id, x + 16, ry, w - 32, 56, foc ? 2 : 0);
		T_Draw (x + 32, ry + 35, sbo_label[k], FAM_U, 18, dep ? C_SMOKE : C_BONE, 1, 0);
		if (k <= 3)
		{
			on = cvar (SBO_Cvar (k));
			Toggle (id, x + w - 32 - 44, ry + 16, on, foc);
		}
		else
		{
			if (dep)
				fade = fd * 0.45;
			Stepper (x + w - 32, ry, SBO_Value (k), foc);
			fade = fd;
		}
		ry = ry + 60;
	}
};

// a line of the filters' summary; lit when it belongs to the focused filter
float(float x, float y, float w, string s, float lit) SBO_Line =
{
	D_RRect (x, y - 9, 6, 6, 3, lit ? C_SIGNAL : C_BONE, lit ? 1 : 0.4);
	T_Draw (x + 20, y, T_Fit (s, FAM_U, 16, 0, w - 20), FAM_U, 16, C_BONE, lit ? 1 : 0.7, 0);
	return y + 34;
};

// what the filters take out, in words
void(float x, float y, float w, float lim) SBO_Summary =
{
	local float v, n;
	Kicker (x, y, "IN FORCE");
	y = y + 44;
	n = 0;
	if (cvar ("sb_hideempty") && y < lim)
	{
		y = SBO_Line (x, y, w, "Empty servers left out", sb_optpos == 0);
		n = n + 1;
	}
	if (cvar ("sb_hidenotempty") && y < lim)
	{
		y = SBO_Line (x, y, w, "Servers with players left out", sb_optpos == 1);
		n = n + 1;
	}
	if (cvar ("sb_hidefull") && y < lim)
	{
		y = SBO_Line (x, y, w, "Full servers left out", sb_optpos == 2);
		n = n + 1;
	}
	if (cvar ("sb_hidehighping") && y < lim)
	{
		y = SBO_Line (x, y, w, sprintf ("Pings over %d ms left out", cvar ("sb_pinglimit")), sb_optpos == 3 || sb_optpos == 4);
		n = n + 1;
	}
	v = cvar ("sb_showproxies");
	if (v != 1 && y < lim)
	{
		y = SBO_Line (x, y, w, (v == 2) ? "Only proxies" : "Proxies left out", sb_optpos == 5);
		n = n + 1;
	}
	if (sb_search != "" && y < lim)
	{
		y = SBO_Line (x, y, w, strcat ("Names containing ", "\"", sb_search, "\""), FALSE);
		n = n + 1;
	}
	if (!n && y < lim)
		y = SBO_Line (x, y, w, "Nothing left out", FALSE);
	if (y < lim)
		SBO_Line (x, y, w, strcat ("Sorted by ", strtolower (SBO_Value (6))), sb_optpos == 6);
};

// under the filters: the first servers they let through, so a change shows at once
void(float x, float y, float w, float h) SB_Preview =
{
	local float r, rows, ry, i;
	D_HLine (x + 32, y, w - 64, C_WHITE, 0.07);
	Kicker (x + 32, y + 44, "FIRST THROUGH THE FILTERS");
	rows = floor ((h - 80) / 40);
	if (!sb_count)
	{
		T_Draw (x + 32, y + 88, SB_Waiting () ? "Waiting for servers to answer." : "No server passes these filters.", FAM_U, 17, C_ASH, 1, 0);
		return;
	}
	ry = y + 88;
	for (r = 0; r < rows && r < sb_count; r++)
	{
		i = r;
		t_quake = TRUE;
		T_Draw (x + 32, ry, T_Fit (SB_Name (i), FAM_U, 16, 0, w - 300), FAM_U, 16, C_BONE, 0.85, 0);
		t_quake = FALSE;
		T_DrawA (x + w - 132, ry, sprintf ("%d/%d", SB_Players (i), SB_Max (i)), FAM_M, 14, C_ASH, 1, 0, 2);
		T_DrawA (x + w - 32, ry, sprintf ("%d ms", SB_Num (key_ping, i)), FAM_M, 14, Ping_Colour (SB_Num (key_ping, i)), 1, 0, 2);
		ry = ry + 40;
	}
};
void() Servers_Draw =
{
	local float lx, lw, dx, dw, y, h, k, oc, ot;
	local string stat;
	if (!exiting)
	{
		SB_CheckSettings ();
		// answers are read when the list is asked for: every frame while a
		// refresh may still be answered, so that their pings hold no frame waits
		if (SB_Waiting ())
			gethostcachevalue (SLIST_HOSTCACHETOTALCOUNT);
		if (sb_scanned && (time >= sb_resorttime || (time >= sb_resorttime - 0.75 && gethostcachevalue (SLIST_HOSTCACHETOTALCOUNT) != sb_total)))
		{
			// growth, not a filter change, keeps the wait open
			oc = sb_count;
			ot = sb_total;
			SB_Resort ();
			if (sb_count > oc || sb_total != ot)
				sb_changetime = time;
		}
		// the masters answered: the busy toast says how many came back
		if (toast_busy && sb_count > 0 && sb_changetime > sb_refreshtime)
			Toast_Done (sprintf ("%d servers answered", sb_count));
	}
	stat = strcat (ftos (sb_count), " SERVERS  ", S_MDOT, "  ", ftos (players_seen), " PLAYING");
	Header ("MULTIPLAYER", "SERVERS", stat);
	BackLink ();
	tab_room = 360;
	Tabs (ID_SB_TAB, "BROWSE|PLAYERS|FILTERS", sb_tab, sb_focus_tabs);
	In (1);
	Search (ID_SB_SEARCH, W - MARGIN - 360, 210, 360, sb_search, "Search servers", sb_search_on);
	In_Done ();
	y = 281;
	h = H - y - 112;
	lx = ColX (0);
	lw = ColW (8);
	dx = ColX (8);
	dw = ColW (4);
	In (2);
	Panel (lx, y, lw, h);
	if (sb_tab == 0)
		SB_DrawList (lx, y, lw, h);
	else if (sb_tab == 1)
	{
		PL_Draw (lx, y, lw, h);
		if (pl_n && sb_pos != pl_srv[pl_pos])
			SB_Select (pl_srv[pl_pos]);
	}
	else
	{
		SBO_Draw (lx, y, lw, h);
		SB_Preview (lx, y + SBO_COUNT * 60 + 48, lw, h - SBO_COUNT * 60 - 48);
	}
	In (3);
	Panel (dx, y, dw, h);
	if (sb_tab == 2)
	{
		Kicker (dx + 32, y + 40, "ABOUT THIS FILTER");
		// stacked from the top, SHOWING and REFRESH pinned to the bottom
		k = T_Wrap (dx + 32, y + 84, sbo_help[sb_optpos], FAM_U, 18, C_BONE, 1, dw - 64, 26, 3);
		k = y + 84 + (k - 1) * 26 + 40;
		D_HLine (dx + 32, k, dw - 64, C_WHITE, 0.07);
		SBO_Summary (dx + 32, k + 48, dw - 64, y + h - 258);
		// what the filters leave: a count and its share of the masters' list
		Kicker (dx + 32, y + h - 214, "SHOWING");
		k = T_Draw (dx + 30, y + h - 148, ftos (sb_count), FAM_D, 48, C_BONE, 1, 0);
		T_Draw (dx + 30 + k + 12, y + h - 148, strcat ("of ", ftos (sb_total), " servers"), FAM_U, 18, C_ASH, 1, 0);
		D_RRect (dx + 32, y + h - 126, dw - 64, 4, 2, C_WHITE, 0.1);
		if (sb_total > 0)
			D_RRect (dx + 32, y + h - 126, (dw - 64) * sb_count / sb_total, 4, 2, C_BONE, 0.8);
		Button2 (ID_SB_REFRESH, dx + 32, y + h - 84, dw - 64, 52, "REFRESH LIST", IC_REFRESH, TRUE, FALSE, C_BONE);
	}
	else
	{
		ro_mark = (sb_tab == 1 && pl_n) ? pl_name[pl_pos] : "";
		SB_DrawDetail (dx, y, dw, h);
		ro_mark = "";
	}
	In_Done ();
	if (sb_search_on)
		HintBar ("TYPE|Search|ENTER|Done|ESC|Clear");
	else if (sb_tab == 2)
		HintBar (strcat (S_UPDN, "|Filter|", S_LR, "|Change|TAB|Next tab|ESC|Back"));
	else
		HintBar (strcat (S_UPDN, "|Select|ENTER|Join|S|Spectate|SPACE|Refresh|INS|Add|TAB|Next tab|ESC|Back"));
};

float(float k, float c) Servers_Key =
{
	if (sb_search_on)
	{
		if (k == K_ESCAPE)
		{
			sb_search = Keep (sb_search, "");
			sb_search_on = FALSE;
		}
		else if (k == K_ENTER || k == K_KP_ENTER || k == K_DOWNARROW || k == K_TAB)
			sb_search_on = FALSE;
		else if (k == K_BACKSPACE)
			sb_search = Keep (sb_search, Edit_Back (sb_search));
		else if (c >= 32 && c < 127)
			sb_search = Keep (sb_search, Edit_Char (sb_search, c, 31));
		return TRUE;
	}
	if (k == K_TAB)
	{
		sb_tab = fmodp (sb_tab + (key_shift ? -1 : 1), 3);
		view_t0 = now - ENTER_DELAY - 0.2;
		Snd ("neo/tick.wav");
		return TRUE;
	}
	if (c == '/' || (c == 'f' && key_ctrl))
	{
		sb_search_on = TRUE;
		sb_tab = 0;
		caret_t = now;
		return TRUE;
	}
	if (k == K_SPACE || c == 'r' || c == 'R')
	{
		SB_Refresh ();
		return TRUE;
	}
	if (k == K_INS)
	{
		Modal_Open (MOD_ADDSRV);
		return TRUE;
	}
	if (sb_tab == 2)
	{
		if (k == K_UPARROW)
			sb_optpos = max (0, sb_optpos - 1);
		else if (k == K_DOWNARROW)
			sb_optpos = min (SBO_COUNT - 1, sb_optpos + 1);
		else if (k == K_LEFTARROW)
			SBO_Change (sb_optpos, -1);
		else if (k == K_RIGHTARROW || k == K_ENTER || k == K_KP_ENTER)
			SBO_Change (sb_optpos, 1);
		else
			return FALSE;
		return TRUE;
	}
	if (sb_tab == 1)
	{
		if (k == K_UPARROW)
			pl_pos = pl_pos - 1;
		else if (k == K_DOWNARROW)
			pl_pos = pl_pos + 1;
		else if (k == K_PGUP)
			pl_pos = pl_pos - 10;
		else if (k == K_PGDN)
			pl_pos = pl_pos + 10;
		else if (k == K_ENTER || k == K_KP_ENTER)
		{
			if (pl_n)
			{
				SB_Select (pl_srv[pl_pos]);
				sb_tab = 0;
			}
		}
		else
			return FALSE;
		pl_pos = bound (0, pl_pos, max (0, pl_n - 1));
		return TRUE;
	}
	if (k == K_UPARROW)
		SB_Move (-1);
	else if (k == K_DOWNARROW)
		SB_Move (1);
	else if (k == K_PGUP)
		SB_Move (-10);
	else if (k == K_PGDN)
		SB_Move (10);
	else if (k == K_HOME)
		SB_Select (0);
	else if (k == K_END)
		SB_Select (sb_count - 1);
	else if (k == K_MWHEELUP)
		SB_Move (-3);
	else if (k == K_MWHEELDOWN)
		SB_Move (3);
	else if (k == K_ENTER || k == K_KP_ENTER)
		SB_Connect (FALSE);
	else if (c == 's' || c == 'S' || c == 'o')
		SB_Connect (TRUE);
	else if (c == 'w' || c == 'W')
		SB_Watch ();
	else
		return FALSE;
	return TRUE;
};

void(float digit) SB_SortBy =
{
	local string s;
	s = cvar_string ("sb_sortservers");
	if (str2chr (s, 0) == digit)
		cvar_set ("sb_sortservers", strcat ("-", chr2str (digit)));
	else
		cvar_set ("sb_sortservers", chr2str (digit));
	Snd ("neo/toggle.wav");
};

void(float id) Servers_Click =
{
	if (id >= ID_SB_TAB && id < ID_SB_TAB + 3)
	{
		if (sb_tab != id - ID_SB_TAB)
			view_t0 = now - ENTER_DELAY - 0.2;
		sb_tab = id - ID_SB_TAB;
		sb_search_on = FALSE;
	}
	else if (id == ID_SB_SEARCH)
	{
		sb_search_on = TRUE;
		caret_t = now;
	}
	else if (id == ID_SB_REFRESH)
		SB_Refresh ();
	else if (id == ID_SB_JOIN)
		SB_Connect (FALSE);
	else if (id == ID_SB_WATCH)
		SB_Watch ();
	else if (id == ID_SB_HEAD)
		SB_SortBy ('1');
	else if (id == ID_SB_HEAD + 1)
		SB_SortBy ('5');
	else if (id == ID_SB_HEAD + 2)
		SB_SortBy ('6');
	else if (id == ID_SB_HEAD + 3)
		SB_SortBy ('3');
	else if (id >= ID_SB_ROW && id < ID_SB_ROW + 50)
	{
		sb_search_on = FALSE;
		if (sb_lastclick_id == id && now - sb_lastclick < 0.4 && sb_pos == sb_first + id - ID_SB_ROW)
			SB_Connect (FALSE);
		else
			SB_Select (sb_first + id - ID_SB_ROW);
		sb_lastclick = now;
		sb_lastclick_id = id;
	}
	else if (id >= ID_SB_PL && id < ID_SB_PL + 50)
		pl_pos = pl_first + id - ID_SB_PL;
	else if (id >= ID_SB_OPT && id < ID_SB_OPT + SBO_COUNT)
	{
		sb_optpos = id - ID_SB_OPT;
		SBO_Change (sb_optpos, 1);
	}
};

void() Servers_Hover =
{
	if (mouse_moved && hot >= ID_SB_OPT && hot < ID_SB_OPT + SBO_COUNT)
		sb_optpos = hot - ID_SB_OPT;
};
