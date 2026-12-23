// v_settings.qc -- video, audio, controls (with key binding) and the player
// page with its live preview

#define	ST_TOGGLE	0
#define	ST_SLIDER	1
#define	ST_CHOICE	2
#define	ST_BIND		3
#define	ST_INVERT	4
#define	ST_RUN		5
#define	S_MAX		48
#define	ID_ST_TAB	40
#define	ID_ST_ROW	400		// 400..447
#define	ID_ST_SLIDE	450		// sliders 450..497
#define	ID_PL_NAME	500
#define	ID_PL_TEAM	501
#define	ID_PL_TOP	510		// 510..523
#define	ID_PL_BOT	530		// 530..543
#define	ID_PL_STAGE	550

float	s_n;
float	s_tab[S_MAX];
string	s_label[S_MAX];
string	s_cvar[S_MAX];
float	s_type[S_MAX];
float	s_lo[S_MAX], s_hi[S_MAX], s_step[S_MAX];
string	s_choices[S_MAX];		// values|labels, for choices
string	s_desc[S_MAX];			// what the row does, in the menu's words
float	s_vis[S_MAX];			// visible rows of the tab, by index
float	s_visn;
float	st_tab, st_pos, st_first, st_tab_t0, st_tab_dir;
float	me_focus;
string	me_name, me_team;
float	me_editing;			// a field takes the typing

void(float tab, string label, string cv, float type, float lo, float hi, float step, string choices) S_Add =
{
	if (s_n >= S_MAX)
		return;
	s_tab[s_n] = tab;
	s_label[s_n] = label;
	s_cvar[s_n] = cv;
	s_type[s_n] = type;
	s_lo[s_n] = lo;
	s_hi[s_n] = hi;
	s_step[s_n] = step;
	s_choices[s_n] = choices;
	s_n = s_n + 1;
};

void(string d) S_Desc = { s_desc[s_n - 1] = d; };

void() Settings_Init =
{
	S_Add (0, "Field of view", "fov", ST_SLIDER, 70, 130, 5, "");
	S_Desc ("How wide you see, in degrees across. Wider shows more of the arena and makes everything smaller.");
	S_Add (0, "Screen size", "viewsize", ST_SLIDER, 30, 120, 10, "");
	S_Desc ("How much of the screen the view fills. Above 100 the status bar gives way to the view.");
	S_Add (0, "Brightness", "gamma", ST_SLIDER, 0.5, 1.5, 0.05, "");
	S_Desc ("Lifts the dark parts of the picture. Lower is brighter.");
	S_Add (0, "Brightness", "gl_gamma", ST_SLIDER, 0.5, 1.5, 0.05, "");
	S_Desc ("Lifts the dark parts of the picture. Lower is brighter.");
	S_Add (0, "Contrast", "contrast", ST_SLIDER, 0.8, 2, 0.05, "");
	S_Desc ("Scales every colour up. Higher makes the whole picture brighter.");
	S_Add (0, "Contrast", "gl_contrast", ST_SLIDER, 0.8, 2, 0.05, "");
	S_Desc ("Scales every colour up. Higher makes the whole picture brighter.");
	S_Add (0, "Vertical sync", "vid_vsync", ST_TOGGLE, 0, 1, 1, "");
	S_Desc ("Waits for the display before each frame: no tearing, a little more delay.");
	S_Add (0, "Frame rate limit", "cl_maxfps", ST_CHOICE, 0, 0, 0, "0|77|144|250|500|1000|Unlimited|77|144|250|500|1000");
	S_Desc ("The most frames drawn each second. Servers may hold movement to their own rate.");
	S_Add (0, "Reduce menu motion", "neo_reducemotion", ST_TOGGLE, 0, 1, 1, "");
	S_Desc ("Shortens this menu's transitions and stills its background.");
	S_Add (1, "Master volume", "volume", ST_SLIDER, 0, 1, 0.05, "");
	S_Desc ("The loudness of every sound in the game.");
	S_Add (1, "Music volume", "bgmvolume", ST_SLIDER, 0, 1, 0.05, "");
	S_Desc ("The loudness of the soundtrack, where the game has one.");
	S_Add (1, "Menu sounds", "neo_sounds", ST_TOGGLE, 0, 1, 1, "");
	S_Desc ("The small ticks and chimes of this menu.");
	S_Add (2, "Mouse sensitivity", "sensitivity", ST_SLIDER, 1, 20, 0.5, "");
	S_Desc ("How far the view turns for each movement of the mouse.");
	S_Add (2, "Invert mouse", "m_pitch", ST_INVERT, 0, 1, 1, "");
	S_Desc ("Moving the mouse forward looks down instead of up.");
	S_Add (2, "Always run", "cl_forwardspeed", ST_RUN, 0, 1, 1, "");
	S_Desc ("Moves at full speed without holding the run key.");
	S_Add (2, "Mouse look", "freelook", ST_TOGGLE, 0, 1, 1, "");
	S_Desc ("The mouse aims up and down as well as left and right.");
	S_Add (2, "Attack", "+attack", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Jump", "+jump", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Move forward", "+forward", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Move back", "+back", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Step left", "+moveleft", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Step right", "+moveright", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Next weapon", "impulse 10", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Swim up", "+moveup", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Swim down", "+movedown", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Turn left", "+left", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Turn right", "+right", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Run", "+speed", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Centre view", "centerview", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Show scores", "+showscores", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Chat", "messagemode", ST_BIND, 0, 0, 0, "");
	S_Add (2, "Team chat", "messagemode2", ST_BIND, 0, 0, 0, "");
};

