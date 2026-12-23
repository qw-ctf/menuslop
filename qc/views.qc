// views.qc -- dispatch to the views, and the modal layer (quit, add server,
// key binding)

void() Play_Draw;			float(float k, float c) Play_Key;		void(float id) Play_Click;		void() Play_Enter;
void() Servers_Draw;		float(float k, float c) Servers_Key;	void(float id) Servers_Click;	void() Servers_Enter;
void() Demos_Draw;			float(float k, float c) Demos_Key;		void(float id) Demos_Click;		void() Demos_Enter;
void() Hub_Draw;			float(float k, float c) Hub_Key;		void(float id) Hub_Click;		void() Hub_Enter;
void() Settings_Draw;		float(float k, float c) Settings_Key;	void(float id) Settings_Click;	void() Settings_Enter;
void(float id) Settings_Release;
void() Settings_Hover;
void() Servers_Hover;
void() Demos_Hover;
void() Hub_Hover;
void() Play_Hover;
void() About_Draw;
void(float tab) Settings_SetTab;
void(float tab) Servers_SetTab;
void() Servers_AddServer;
float(float k, float c) Bind_Key;
void() Bind_Draw;
void() Servers_Init;
void() Hub_Init;
void() Settings_Init;

void() Views_Init =
{
	Servers_Init ();
	Hub_Init ();
	Settings_Init ();
	Demos_Newest ();
};

void(float v) View_Draw =
{
	switch (v)
	{
	case V_MAIN:		Main_Draw (); break;
	case V_PLAY:		Play_Draw (); break;
	case V_SERVERS:		Servers_Draw (); break;
	case V_DEMOS:		Demos_Draw (); break;
	case V_HUB:			Hub_Draw (); break;
	case V_SETTINGS:	Settings_Draw (); break;
	case V_ABOUT:		About_Draw (); break;
	}
};

float(float v, float k, float c) View_Key =
{
	switch (v)
	{
	case V_MAIN:		Main_Key (k, c); return (k != K_ESCAPE && k != K_MOUSE2);
	case V_PLAY:		return Play_Key (k, c);
	case V_SERVERS:		return Servers_Key (k, c);
	case V_DEMOS:		return Demos_Key (k, c);
	case V_HUB:			return Hub_Key (k, c);
	case V_SETTINGS:	return Settings_Key (k, c);
	}
	return FALSE;
};

void(float v, float id) View_Click =
{
	if (id == ID_BACK)
	{
		Go (V_MAIN, 1);
		return;
	}
	switch (v)
	{
	case V_MAIN:		Main_Click (id); break;
	case V_PLAY:		Play_Click (id); break;
	case V_SERVERS:		Servers_Click (id); break;
	case V_DEMOS:		Demos_Click (id); break;
	case V_HUB:			Hub_Click (id); break;
	case V_SETTINGS:	Settings_Click (id); break;
	}
};

void(float v) View_Hover =
{
	switch (v)
	{
	case V_MAIN:		Main_Hover (); break;
	case V_PLAY:		Play_Hover (); break;
	case V_SERVERS:		Servers_Hover (); break;
	case V_DEMOS:		Demos_Hover (); break;
	case V_HUB:			Hub_Hover (); break;
	case V_SETTINGS:	Settings_Hover (); break;
	}
};

void(float v, float id) View_Release =
{
	if (v == V_SETTINGS)
		Settings_Release (id);
	if (hero_dragging)
		hero_dragging = FALSE;
};

void(float v) View_Enter =
{
	switch (v)
	{
	case V_MAIN:		Demos_Newest (); break;
	case V_PLAY:		Play_Enter (); break;
	case V_SERVERS:		Servers_Enter (); break;
	case V_DEMOS:		Demos_Enter (); break;
	case V_HUB:			Hub_Enter (); break;
	case V_SETTINGS:	Settings_Enter (); break;
	}
};

void(float tab) Play_SetTab;
void() Slots_Scan;

void(float v, float tab) View_SetTab =
{
	if (v == V_SETTINGS)
		Settings_SetTab (tab);
	else if (v == V_SERVERS)
		Servers_SetTab (tab);
	else if (v == V_PLAY)
	{
		Play_SetTab (bound (0, tab, 2));
		Slots_Scan ();
	}
};

// the back affordance of every sub-view
void() BackLink =
{
	local float hv1, tw;
	hv1 = Hover (ID_BACK, hot == ID_BACK);
	In (0);
	tw = T_Width ("MAIN", FAM_B, 15, 0.1);
	// on the kicker's baseline
	Hit (ID_BACK, W - MARGIN - tw - 44, 106, tw + 48, 36);
	D_Icon (IC_ARROW_L, W - MARGIN - tw - 32 - 4 * hv1, 112, 20, vlerp (C_ASH, C_BONE, hv1), 1);
	T_DrawA (W - MARGIN, 128, "MAIN", FAM_B, 15, vlerp (C_ASH, C_BONE, hv1), 1, 0.1, 2);
	In_Done ();
};

