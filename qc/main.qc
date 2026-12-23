// main.qc -- the entry points: drawing, keys, the menu opening and closing,
// console commands; view changes and the modal layer

float	menu_open;
float	menu_opened_t;
string	cursor_pic;

void() Views_Init;
void(float v) View_Draw;
float(float v, float k, float c) View_Key;
void(float v, float id) View_Click;
void(float v) View_Hover;
void(float v) View_Enter;
void(float v, float id) View_Release;
void() Modal_Draw;
float(float k, float c) Modal_Key;
void(float id) Modal_Click;
void() Sfx_Init;

// a test sequence from a file (neo_seqfile): lines "<seconds> <verb> <args>",
// timed by the real clock from the first frame; verbs clock <t>|real,
// cursor <fx> <fy>|off, key <scan> [chr], down <scan>, up <scan>,
// shot <name>, cmd <console text>
#define	SEQ_MAX	256
float	seq_n, seq_i, seq_t0, seq_loaded;
float	seq_at[SEQ_MAX];
string	seq_line[SEQ_MAX];
void(float scan, float chr) m_keydown;
void(float scan, float chr) m_keyup;

void() Seq_Load =
{
	local float f, n;
	local string s;
	seq_loaded = TRUE;
	if (cvar_string ("neo_seqfile") == "")
		return;
	f = fopen (cvar_string ("neo_seqfile"), FILE_READ);
	if (f < 0)
	{
		print ("neo: no sequence file ", cvar_string ("neo_seqfile"), "\n");
		return;
	}
	// the file has no empty lines: fgets gives "" at its end
	for (s = fgets (f); s != "" && seq_n < SEQ_MAX; s = fgets (f))
	{
		n = tokenize (s);
		if (n < 2 || substring (argv (0), 0, 2) == "//")
			continue;
		seq_at[seq_n] = stof (argv (0));
		seq_line[seq_n] = strzone (substring (s, argv_start_index (1), -1));
		seq_n = seq_n + 1;
	}
	fclose (f);
	seq_t0 = gettime ();
	print (sprintf ("neo: sequence of %d steps\n", seq_n));
};

void() Seq_Tick =
{
	local float t, k;
	local string verb, s;
	if (!seq_loaded)
		Seq_Load ();
	t = gettime () - seq_t0;
	while (seq_i < seq_n && seq_at[seq_i] <= t)
	{
		s = seq_line[seq_i];
		seq_i = seq_i + 1;
		tokenize (s);
		verb = argv (0);
		if (verb == "clock")
			cvar_set ("neo_clock", (argv (1) == "real") ? "" : argv (1));
		else if (verb == "cursor")
			cvar_set ("neo_cursor", (argv (1) == "off") ? "" : strcat (argv (1), " ", argv (2)));
		else if (verb == "key")
		{
			k = stof (argv (1));
			m_keydown (k, stof (argv (2)));
			m_keyup (k, stof (argv (2)));
		}
		else if (verb == "down")
			m_keydown (stof (argv (1)), 0);
		else if (verb == "up")
			m_keyup (stof (argv (1)), 0);
		else if (verb == "shot")
			localcmd (sprintf ("screenshot neo_shots/%s.png\n", argv (1)));
		else if (verb == "cmd")
			localcmd (strcat (substring (s, argv_start_index (1), -1), "\n"));
		else if (verb == "print")
			print (sprintf ("neo seq %.2f: %s\n", t, substring (s, argv_start_index (1), -1)));
	}
};
void() Cursor_Set =
{
	local float px;
	local string p;
	if (du < 1.2)
		px = 32;
	else if (du < 1.7)
		px = 48;
	else
		px = 64;
	// a hand over anything that acts
	p = strcat ("gfx/neo/cursor", hot ? "hot" : "", ftos (px), ".png");
	if (p != cursor_pic)
	{
		cursor_pic = Keep (cursor_pic, p);
		if (hot)
			setcursormode (TRUE, cursor_pic, [px * 12 / 32, px * 2.4 / 32, 0]);
		else
			setcursormode (TRUE, cursor_pic, [px * 3 / 32, px * 2.5 / 32, 0]);
	}
};

void(float v, float dir) Go =
{
	if (v == view)
		return;
	view_prev = view;
	view = v;
	view_t0 = now;
	view_dir = dir;
	trace_t0 = now;
	first_open = FALSE;
	View_Enter (v);
	Snd ((dir > 0) ? "neo/back.wav" : "neo/select.wav");
};

void(float v) Menu_Open =
{
	if (!menu_open)
	{
		menu_open = TRUE;
		menu_opened_t = now;
		first_open = TRUE;
		view = V_NONE;
		cursor_pic = Keep (cursor_pic, "");
		Hits_Clear ();
	}
	setkeydest (KEY_MENU);
	key_shift = key_ctrl = key_alt = FALSE;
	if (view == V_NONE)
	{
		view_prev = V_NONE;
		view = v;
		view_t0 = now;
		trace_t0 = now;
		View_Enter (v);
	}
	else
		Go (v, -1);
};