float(float i) S_Exists =
{
	if (s_type[i] == ST_BIND)
		return TRUE;
	return checkcommand (s_cvar[i]) != 0;
};

// the settings the client has, each label once
float() S_Count =
{
	local float i, n;
	local string last;
	n = 0;
	last = "";
	for (i = 0; i < s_n; i++)
		if (S_Exists (i) && s_label[i] != last)
		{
			last = s_label[i];
			n = n + 1;
		}
	return n;
};

void() S_Visible =
{
	local float i;
	s_visn = 0;
	for (i = 0; i < s_n; i++)
	{
		if (s_tab[i] != st_tab || !S_Exists (i))
			continue;
		// a label listed twice is one setting under two cvar names: the first the client has wins
		if (s_visn)
			if (s_label[s_vis[s_visn - 1]] == s_label[i])
				continue;
		s_vis[s_visn] = i;
		s_visn = s_visn + 1;
	}
	st_pos = bound (0, st_pos, max (0, s_visn - 1));
};

void(float tab) Settings_SetTab =
{
	tab = bound (0, tab, 3);
	if (tab != st_tab)
	{
		st_tab_dir = (tab > st_tab) ? -1 : 1;
		st_tab_t0 = now;
	}
	st_tab = tab;
	st_pos = 0;
	st_first = 0;
	me_focus = 0;
	me_editing = FALSE;
	S_Visible ();
};

void() Settings_OpenPlayer =
{
	Go (V_SETTINGS, -1);
	Settings_SetTab (3);
};

void() Settings_Enter =
{
	S_Visible ();
	me_name = Keep (me_name, cvar_string ("name"));
	me_team = Keep (me_team, cvar_string ("team"));
	me_editing = FALSE;
};

// a choice's values and labels
float(string ch) Choice_Count = { return floor (tokenizebyseparator (ch, "|") / 2); };
string(string ch, float k) Choice_Value = { tokenizebyseparator (ch, "|"); return argv (k); };
string(string ch, float k) Choice_Label = { local float n; n = floor (tokenizebyseparator (ch, "|") / 2); return argv (n + k); };
float(float i) Choice_Index =
{
	local float n, k;
	local string v;
	v = cvar_string (s_cvar[i]);
	n = Choice_Count (s_choices[i]);
	for (k = 0; k < n; k++)
		if (stof (Choice_Value (s_choices[i], k)) == stof (v))
			return k;
	return -1;
};

// the keys bound to a command: up to two
float	bk0, bk1;
void(string command) Bind_Find =
{
	tokenize (findkeysforcommand (command));
	bk0 = stof (argv (0));
	bk1 = stof (argv (1));
	if (argv (0) == "")
		bk0 = -1;
	if (argv (1) == "")
		bk1 = -1;
};

void(string command) Bind_Clear =
{
	local float key, l;
	l = strlen (command);
	for (key = 0; key < 1024; key++)
		if (getkeybind (key) == command)
			setkeybind (key, "");
};

// key names as people say them
string(float k) Key_Name =
{
	local string s, r;
	s = strtoupper (keynumtostring (k));
	if (s == "MOUSE1") return "Mouse 1";
	if (s == "MOUSE2") return "Mouse 2";
	if (s == "MOUSE3") return "Mouse 3";
	if (s == "MOUSE4") return "Mouse 4";
	if (s == "MOUSE5") return "Mouse 5";
	if (s == "MWHEELUP") return "Wheel up";
	if (s == "MWHEELDOWN") return "Wheel down";
	if (s == "SPACE") return "Space";
	if (s == "ENTER") return "Enter";
	if (s == "TAB") return "Tab";
	if (s == "SHIFT") return "Shift";
	if (s == "CTRL" || s == "LCTRL") return "Ctrl";
	if (s == "RCTRL") return "R Ctrl";
	if (s == "LSHIFT") return "Shift";
	if (s == "RSHIFT") return "R Shift";
	if (s == "LALT") return "Alt";
	if (s == "RALT") return "R Alt";
	if (s == "ALT") return "Alt";
	if (s == "UPARROW") return S_UARR;
	if (s == "DOWNARROW") return S_DARR;
	if (s == "LEFTARROW") return S_LARR;
	if (s == "RIGHTARROW") return S_RARR;
	if (s == "BACKSPACE") return "Bksp";
	if (s == "SEMICOLON") return ";";
	if (substring (s, 0, 3) == "GP_")
	{
		r = substring (s, 3, -1);
		if (r == "RTRIGGER") return "Pad RT";
		if (r == "LTRIGGER") return "Pad LT";
		if (r == "RSHOULDER") return "Pad RB";
		if (r == "LSHOULDER") return "Pad LB";
		return strcat ("Pad ", r);
	}
	if (substring (s, 0, 3) == "KP_")
		return strcat ("Num ", substring (s, 3, -1));
	return s;
};
float(float i) S_Value01 =
{
	local float v;
	v = cvar (s_cvar[i]);
	return clamp01 ((v - s_lo[i]) / (s_hi[i] - s_lo[i]));
};