// ---------------------------------------------------------------- modal

#define	ID_M_A		600
#define	ID_M_B		601
#define	ID_M_FIELD	602
float	modal_focus;
string	modal_text;

void(float m) Modal_Open =
{
	modal = m;
	modal_t0 = now;
	modal_closing = FALSE;
	modal_focus = (m == MOD_QUIT) ? 1 : 0;
	modal_text = Keep (modal_text, "");
	caret_t = now;
	Snd ("neo/select.wav");
};

float	modal_was;
void() Modal_Close =
{
	modal_was = modal;
	modal = MOD_NONE;
	modal_closing = TRUE;
	modal_t0 = now;
};

void() Modal_Draw =
{
	local float e, x, y, w, h, m, hx;
	m = modal;
	if (modal_closing)
	{
		e = 1 - ease_in ((now - modal_t0) / 0.16);
		if (e <= 0)
		{
			modal_closing = FALSE;
			return;
		}
		m = modal_was;
	}
	else
		e = ease_out ((now - modal_t0) / 0.26);
	if (reduce_motion)
		e = modal_closing ? 0 : 1;
	fade = 1;
	Fill_V ('0 0 0', [vw, vh, 0], C_VOID, 0.95 * e);
	w = 640;
	h = (m == MOD_BIND) ? 260 : ((m == MOD_QUIT) ? 314 : 280);
	x = (W - w) / 2;
	y = (H - h) / 2;
	fade = e;
	ofs_y = 12 * (1 - e);
	if (ofs_y * du < 0.5)
		ofs_y = 0;
	D_Shadow (x, y, w, h, 64, 0.7);
	D_RRect (x, y, w, h, 18, '0.086 0.075 0.133', 0.98);
	D_RStroke (x, y, w, h, 18, 1, C_WHITE, 0.12);
	D_HLineSoft (x + 32, y + 1, w - 64, C_BONE, 0.15);
	if (m == MOD_QUIT)
	{
		// kicker to title 16 du, title to line 20 du, the buttons 40 du under;
		// one hop from the kicker, 160 du on, rising 56 du (EASY's shape)
		Kicker (x + 48, y + 90, "QUIT");
		hx = x + 48 + T_Width ("QUIT", FAM_M, 13, 0.12) + 20;
		Skill_Arc (hx, y + 85, 160, 56, C_BONE, 0.3, 1);
		T_Draw (x + 46, y + 137, "LEAVE THE ARENA?", FAM_D, 40, C_BONE, 1, 0);
		T_Draw (x + 48, y + 170, in_game ? "You will be disconnected from the match." : "The game will close.", FAM_U, 18, C_ASH, 1, 0);
		Button2 (ID_M_A, x + 48, y + h - 100, 260, 52, "QUIT", IC_POWER, TRUE, modal_focus == 0, C_EMBER);
		Button2 (ID_M_B, x + w - 48 - 260, y + h - 100, 260, 52, "STAY", -1, TRUE, modal_focus == 1, C_BONE);
	}
	else if (m == MOD_ADDSRV)
	{
		Kicker (x + 48, y + 64, "SERVERS");
		T_Draw (x + 46, y + 112, "ADD A SERVER", FAM_D, 32, C_BONE, 1, 0);
		Field (ID_M_FIELD, x + 48, y + 140, w - 96, 52, modal_text, "host:port", 2);
		Button (ID_M_A, x + 48, y + h - 84, 260, 52, "ADD", IC_PLUS, modal_text != "", modal_focus == 0 && modal_text != "");
		Button2 (ID_M_B, x + w - 48 - 200, y + h - 84, 200, 52, "CANCEL", -1, TRUE, FALSE, C_BONE);
	}
	else if (m == MOD_BIND)
		Bind_Draw ();
	ofs_y = 0;
	fade = 1;
};