void() Menu_Close =
{
	menu_open = FALSE;
	modal = MOD_NONE;
	view = V_NONE;
	setcursormode (FALSE);
	cursor_pic = Keep (cursor_pic, "");
	setkeydest (KEY_GAME);
};

void() Neo_Probe;
void() m_init =
{
	Reg ("neo_probe", "0");
	if (cvar ("neo_probe"))
		Neo_Probe ();
	Reg ("neo_clock", "");
	Reg ("neo_clockstep", "0.0333");
	Reg ("neo_timescale", "1");
	Reg ("neo_cursor", "");
	Reg ("neo_noscene", "0");
	Reg ("neo_seqfile", "");
	Reg ("neo_open", "");
	RegA ("neo_reducemotion", "0");
	RegA ("neo_sounds", "1");
	RegA ("neo_additive", "1");
	RegA ("neo_fallbacks", "1");
	registercommand ("menu_main");
	registercommand ("menu_singleplayer");
	registercommand ("menu_multiplayer");
	registercommand ("menu_slist");
	registercommand ("menu_demos");
	registercommand ("menu_hub");
	registercommand ("menu_keys");
	registercommand ("menu_options");
	registercommand ("menu_setup");
	registercommand ("help");
	registercommand ("menu_help");
	registercommand ("menu_quit");
	registercommand ("menu_load");
	registercommand ("menu_save");
	registercommand ("menu_neo");
	t_stag_t = -1;
	fade = base_fade = 1;
	Text_Init ();
	Draw_Init ();
	Bg_Init ();
	Hero_Init ();
	Sfx_Init ();
	Views_Init ();
};

void() m_shutdown =
{
	if (hero)
		remove (hero);
};

void() Cursor_Fake_Draw =
{
	if (!cursor_fake)
		return;
	fade = 1;
	ofs_x = ofs_y = 0;
	if (hot)
		D_Pic (mx - 12, my - 2.4, 32, 32, "gfx/neo/cursorhot64.png", C_WHITE, 1);
	else
		D_Pic (mx - 3, my - 2.5, 32, 32, "gfx/neo/cursor64.png", C_WHITE, 1);
};

float dims_logged_x, dims_logged_p;

void(vector size, vector pixels) m_draw =
{
	local float p;
	if (size_x != dims_logged_x || pixels_x != dims_logged_p)
	{
		dims_logged_x = size_x;
		dims_logged_p = pixels_x;
		print (sprintf ("neo: canvas %v, pixels %v\n", size, pixels));
	}
	Seq_Tick ();
	if (cvar_string ("neo_open") != "")
	{
		// a screen named on the command line, once the menu runs
		localcmd (strcat ("menu_neo ", cvar_string ("neo_open"), "\n"));
		cvar_set ("neo_open", "");
	}
	if (!menu_open)
		return;
	if (getkeydest () != KEY_MENU)
	{
		menu_open = FALSE;
		view = V_NONE;
		return;
	}
	Screen_Set (size, pixels);
	Clock_Tick ();
	reduce_motion = cvar ("neo_reducemotion");
	in_game = (clientstate () == 2);
	Cursor_Set ();
	Pointer_Update ();
	if (!modal)
		View_Hover (view);
	Hero_Physics ();
	Hits_Clear ();
	ofs_x = ofs_y = 0;
	fade = base_fade = 1;
	clip_sp = 0;
	add_ok = (cvar ("neo_additive") != 0);
	fb_on = (cvar ("neo_fallbacks") != 0);
	Bg_Draw ();

	// the previous view on its way out, the current one coming in
	p = (now - view_t0) / EXIT_DUR;
	if (reduce_motion)
		p = (now - view_t0) / 0.12;
	// the main screen's chosen word stays 80 ms longer than the rest
	if (view_prev != V_NONE && (p < 1 || (view_prev == V_MAIN && !reduce_motion && now - view_t0 < 0.16)))
	{
		exiting = TRUE;
		// the old view drops away fast; the new one starts as it goes
		base_fade = 1 - ease_outc (min (p, 1));
		ofs_x = reduce_motion ? 0 : 16 * view_dir * ease_outc (min (p, 1));
		fade = base_fade;
		// the old view's regions are not clickable
		View_Draw (view_prev);
		Hits_Clear ();
		exiting = FALSE;
	}
	ofs_x = ofs_y = 0;
	fade = base_fade = 1;
	if (modal)
		base_fade = fade = 1;
	View_Draw (view);
	ofs_x = ofs_y = 0;
	fade = base_fade = 1;
	if (view == V_MAIN || view == V_SETTINGS || view == V_SERVERS || view == V_DEMOS || view == V_HUB || view == V_PLAY || view == V_ABOUT)
		TopBar ();
	if (modal || modal_closing)
		Modal_Draw ();
	Toast_Draw ();
	Clip_Reset ();
	Grain_Draw ();
	Cursor_Fake_Draw ();
};