string(float i) S_ValueText =
{
	local float v, k;
	v = cvar (s_cvar[i]);
	if (s_type[i] == ST_SLIDER)
	{
		if (s_step[i] < 1)
		{
			if (s_hi[i] <= 1)
				return strcat (ftos (rint (v * 100)), "%");
			return sprintf ("%.2f", v);
		}
		return ftos (rint (v));
	}
	if (s_type[i] == ST_CHOICE)
	{
		k = Choice_Index (i);
		if (k < 0)
			return ftos (v);
		return Choice_Label (s_choices[i], k);
	}
	return "";
};

float(float i) S_On =
{
	if (s_type[i] == ST_INVERT)
		return cvar ("m_pitch") < 0;
	if (s_type[i] == ST_RUN)
		return cvar ("cl_forwardspeed") > 200;
	return cvar (s_cvar[i]) != 0;
};

void(float i, float dir) S_Change =
{
	local float v, n, k;
	if (s_type[i] == ST_TOGGLE)
		cvar_set (s_cvar[i], S_On (i) ? "0" : "1");
	else if (s_type[i] == ST_INVERT)
		cvar_set ("m_pitch", ftos (-cvar ("m_pitch")));
	else if (s_type[i] == ST_RUN)
	{
		if (S_On (i))
		{
			cvar_set ("cl_forwardspeed", "200");
			cvar_set ("cl_backspeed", "200");
		}
		else
		{
			cvar_set ("cl_forwardspeed", "400");
			cvar_set ("cl_backspeed", "400");
		}
	}
	else if (s_type[i] == ST_SLIDER)
	{
		v = cvar (s_cvar[i]) + dir * s_step[i];
		v = bound (s_lo[i], rint (v / s_step[i]) * s_step[i], s_hi[i]);
		cvar_set (s_cvar[i], ftos (v));
	}
	else if (s_type[i] == ST_CHOICE)
	{
		n = Choice_Count (s_choices[i]);
		k = Choice_Index (i);
		k = fmodp (k + dir, n);
		cvar_set (s_cvar[i], Choice_Value (s_choices[i], k));
	}
	Snd ("neo/toggle.wav");
};

// sliders follow the pointer while held
void(float i, float x, float w) S_Drag =
{
	local float v;
	v = clamp01 ((mx - x - 8) / (w - 16));
	v = s_lo[i] + v * (s_hi[i] - s_lo[i]);
	v = bound (s_lo[i], rint (v / s_step[i]) * s_step[i], s_hi[i]);
	if (fabs (v - cvar (s_cvar[i])) > 0.0001)
		cvar_set (s_cvar[i], ftos (v));
};

// a value of row i as its row shows it
string(float i, float v) S_Fmt =
{
	if (s_step[i] < 1)
	{
		if (s_hi[i] <= 1)
			return strcat (ftos (rint (v * 100)), "%");
		return sprintf ("%.2f", v);
	}
	return ftos (rint (v));
};

// a keycap at display size; returns its width
// the value as a jump across the pane: from the launch ring (low, off) to the
// landing cross (high, on), lit up to the spark at the value, which travels
// when the value changes; the default a tick hanging under the floor; on, a
// Bone ring round the spark where it has landed
float	st_arc_u, st_arc_for;
void(float x, float b, float w, float hgt, float v, float dv, float on) S_ValueArc =
{
	local float u, px, py, lx, ly, acc;
	if (st_arc_for != st_pos || reduce_motion)
		st_arc_u = v;
	st_arc_for = st_pos;
	st_arc_u = approach (st_arc_u, v, 0.06);
	if (fabs (st_arc_u - v) < 0.002)
		st_arc_u = v;
	D_HLine (x - 24, b, w + 48, C_WHITE, 0.07);
	lx = x;
	ly = b;
	acc = 0;
	for (u = 0; u <= 1; u = u + 0.0025)
	{
		px = x + w * u;
		py = b - hgt * 4 * u * (1 - u);
		acc = acc + sqrt ((px - lx) * (px - lx) + (py - ly) * (py - ly));
		lx = px;
		ly = py;
		if (acc < 10)
			continue;
		acc = 0;
		// clear of the ring and the cross
		if (px < x + 12 || px > x + w - 12)
			continue;
		D_Dot (px, py, 3, C_BONE, (u <= st_arc_u) ? 0.8 : 0.2);
	}
	D_RStroke (x - 7, b - 7, 14, 14, 7, 1, C_BONE, 0.6);
	if (dv >= 0)
		D_VLine (x + w * dv, b + 2, 8, C_SMOKE, 1);
	px = x + w * st_arc_u;
	py = b - hgt * 4 * st_arc_u * (1 - st_arc_u);
	// the landing cross, but never under the spark
	if ((1 - st_arc_u) * w > 14)
	{
		D_HLine (x + w - 9, b, 18, C_BONE, 0.4);
		D_VLine (x + w, b - 9, 18, C_BONE, 0.4);
	}
	else if (on)
		D_RStroke (px - 10, py - 10, 20, 20, 10, 2, C_BONE, 1);
	if (add_ok)
	{
		draw_flag = 1;
		D_Glow (px, py, 30, C_TIDE, 0.5);
		draw_flag = 0;
	}
	D_Dot (px, py, 12, C_BONE, 1);
};