float(float k, float c) Modal_Key =
{
	if (modal == MOD_BIND)
		return Bind_Key (k, c);
	if (modal == MOD_QUIT)
	{
		if (k == K_ESCAPE || c == 'n' || c == 'N')
			Modal_Close ();
		else if (c == 'y' || c == 'Y')
			localcmd ("quit\n");
		else if (k == K_LEFTARROW || k == K_RIGHTARROW || k == K_TAB)
			modal_focus = 1 - modal_focus;
		else if (k == K_ENTER || k == K_KP_ENTER)
		{
			if (modal_focus == 0)
				localcmd ("quit\n");
			else
				Modal_Close ();
		}
		return TRUE;
	}
	if (modal == MOD_ADDSRV)
	{
		if (k == K_ESCAPE)
			Modal_Close ();
		else if (k == K_ENTER || k == K_KP_ENTER)
		{
			if (modal_text != "")
			{
				Servers_AddServer ();
				Modal_Close ();
			}
		}
		else if (k == K_BACKSPACE)
			modal_text = Keep (modal_text, Edit_Back (modal_text));
		else if (c >= 32 && c < 127 && c != ' ')
			modal_text = Keep (modal_text, Edit_Char (modal_text, c, 63));
		return TRUE;
	}
	return TRUE;
};

void(float id) Modal_Click =
{
	if (modal == MOD_QUIT)
	{
		if (id == ID_M_A)
			localcmd ("quit\n");
		else if (id == ID_M_B || !id)
			Modal_Close ();
	}
	else if (modal == MOD_ADDSRV)
	{
		if (id == ID_M_A && modal_text != "")
		{
			Servers_AddServer ();
			Modal_Close ();
		}
		else if (id == ID_M_B)
			Modal_Close ();
	}
};

// ---------------------------------------------------------------- about

// the left slab's sections, a kicker over Small text each; returns the last
// baseline. a = 0 measures only
float(float x, float ty, string kick, string body, float a) About_Sec =
{
	local float n;
	if (a > 0)
		Kicker (x, ty, kick);
	n = T_Wrap (x, ty + 36, body, FAM_U, 15, C_ASH, a, ColW (6) - 64, 22, 3);
	return ty + 36 + 22 * (n - 1);
};

// a large key named under it; returns its width
float(float x, float y, string k, string name) About_Key =
{
	local float w;
	w = BigCap (x, y, k);
	T_DrawA (x + w / 2, y + 82, name, FAM_U, 15, C_ASH, 1, 0, 1);
	return w;
};

float(string k) BigCap_W = { return max (56, T_Width (k, FAM_B, 22, 0.04) + 36); };

float(float x, float y, float a) About_Left =
{
	local float ty, kx, fits;
	ty = About_Sec (x + 32, y + 40, "THE MENU", "NEO is a menu for QuakeWorld clients written in QuakeC. Every picture in it is drawn by its own scripts; nothing is taken from the game's art.", a);
	ty = About_Sec (x + 32, ty + 38, "MOTIF", "The jump arc: the parabola of a rocket jump, drawn as the mark, the focus marker and the traces over the arena plan.", a);
	// the keys drawn: the arrows as a cluster, then Enter, Escape and Tab,
	// each named under it
	ty = ty + 38;
	// the mouse note on the keycaps' row, centred on them, 32 du after TAB;
	// under the keys where the slab is too narrow
	kx = x + 32 + 216 + BigCap_W ("ENTER") + 16 + BigCap_W ("ESC") + 16 + BigCap_W ("TAB") + 32;
	fits = (kx + T_Width ("The mouse works everywhere.", FAM_U, 15, 0) <= x + ColW (6) - 32);
	if (a > 0)
	{
		if (fits)
			T_Draw (kx, ty + 117, "The mouse works everywhere.", FAM_U, 15, C_ASH, 1, 0);
		else
			T_Draw (x + 32, ty + 206, "The mouse works everywhere.", FAM_U, 15, C_ASH, 1, 0);
		Kicker (x + 32, ty, "KEYS");
		x = x + 32;
		BigCap (x + 64, ty + 20, S_UARR);
		BigCap (x, ty + 84, S_LARR);
		BigCap (x + 64, ty + 84, S_DARR);
		BigCap (x + 128, ty + 84, S_RARR);
		T_DrawA (x + 92, ty + 166, "Move", FAM_U, 15, C_ASH, 1, 0, 1);
		x = x + 216;
		x = x + About_Key (x, ty + 84, "ENTER", "Select") + 16;
		x = x + About_Key (x, ty + 84, "ESC", "Back") + 16;
		About_Key (x, ty + 84, "TAB", "Tabs");
	}
	return fits ? ty + 166 : ty + 206;
};