// a key and the character it typed; the clock steps on F10 while frozen
void(float scan, float chr) m_keydown =
{
	local float id;
	if (scan == K_SHIFT)
		key_shift = TRUE;
	else if (scan == K_CTRL)
		key_ctrl = TRUE;
	else if (scan == K_ALT)
		key_alt = TRUE;
	if (!menu_open)
		return;
	if (clock_frozen && scan == K_F1 + 9)
	{
		cvar_set ("neo_clock", ftos (now + cvar ("neo_clockstep")));
		return;
	}
	if (clock_frozen && scan == K_F1 + 8)
	{
		cvar_set ("neo_clock", ftos (max (0, now - cvar ("neo_clockstep"))));
		return;
	}
	if (scan == K_MOUSE1)
	{
		id = hot;
		press_id = id;
		if (modal)
			Modal_Click (id);
		else if (id)
			View_Click (view, id);
		return;
	}
	if (modal)
	{
		Modal_Key (scan, chr);
		return;
	}
	if (View_Key (view, scan, chr))
		return;
	if (scan == K_ESCAPE || scan == K_MOUSE2)
	{
		if (view != V_MAIN)
			Go (V_MAIN, 1);
		else if (in_game)
			Menu_Close ();
		else
			Modal_Open (MOD_QUIT);
	}
};

void(float scan, float chr) m_keyup =
{
	if (scan == K_SHIFT)
		key_shift = FALSE;
	else if (scan == K_CTRL)
		key_ctrl = FALSE;
	else if (scan == K_ALT)
		key_alt = FALSE;
	else if (scan == K_MOUSE1)
	{
		if (menu_open && !modal)
			View_Release (view, press_id);
		press_id = 0;
	}
};

// Escape and togglemenu: the main view opens; from it the menu closes
void(float wantmode) m_toggle =
{
	if (!wantmode)
	{
		if (menu_open)
			Menu_Close ();
		return;
	}
	if (menu_open && view == V_MAIN && !modal)
	{
		if (clientstate () == 2)
			Menu_Close ();
		return;
	}
	Menu_Open (V_MAIN);
};

float(string s) View_ByName =
{
	switch (s)
	{
	case "main":		return V_MAIN;
	case "play":		return V_PLAY;
	case "servers":		return V_SERVERS;
	case "demos":		return V_DEMOS;
	case "hub":			return V_HUB;
	case "settings":	return V_SETTINGS;
	case "about":		return V_ABOUT;
	}
	return V_NONE;
};

void(float v, float tab) View_SetTab;

float(string cmd) m_consolecommand =
{
	local float v;
	tokenize (cmd);
	switch (argv (0))
	{
	case "menu_main":			Menu_Open (V_MAIN); return TRUE;
	case "menu_singleplayer":
	case "menu_load":
	case "menu_save":			Menu_Open (V_PLAY); return TRUE;
	case "menu_multiplayer":
	case "menu_slist":			Menu_Open (V_SERVERS); return TRUE;
	case "menu_demos":			Menu_Open (V_DEMOS); return TRUE;
	case "menu_hub":			Menu_Open (V_HUB); return TRUE;
	case "menu_options":		Menu_Open (V_SETTINGS); return TRUE;
	case "menu_keys":			Menu_Open (V_SETTINGS); View_SetTab (V_SETTINGS, 2); return TRUE;
	case "menu_setup":			Menu_Open (V_SETTINGS); View_SetTab (V_SETTINGS, 3); return TRUE;
	case "help":
	case "menu_help":			Menu_Open (V_ABOUT); return TRUE;
	case "menu_quit":			Menu_Open (V_MAIN); Modal_Open (MOD_QUIT); return TRUE;
	case "menu_neo":
		if (argv (1) == "probe")
		{
			Neo_Probe ();
			print (sprintf ("neo: scene_ok %d, scene_lit %d, model index %d, fallbacks %d, additive %d\n", scene_ok, scene_lit, scene_ok ? hero.modelindex : 0, fb_on, add_ok));
			return TRUE;
		}
		// menu_neo <view> [tab] [modal]: open any screen
		v = View_ByName (argv (1));
		if (v == V_NONE)
			v = V_MAIN;
		Menu_Open (v);
		if (argv (2) != "")
			View_SetTab (v, stof (argv (2)));
		if (argv (3) == "quit")
			Modal_Open (MOD_QUIT);
		return TRUE;
	}
	return FALSE;
};