// the help pane: the focused row's description, then its value drawn out
void(float x, float y, float w, float h) S_Help =
{
	local float i, n, k, vy, v, dv, cx, tw, ab, ah, lr, hl;
	local string d, df, slo, shi;
	Kicker (x + 32, y + 40, "ABOUT THIS SETTING");
	if (!s_visn)
		return;
	i = s_vis[st_pos];
	T_Draw (x + 32, y + 84, s_label[i], FAM_B, 26, C_BONE, 1, 0);
	if (s_type[i] == ST_BIND)
	{
		// stacked from the top: the text, 32 du, a rule, the value
		n = T_Wrap (x + 32, y + 124, "Enter, or a click, waits for a key or button. Backspace clears the action's keys. Escape cancels.", FAM_U, 18, C_ASH, 1, w - 64, 26, 4);
		vy = y + 124 + (n - 1) * 26 + 40;
		D_HLine (x + 32, vy, w - 64, C_WHITE, 0.07);
		vy = vy + 48;
		Bind_Find (s_cvar[i]);
		Kicker (x + 32, vy, "KEYS");
		if (bk0 < 0)
			T_Draw (x + 32, vy + 50, "Not bound", FAM_B, 22, C_ASH, 1, 0);
		else
		{
			cx = x + 32 + BigCap (x + 32, vy + 18, Key_Name (bk0));
			if (bk1 >= 0)
			{
				T_Draw (cx + 16, vy + 54, "or", FAM_U, 16, C_ASH, 0.9, 0);
				BigCap (cx + 48, vy + 18, Key_Name (bk1));
			}
		}
		T_Draw (x + 32, y + h - 40, s_cvar[i], FAM_M, 15, C_SMOKE, 1, 0);
		return;
	}
	d = s_desc[i];
	if (d == "")
		d = cvar_description (s_cvar[i]);
	if (d == "")
		d = "No description from the client.";
	n = T_Wrap (x + 32, y + 124, d, FAM_U, 18, C_ASH, 1, w - 64, 26, 5);
	vy = y + 124 + (n - 1) * 26 + 40;
	D_HLine (x + 32, vy, w - 64, C_WHITE, 0.07);
	vy = vy + 48;
	df = cvar_defstring (s_cvar[i]);
	Kicker (x + 32, vy, "VALUE");
	if (s_type[i] == ST_TOGGLE || s_type[i] == ST_INVERT || s_type[i] == ST_RUN)
	{
		// two states, the current one lit
		v = S_On (i);
		D_RRect (x + 32, vy + 18, 240, 56, 28, C_WHITE, 0.05);
		D_RStroke (x + 32, vy + 18, 240, 56, 28, 1, C_WHITE, 0.12);
		D_RRect (x + 36 + 116 * v, vy + 22, 116, 48, 24, C_BONE, 1);
		T_DrawA (x + 94, vy + 53, "OFF", FAM_B, 16, v ? C_ASH : C_INK, 1, 0.1, 1);
		T_DrawA (x + 210, vy + 53, "ON", FAM_B, 16, v ? C_INK : C_ASH, 1, 0.1, 1);
		// below, the jump it makes: it lands when on
		// its labels 48 du clear of the footer
		ab = y + h - 168;
		ah = min (160, ab - vy - 120);
		if (ah >= 64)
		{
			S_ValueArc (x + 56, ab, w - 112, ah, v, -1, v);
			// each end's label centred under its marker
			T_DrawA (x + 56, ab + 30, "OFF", FAM_M, 13, C_ASH, 0.8, 0.1, 1);
			T_DrawA (x + w - 56, ab + 30, "ON", FAM_M, 13, C_ASH, 0.8, 0.1, 1);
		}
	}
	else if (s_type[i] == ST_SLIDER)
	{
		// the range: the value large, then the range as a jump from its low end
		// to its high end, the spark at the value; a wide track where the pane
		// is too short for the jump
		T_Draw (x + 30, vy + 62, S_ValueText (i), FAM_D, 36, C_BONE, 1, 0);
		v = S_Value01 (i);
		ab = y + h - 168;
		ah = min (160, ab - vy - 100);
		if (ah >= 64)
		{
			dv = -1;
			if (df != "")
				dv = clamp01 ((stof (df) - s_lo[i]) / (s_hi[i] - s_lo[i]));
			S_ValueArc (x + 56, ab, w - 112, ah, v, dv, v >= 0.999);
			// each end's label centred under its marker, kept inside the padding
			slo = S_Fmt (i, s_lo[i]);
			shi = S_Fmt (i, s_hi[i]);
			tw = T_Width (slo, FAM_M, 13, 0);
			cx = max (x + 56, x + 32 + tw / 2);
			T_DrawA (cx, ab + 30, slo, FAM_M, 13, C_ASH, 0.8, 0, 1);
			lr = cx + tw / 2;
			tw = T_Width (shi, FAM_M, 13, 0);
			cx = min (x + w - 56, x + w - 32 - tw / 2);
			T_DrawA (cx, ab + 30, shi, FAM_M, 13, C_ASH, 0.8, 0, 1);
			hl = cx - tw / 2;
			// the default under its tick, 12 du clear of the ends' labels
			if (dv >= 0)
			{
				cx = x + 56 + (w - 112) * dv;
				k = T_Width (S_Fmt (i, stof (df)), FAM_M, 13, 0) / 2;
				if (cx - k > lr + 12)
					if (cx + k < hl - 12)
						T_DrawA (cx, ab + 30, S_Fmt (i, stof (df)), FAM_M, 13, C_SMOKE, 1, 0, 1);
			}
		}
		else
		{
			// the knob's travel inset by its radius: it never passes the column
			tw = w - 64 - 14;
			D_RRect (x + 32, vy + 98, w - 64, 6, 3, C_WHITE, 0.1);
			D_RRect (x + 32, vy + 98, 7 + max (6, tw * v), 6, 3, C_BONE, 0.85);
			D_RRect (x + 32 + tw * v, vy + 94, 14, 14, 7, C_BONE, 1);
			if (df != "")
			{
				dv = clamp01 ((stof (df) - s_lo[i]) / (s_hi[i] - s_lo[i]));
				D_VLine (x + 39 + tw * dv, vy + 112, 10, C_ASH, 0.8);
				// the default named under its tick, where it clears the ends' labels
				cx = x + 39 + tw * dv;
				k = T_Width (S_Fmt (i, stof (df)), FAM_M, 13, 0) / 2;
				if (cx - k > x + 32 + T_Width (S_Fmt (i, s_lo[i]), FAM_M, 13, 0) + 16)
					if (cx + k < x + w - 32 - T_Width (S_Fmt (i, s_hi[i]), FAM_M, 13, 0) - 16)
						T_DrawA (cx, vy + 140, S_Fmt (i, stof (df)), FAM_M, 13, C_SMOKE, 1, 0, 1);
			}
			T_Draw (x + 32, vy + 140, S_Fmt (i, s_lo[i]), FAM_M, 13, C_ASH, 0.8, 0);
			T_DrawA (x + w - 32, vy + 140, S_Fmt (i, s_hi[i]), FAM_M, 13, C_ASH, 0.8, 0, 2);
		}
	}
	else if (s_type[i] == ST_CHOICE)
	{
		// every choice, the current one marked
		n = Choice_Count (s_choices[i]);
		v = Choice_Index (i);
		for (k = 0; k < n && k < 7; k++)
		{
			if (k == v)
			{
				D_RRect (x + 24, vy + 18 + k * 36, w - 48, 32, 8, C_WHITE, 0.06);
				D_RRect (x + 36, vy + 31 + k * 36, 6, 6, 3, C_BONE, 1);
			}
			T_Draw (x + 54, vy + 40 + k * 36, Choice_Label (s_choices[i], k), FAM_U, 17, (k == v) ? C_BONE : C_ASH, (k == v) ? 1 : 0.75, 0);
		}
	}
	if (s_type[i] == ST_INVERT)
		df = (stof (df) < 0) ? "On" : "Off";
	else if (s_type[i] == ST_RUN)
		df = "On";
	else if (s_type[i] == ST_TOGGLE)
		df = stof (df) ? "On" : "Off";
	else if (s_type[i] == ST_SLIDER && df != "")
		df = S_Fmt (i, stof (df));
	else if (s_type[i] == ST_CHOICE && df != "")
	{
		n = Choice_Count (s_choices[i]);
		for (k = 0; k < n; k++)
			if (stof (Choice_Value (s_choices[i], k)) == stof (df))
			{
				df = Choice_Label (s_choices[i], k);
				break;
			}
	}
	if (df != "")
		T_Draw (x + 32, y + h - 72, strcat ("DEFAULT ", strtoupper (df)), FAM_M, 13, C_ASH, 0.8, 0.1);
	T_Draw (x + 32, y + h - 40, s_cvar[i], FAM_M, 15, C_SMOKE, 1, 0);
};