// the typefaces and their licences, each licence's name on its own line, never
// broken; the note after a hairline. Returns the last baseline
float(float x, float y, float a) About_Faces =
{
	local float ty, n;
	if (a > 0)
		Kicker (x + 32, y + 40, "TYPEFACES");
	ty = y + 96;
	T_Draw (x + 32, ty, "NEOARC DISPLAY", FAM_D, 26, C_BONE, a, 0);
	n = T_Wrap (x + 32, ty + 30, "A 12-degree forward cut of Unbounded, copyright 2022 The Unbounded Project Authors.", FAM_U, 15, C_ASH, a, ColW (6) - 64, 22, 2);
	ty = ty + 30 + 22 * n;
	T_Draw (x + 32, ty, "SIL Open Font License 1.1", FAM_U, 15, C_ASH, a, 0);
	ty = ty + 46;
	T_Draw (x + 32, ty, "Manrope", FAM_B, 26, C_BONE, a, 0);
	n = T_Wrap (x + 32, ty + 30, "Copyright 2018 The Manrope Project Authors.", FAM_U, 15, C_ASH, a, ColW (6) - 64, 22, 2);
	ty = ty + 30 + 22 * n;
	T_Draw (x + 32, ty, "SIL Open Font License 1.1", FAM_U, 15, C_ASH, a, 0);
	ty = ty + 46;
	T_Draw (x + 32, ty, "JetBrains Mono", FAM_M, 24, C_BONE, a, 0);
	n = T_Wrap (x + 32, ty + 30, "Copyright 2020 The JetBrains Mono Project Authors.", FAM_U, 15, C_ASH, a, ColW (6) - 64, 22, 2);
	ty = ty + 30 + 22 * n;
	T_Draw (x + 32, ty, "SIL Open Font License 1.1", FAM_U, 15, C_ASH, a, 0);
	if (a > 0)
		D_HLine (x + 32, ty + 28, ColW (6) - 64, C_WHITE, 0.07);
	ty = ty + 63;
	T_Draw (x + 32, ty, "The licences are in fonts/ next to the menu's sources.", FAM_U, 15, C_ASH, 0.9 * a, 0);
	return ty;
};

void() About_Draw =
{
	local float x, y, ah, aw, hh, n, hw, lit, k, lx, ty, ly, hl;
	Header ("NEO", "ABOUT", strcat ("VERSION ", NEO_VERSION));
	BackLink ();
	x = MARGIN;
	y = 281;
	// both slabs stacked by content with one rhythm (Small 15/22, 24 du between
	// entries); measured first, so the slabs are as tall as the taller needs
	// and the arc's slab takes the rest
	ly = About_Left (x, y, 0);
	ty = About_Faces (ColX (6), y, 0);
	hl = max (max (ly, ty) + 4 + 32 - y, 300);
	hl = min (hl, H - 112 - y - 24 - 190);
	In (2);
	Panel (x, y, ColW (6), hl);
	About_Left (x, y, 1);
	In (3);
	Panel (ColX (6), y, ColW (6), hl);
	About_Faces (ColX (6), y, 1);
	// the motif, drawn out: launch, apex, landing
	In (4);
	y = y + hl + 24;
	x = MARGIN;
	// down to the bottom margin, the arc as tall as the slab allows
	ah = H - 112 - y;
	Panel (x, y, W - 2 * MARGIN, ah);
	Kicker (x + 32, y + 40, "THE ARC");
	T_Wrap (x + 32, y + 80, "One shape for the whole menu, from the first screen to the last.", FAM_U, 16, C_ASH, 1, 300, 23, 3);
	// hop after hop in the main arc's proportions, the middle one lit, from 48 du
	// after the text to the content edge
	aw = W - 2 * MARGIN - 378;
	hh = ah - 144;
	// a hop at least as wide as its end labels as drawn and 32 du between them
	n = max (1, floor (aw / max (hh * 1.6, (T_Width ("LAUNCH", FAM_M, 12, 0.12) + T_Width ("LANDING", FAM_M, 12, 0.12)) / 2 + 32 + 24)));
	// an odd count, so one hop is the middle
	if (fmodp (n, 2) == 0)
		n = n - 1;
	hw = aw / n;
	lit = floor (n / 2);
	// separate jumps: 24 du between one's landing and the next one's launch;
	// the lit one's fall dotted at half its strength
	for (k = 0; k < n; k++)
		Skill_Arc (x + 370 + k * hw, y + ah - 64, hw - 24, hh, C_BONE, (k == lit) ? 0.9 : 0.3, (k == lit) ? 1 : 0);
	lx = x + 370 + lit * hw;
	T_DrawA (lx, y + ah - 32, "LAUNCH", FAM_M, 12, C_ASH, 0.85, 0.12, 1);
	T_DrawA (lx + hw / 2 - 12, y + 64, "APEX", FAM_M, 12, C_ASH, 0.85, 0.12, 1);
	D_RRect (lx + hw / 2 - 16, y + 76, 8, 8, 4, C_BONE, 0.9);
	T_DrawA (lx + hw - 24, y + ah - 32, "LANDING", FAM_M, 12, C_ASH, 0.85, 0.12, 1);
	In_Done ();
	HintBar ("ESC|Back");
};