void(float x, float y, float w, float h) S_Rows =
{
	local float r, i, ry, id, foc, rows, kx, fd, ow;
	rows = floor ((h - 32) / 60);
	if (st_pos < st_first)
		st_first = st_pos;
	if (st_pos >= st_first + rows)
		st_first = st_pos - rows + 1;
	st_first = bound (0, st_first, max (0, s_visn - rows));
	ry = y + 16;
	// one more row, cut by the slab's padding and faded: there is more below
	Clip_Push (x, y, w, h - 16);
	fd = fade;
	for (r = 0; r <= rows && st_first + r < s_visn; r++)
	{
		if (r == rows)
		{
			if (y + h - 16 - ry < 24)
				break;
			fade = fd * 0.35;
		}
		i = s_vis[st_first + r];
		id = ID_ST_ROW + st_first + r;
		foc = (st_first + r == st_pos);
		RowBack (id, x + 16, ry, w - 32, 56, foc ? 2 : 0);
		T_Draw (x + 32, ry + 35, s_label[i], FAM_U, 18, C_BONE, 1, 0);
		if (s_type[i] == ST_TOGGLE || s_type[i] == ST_INVERT || s_type[i] == ST_RUN)
			Toggle (id, x + w - 32 - 44, ry + 16, S_On (i), foc);
		else if (s_type[i] == ST_SLIDER)
		{
			Hit (ID_ST_SLIDE + st_first + r, x + w - 416, ry + 8, 300, 40);
			if (press_id == ID_ST_SLIDE + st_first + r)
				S_Drag (i, x + w - 400, 280);
			Slider (ID_ST_SLIDE + st_first + r, x + w - 400, ry + 28, 280, S_Value01 (i), foc);
			T_DrawA (x + w - 32, ry + 35, S_ValueText (i), FAM_M, 15, C_BONE, 1, 0, 2);
		}
		else if (s_type[i] == ST_CHOICE)
		{
			Stepper (x + w - 32, ry, S_ValueText (i), foc);
		}
		else if (s_type[i] == ST_BIND)
		{
			Bind_Find (s_cvar[i]);
			// right-aligned on the values' edge as every other value: the last key
			// ends there, "or" and the first key 12 du apart before it
			ow = T_Width ("or", FAM_U, 15, 0);
			kx = x + w - 32;
			if (bk0 < 0)
				T_DrawA (kx, ry + 35, "Not bound", FAM_U, 15, C_ASH, 0.85, 0, 2);
			else
			{
				if (bk1 >= 0)
				{
					kx = kx - Keycap_W (Key_Name (bk1));
					Keycap (kx, ry + 37, Key_Name (bk1), "");
					kx = kx - 12 - ow;
					T_Draw (kx, ry + 36, "or", FAM_U, 15, C_ASH, 0.9, 0);
					kx = kx - 12;
				}
				Keycap (kx - Keycap_W (Key_Name (bk0)), ry + 37, Key_Name (bk0), "");
			}
		}
		ry = ry + 60;
	}
	fade = fd;
	Clip_Pop ();
	if (s_visn > 0 && s_visn <= rows)
		le_col = x + w - 400;
		List_End (x + 32, ry + 12, x + w - 32, y + h - 40);
	Scrollbar (x + w - 12, y + 24, h - 48, st_first, rows, s_visn);
};

// the player page
void(float x, float y, float w) PL_Swatches =
{
	local float k, sx, id, sel, foc, hv1, f, lab, p;
	// spread across the column, inset 5 du so the chosen ring (5 du outside
	// its swatch) ends on the column's edge
	p = (w - 42) / 13;
	for (lab = 0; lab < 2; lab++)
	{
		sel = floor (cvar (lab ? "bottomcolor" : "topcolor"));
		foc = (me_focus == 2 + lab);
		Kicker (x, y + 14, lab ? "PANTS" : "SHIRT");
		T_DrawA (x + w, y + 14, strcat (pc_name[bound (0, sel, 13)], "  ", ftos (sel)), FAM_B, 15, C_BONE, 1, 0, 2);
		sx = x + 5;
		for (k = 0; k < 14; k++)
		{
			id = (lab ? ID_PL_BOT : ID_PL_TOP) + k;
			hv1 = Hover (id, hot == id);
			Hit (id, sx - 2, y + 28, 36, 36);
			if (hv1 > 0.01)
				D_RRect (sx - 4, y + 26, 40, 40, 12, C_BONE, 0.3 * hv1);
			D_RRect (sx, y + 30, 32, 32, 9, PlayerColour (k, 1), 1);
			D_Fill (sx, y + 46, 32, 7, PlayerColour (k, 0), 1);
			D_RRect (sx, y + 46, 32, 16, 9, PlayerColour (k, 0), 1);
			D_RStroke (sx, y + 30, 32, 32, 9, 1, C_BONE, 0.2);
			f = Hover (id + 256, k == sel);
			if (f > 0.01)
				D_RStroke (sx - 5, y + 25, 42, 42, 13, 2, foc ? C_SIGNAL : C_BONE, f);
			sx = sx + p;
		}
		y = y + 104;
	}
};

void() PL_Page =
{
	local float x, y, w, cx, fy, sx, sw, slab_h, fw, k;
	// the form on its slab, the stage on its own: a 6/6 split, the form no
	// wider than its swatch rows need on a wide screen
	slab_h = H - 281 - 112;
	fw = min (ColW (6), 880);
	In (2);
	Panel (ColX (0), 281, fw, slab_h);
	x = ColX (0) + 32;
	w = fw - 64;
	y = 281 + 26;
	Kicker (x, y + 14, "NAME");
	Field (ID_PL_NAME, x, y + 26, w, 52, (me_editing && me_focus == 0) ? me_name : cvar_string ("name"), "Your name", (me_focus == 0) * (1 + me_editing));
	y = y + 104;
	Kicker (x, y + 14, "TEAM");
	Field (ID_PL_TEAM, x, y + 26, w, 52, (me_editing && me_focus == 1) ? me_team : cvar_string ("team"), "No team", (me_focus == 1) * (1 + me_editing));
	y = y + 120;
	In (3);
	D_HLine (x, y - 8, w, C_WHITE, 0.07);
	PL_Swatches (x, y + 8, w);
	// how a scoreboard shows him
	In (4);
	y = y + 8 + 208 + 24;
	Kicker (x, y + 14, "AS OTHERS SEE YOU");
	y = y + 30;
	D_RRect (x, y, w, 56, 10, C_WHITE, 0.04);
	// the one chip shape; the frags in mono at the row's end
	ColourChip (x + 16, y + 17, 14, 22, cvar ("topcolor"), cvar ("bottomcolor"));
	t_quake = TRUE;
	T_Draw (x + 44, y + 35, T_Fit (cvar_string ("name"), FAM_B, 18, 0, w * 0.45), FAM_B, 18, C_BONE, 1, 0);
	t_quake = FALSE;
	T_Draw (x + w * 0.62, y + 35, (cvar_string ("team") != "") ? strtoupper (cvar_string ("team")) : "NO TEAM", FAM_M, 13, (cvar_string ("team") != "") ? C_ASH : C_SMOKE, 1, 0.08);
	T_DrawA (x + w - 16, y + 35, "0 FRAGS", FAM_M, 13, C_ASH, 0.8, 0.08, 2);
	T_Wrap (x, y + 56 + 40, "Your colours show to everyone in a match. In team games the team may set them for you.", FAM_U, 16, C_ASH, 1, w, 23, 2);
	// the preview stage
	In (3);
	sx = ColX (0) + fw + 24;
	sw = W - MARGIN - sx;
	Panel (sx, 281, sw, slab_h);
	Kicker (sx + 32, 321, "PREVIEW");
	T_DrawA (sx + sw - 32, 321, "DRAG TO TURN", FAM_M, 13, C_SMOKE, 1, 0.1, 2);
	// the hero about 340 du tall, less where the slab is short or narrow: the
	// arc's apex 48 du under the kicker line, the ring's ticks 32 du over the
	// slab's edge (apex 470 s over the feet, ring 89 s under, 587 s wide),
	// centred in what is left
	cx = sx + sw / 2;
	k = min (0.963, min ((H - 513) / 559, (sw - 96) / 587));
	fy = 369 + 470 * k + (H - 513 - 559 * k) / 2;
	Clip_Set (sx, 281, sw, slab_h);
	Hero_Draw (cx, fy, 380 * k, cvar ("topcolor"), cvar ("bottomcolor"), fade, FALSE);
	Clip_Reset ();
	Hit (ID_PL_STAGE, sx, 340, sw, H - 340 - 112);
	In_Done ();
};

void() Settings_Draw =
{
	local float x, y, h, e;
	Header ("PREFERENCES", "SETTINGS", strcat (ftos (S_Count ()), " OPTIONS"));
	BackLink ();
	Tabs (ID_ST_TAB, "VIDEO|AUDIO|CONTROLS|PLAYER", st_tab, FALSE);
	e = reduce_motion ? 1 : ease_out ((now - st_tab_t0) / 0.3);
	ofs_x = ofs_x + 16 * st_tab_dir * (1 - e) * (!exiting);
	if (st_tab == 3)
		PL_Page ();
	else
	{
		y = 281;
		h = H - y - 112;
		In (2);
		fade = fade * e;
		Panel (ColX (0), y, ColW (8), h);
		S_Rows (ColX (0), y, ColW (8), h);
		In (3);
		fade = fade * e;
		Panel (ColX (8), y, ColW (4), h);
		S_Help (ColX (8), y, ColW (4), h);
		In_Done ();
	}
	ofs_x = ofs_x - 16 * st_tab_dir * (1 - e) * (!exiting);
	if (st_tab == 3)
	{
		if (me_editing)
			HintBar ("TYPE|Edit|ENTER|Save|ESC|Cancel");
		else
			HintBar (strcat (S_UPDN, "|Field|", S_LR, "|Colour|ENTER|Edit|TAB|Next tab|ESC|Back"));
	}
	else if (s_visn && s_type[s_vis[st_pos]] == ST_BIND)
		HintBar (strcat (S_UPDN, "|Select|ENTER|Bind|BACKSPACE|Clear|TAB|Next tab|ESC|Back"));
	else
		HintBar (strcat (S_UPDN, "|Select|", S_LR, "|Change|TAB|Next tab|ESC|Back"));
};

// binding
float	bind_row;
void() Bind_Draw =
{
	local float x, y, w;
	w = 640;
	x = (W - w) / 2;
	y = (H - 260) / 2;
	Kicker (x + 48, y + 64, "BIND");
	T_Draw (x + 46, y + 120, "PRESS A KEY", FAM_D, 40, C_BONE, 1, 0);
	T_Draw (x + 48, y + 160, strcat ("for ", s_label[bind_row], "  ", S_MDOT, "  ESC cancels"), FAM_U, 18, C_ASH, 1, 0);
	D_RRect (x + 48, y + 196, (w - 96) * (0.5 + 0.5 * sin (now * 3)), 3, 2, C_SIGNAL, 1);
};

float(float k, float c) Bind_Key =
{
	if (k == K_ESCAPE)
	{
		Modal_Close ();
		return TRUE;
	}
	if (!k)
		return TRUE;
	Bind_Find (s_cvar[bind_row]);
	if (bk1 >= 0)
		Bind_Clear (s_cvar[bind_row]);
	setkeybind (k, s_cvar[bind_row]);
	Snd ("neo/select.wav");
	Modal_Close ();
	return TRUE;
};

void(float i) S_Activate =
{
	if (s_type[i] == ST_BIND)
	{
		bind_row = i;
		Modal_Open (MOD_BIND);
	}
	else
		S_Change (i, 1);
};

void() PL_Commit =
{
	if (me_focus == 0 && me_name != "")
		localcmd (sprintf ("name \"%s\"\n", strreplace ("\"", "", me_name)));
	else if (me_focus == 1)
		localcmd (sprintf ("team \"%s\"\n", strreplace ("\"", "", me_team)));
	me_editing = FALSE;
};

void(string which, float c) PL_SetColour =
{
	c = fmodp (c, 14);
	if (which == "topcolor")
		localcmd (sprintf ("color %d %d\n", c, cvar ("bottomcolor")));
	else
		localcmd (sprintf ("color %d %d\n", cvar ("topcolor"), c));
	cvar_set (which, ftos (c));
	Snd ("neo/tick.wav");
};

float(float k, float c) Settings_Key =
{
	local float i;
	if (st_tab == 3 && me_editing)
	{
		if (k == K_ESCAPE)
			me_editing = FALSE;
		else if (k == K_ENTER || k == K_KP_ENTER || k == K_TAB)
			PL_Commit ();
		else if (k == K_BACKSPACE)
		{
			if (me_focus == 0)
				me_name = Keep (me_name, Edit_Back (me_name));
			else
				me_team = Keep (me_team, Edit_Back (me_team));
		}
		else if (c >= 32 && c != 127 && c != '"')
		{
			if (me_focus == 0)
				me_name = Keep (me_name, Edit_Char (me_name, c, 31));
			else
				me_team = Keep (me_team, Edit_Char (me_team, c, 15));
		}
		return TRUE;
	}
	if (k == K_TAB)
	{
		Settings_SetTab (fmodp (st_tab + (key_shift ? -1 : 1), 4));
		Snd ("neo/tick.wav");
		return TRUE;
	}
	if (st_tab == 3)
	{
		if (k == K_UPARROW)
			me_focus = max (0, me_focus - 1);
		else if (k == K_DOWNARROW)
			me_focus = min (3, me_focus + 1);
		else if ((k == K_LEFTARROW || k == K_RIGHTARROW) && me_focus >= 2)
			PL_SetColour ((me_focus == 2) ? "topcolor" : "bottomcolor", cvar ((me_focus == 2) ? "topcolor" : "bottomcolor") + ((k == K_LEFTARROW) ? -1 : 1));
		else if ((k == K_ENTER || k == K_KP_ENTER) && me_focus < 2)
		{
			me_editing = TRUE;
			me_name = Keep (me_name, cvar_string ("name"));
			me_team = Keep (me_team, cvar_string ("team"));
			caret_t = now;
		}
		else
			return FALSE;
		return TRUE;
	}
	if (!s_visn)
		return FALSE;
	i = s_vis[st_pos];
	if (k == K_UPARROW || k == K_MWHEELUP)
		st_pos = max (0, st_pos - 1);
	else if (k == K_DOWNARROW || k == K_MWHEELDOWN)
		st_pos = min (s_visn - 1, st_pos + 1);
	else if (k == K_HOME)
		st_pos = 0;
	else if (k == K_END)
		st_pos = s_visn - 1;
	else if (k == K_LEFTARROW && s_type[i] != ST_BIND)
		S_Change (i, -1);
	else if (k == K_RIGHTARROW && s_type[i] != ST_BIND)
		S_Change (i, 1);
	else if (k == K_ENTER || k == K_KP_ENTER)
		S_Activate (i);
	else if ((k == K_BACKSPACE || k == K_DEL) && s_type[i] == ST_BIND)
	{
		Bind_Clear (s_cvar[i]);
		Snd ("neo/back.wav");
	}
	else
		return FALSE;
	return TRUE;
};

void(float id) Settings_Click =
{
	local float r;
	if (id >= ID_ST_TAB && id < ID_ST_TAB + 4)
		Settings_SetTab (id - ID_ST_TAB);
	else if (id >= ID_ST_SLIDE && id < ID_ST_SLIDE + S_MAX)
		st_pos = id - ID_ST_SLIDE;
	else if (id >= ID_ST_ROW && id < ID_ST_ROW + S_MAX)
	{
		r = id - ID_ST_ROW;
		st_pos = r;
		if (s_type[s_vis[r]] != ST_SLIDER)
			S_Activate (s_vis[r]);
	}
	else if (id == ID_PL_NAME || id == ID_PL_TEAM)
	{
		if (me_editing)
			PL_Commit ();
		me_focus = id - ID_PL_NAME;
		me_editing = TRUE;
		me_name = Keep (me_name, cvar_string ("name"));
		me_team = Keep (me_team, cvar_string ("team"));
		caret_t = now;
	}
	else if (id >= ID_PL_TOP && id < ID_PL_TOP + 14)
	{
		me_focus = 2;
		PL_SetColour ("topcolor", id - ID_PL_TOP);
	}
	else if (id >= ID_PL_BOT && id < ID_PL_BOT + 14)
	{
		me_focus = 3;
		PL_SetColour ("bottomcolor", id - ID_PL_BOT);
	}
	else if (id == ID_PL_STAGE)
	{
		hero_dragging = TRUE;
		hero_drag_x = mx;
		hero_spin = 0;
	}
};

void(float id) Settings_Release = { };

void() Settings_Hover =
{
	if (mouse_moved && hot >= ID_ST_ROW && hot < ID_ST_ROW + S_MAX && press_id == 0)
		st_pos = hot - ID_ST_ROW;
};
