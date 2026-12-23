// v_play.qc -- single player: a new game at a skill, loading, saving

#define	ID_PL_TAB	40
#define	ID_SKILL	100		// 100..103
#define	ID_SLOT		120		// 120..131
#define	ID_PLAY_GO	60
#define	ID_PLAY_NEWTAB	61
#define	SLOTS		12

float	play_tab, play_skill, play_slot, play_t0, play_dir;
string	slot_text[SLOTS];
float	slot_used[SLOTS];
string	skill_name[4] = {"EASY", "NORMAL", "HARD", "NIGHTMARE"};
string	skill_desc[4] = {"Fewer, slower enemies to learn on.", "The game as its makers meant it.", "More enemies, and they hit harder.", "Enemies are faster and relentless."};

void() Slots_Scan =
{
	local float i, f;
	local string s;
	for (i = 0; i < SLOTS; i++)
	{
		slot_used[i] = FALSE;
		slot_text[i] = Keep (slot_text[i], "");
		f = fopen (strcat ("save/s", ftos (i), ".sav"), FILE_READ);
		if (f < 0)
			continue;
		fgets (f);
		s = fgets (f);
		fclose (f);
		slot_used[i] = TRUE;
		slot_text[i] = Keep (slot_text[i], strreplace ("_", " ", s));
	}
};

float() Can_Save = { return isserver () && clientstate () == 2; };

void() Play_Enter =
{
	Slots_Scan ();
	play_skill = bound (0, cvar ("skill"), 3);
};

void(float tab) Play_SetTab =
{
	if (tab != play_tab)
	{
		play_dir = (tab > play_tab) ? -1 : 1;
		play_t0 = now;
	}
	play_tab = tab;
	play_slot = 0;
};

void() Play_New =
{
	if (isserver ())
		localcmd ("disconnect\n");
	localcmd (sprintf ("maxclients 1\nteamplay 0\ndeathmatch 0\ncoop 0\nskill %d\nmap start\n", play_skill));
	Menu_Close ();
};

void() Play_Slot =
{
	if (play_tab == 1)
	{
		if (!slot_used[play_slot])
			return;
		localcmd (sprintf ("load s%d\n", play_slot));
		Menu_Close ();
	}
	else if (play_tab == 2)
	{
		if (!Can_Save ())
			return;
		localcmd (sprintf ("save s%d\n", play_slot));
		Toast (strcat ("Saved to slot ", ftos (play_slot + 1)), IC_CHECK);
		Slots_Scan ();
	}
};

// the LOAD tab with no saves, or the SAVE tab with no game
float() Play_Nothing =
{
	local float i, n;
	if (play_tab == 2)
		return !Can_Save ();
	if (play_tab != 1)
		return FALSE;
	n = 0;
	for (i = 0; i < SLOTS; i++)
		n = n + (slot_used[i] != 0);
	return !n;
};

void() Play_Draw =
{
	local float k, x, y, w, h, hv1, foc, e, i, j, col, row, cw, chh, gap, tsz;
	Header ("CAMPAIGN", "PLAY", "SINGLE PLAYER");
	BackLink ();
	Tabs (ID_PL_TAB, "NEW GAME|LOAD|SAVE", play_tab, FALSE);
	e = reduce_motion ? 1 : ease_out ((now - play_t0) / 0.3);
	ofs_x = ofs_x + 16 * play_dir * (1 - e) * (!exiting);
	y = 281;
	if (play_tab == 0)
	{
		gap = 24;
		w = (W - 2 * MARGIN - 3 * gap) / 4;
		// the cards fill the page down to the START row
		h = H - 112 - y - 96;
		// one title size for all four: the largest step at which every name,
		// with the shear's overhang, fits the card's inner width
		j = 0;
		for (k = 0; k < 4; k++)
			j = max (j, (T_Width (skill_name[k], FAM_D, 40, 0) + 0.25 * 40) / 40);
		tsz = 24;
		if (j * 40 <= w - 64)
			tsz = 40;
		else if (j * 34 <= w - 64)
			tsz = 34;
		else if (j * 30 <= w - 64)
			tsz = 30;
		// one copy size too: 18, or 15 when a line would wrap at 18
		col = 18;
		for (k = 0; k < 4; k++)
			if (T_Width (skill_desc[k], FAM_U, 18, 0) > w - 64)
				col = 15;
		// a card no taller than its copy, 64 du and its widest family need: on a
		// narrow screen the spare height goes under START, the cards keep y 281
		j = 1;
		for (k = 0; k < 4; k++)
			j = max (j, T_Wrap (0, 0, skill_desc[k], FAM_U, col, C_ASH, 0, w - 64, 26, 2));
		k = 182 + (j - 1) * 26 + 64 + (w - 64) * 0.85 + 56;
		if (h > k)
			h = k;
		for (k = 0; k < 4; k++)
		{
			In (2 + k);
			fade = fade * e;
			x = MARGIN + k * (w + gap);
			foc = (play_skill == k);
			hv1 = Hover (ID_SKILL + k, hot == ID_SKILL + k);
			Hit (ID_SKILL + k, x, y, w, h);
			Panel (x, y, w, h);
			D_RRect (x, y, w, h, 14, C_WHITE, 0.03 * hv1);
			if (foc)
				D_RStroke (x, y, w, h, 14, 2, C_SIGNAL, 1);
			else if (hv1 > 0.01)
				D_RStroke (x, y, w, h, 14, 1, C_BONE, 0.3 * hv1);
			Kicker (x + 32, y + 44, strcat ("SKILL ", ftos (k)));
			T_Draw (x + 30, y + 108, skill_name[k], FAM_D, tsz, C_BONE, 1, 0);
			for (i = 0; i < 4; i++)
				D_RRect (x + 32 + i * 30, y + 134, 24, 6, 3, (i <= k) ? ((i == 3) ? C_EMBER : C_BONE) : C_WHITE, (i <= k) ? 0.9 : 0.12);
			i = T_Wrap (x + 32, y + 182, skill_desc[k], FAM_U, col, C_ASH, 1, w - 64, 26, 2);
			// the four jumps, this one lit, each a fixed shape (height 0.34 to
			// 0.85 of the run): the run fits the tallest 64 under the text and the
			// card's width, centred; spare width is margin
			i = max (60, h - 56 - (182 + (i - 1) * 26 + 64));
			cw = min (w - 64, i / 0.85);
			D_HLine (x + 24, y + h - 56, w - 48, C_WHITE, 0.08);
			for (j = 0; j < 4; j++)
				if (j != k)
					Skill_Arc (x + (w - cw) / 2, y + h - 56, cw, cw * 0.85 * (0.4 + 0.6 * j / 3), C_BONE, 0.14, -1);
			Skill_Arc (x + (w - cw) / 2, y + h - 56, cw, cw * 0.85 * (0.4 + 0.6 * k / 3), C_BONE, foc ? 1 : 0.55 + 0.3 * hv1, foc ? 2 : 1);
			// the jump's measure beside its apex
			T_Draw (x + w / 2 + 16, y + h - 56 - cw * 0.85 * (0.4 + 0.6 * k / 3) - 4, sprintf ("APEX %.2f", 0.85 * (0.4 + 0.6 * k / 3)), FAM_M, 13, C_SMOKE, 1, 0.1);
		}
		In (6);
		fade = fade * e;
		Button (ID_PLAY_GO, W - MARGIN - 320, y + h + 44, 320, 52, "START", IC_ARROW_R, TRUE, FALSE);
		T_Draw (MARGIN, y + h + 76, strcat ("Starts at ", skill_name[play_skill], ". A running game will end."), FAM_U, 16, C_ASH, 1, 0);
		In_Done ();
	}
	else
	{
		gap = 24;
		cw = (W - 2 * MARGIN - 3 * gap) / 4;
		k = 0;
		for (i = 0; i < SLOTS; i++)
			k = k + (slot_used[i] != 0);
		if ((play_tab == 2 && !Can_Save ()) || (play_tab == 1 && !k))
		{
			// nothing to pick: one slab that says why and offers the way on
			In (2);
			fade = fade * e;
			h = H - 112 - y;
			Panel (MARGIN, y, W - 2 * MARGIN, h);
			x = W / 2;
			// the arc group (k - 194 to k + 170) centred, lifted 12 du
			k = y + h / 2 - 4;
			// the arc around the message, from the button row over the icon
			// wide enough that the copy clears its beads by 48 du
			D_HLine (x - 500, k + 164, 1000, C_WHITE, 0.05);
			Skill_Arc (x - 480, k + 164, 960, 358, C_BONE, 0.3, 0);
			D_RStroke (x - 486, k + 158, 12, 12, 6, 1, C_BONE, 0.35);
			D_HLine (x + 474, k + 164, 12, C_BONE, 0.35);
			D_VLine (x + 480, k + 158, 12, C_BONE, 0.35);
			D_RStroke (x - 32, k - 112, 64, 64, 32, 1.5, C_BONE, 0.35);
			D_Icon ((play_tab == 1) ? IC_INFO : IC_PLUS, x - 14, k - 94, 28, C_BONE, 0.9);
			T_DrawA (x, k, (play_tab == 1) ? "NO SAVED GAMES" : "NO GAME TO SAVE", FAM_D, 32, C_BONE, 1, 0, 1);
			T_DrawA (x, k + 40, (play_tab == 1) ? "Saves appear here. Save from the SAVE tab during a single player game." : "Saving needs a single player game in progress.", FAM_U, 18, C_ASH, 1, 0, 1);
			Button2 (ID_PLAY_NEWTAB, x - 140, k + 80, 280, 52, "NEW GAME", IC_ARROW_R, TRUE, TRUE, C_BONE);
			In_Done ();
			ofs_x = ofs_x - 16 * play_dir * (1 - e) * (!exiting);
			HintBar ("ENTER|New game|TAB|Next tab|ESC|Back");
			return;
		}
		// four by three, filling the page
		chh = (H - 112 - y - 2 * gap) / 3;
		for (i = 0; i < SLOTS; i++)
		{
			In (2 + i * 0.4);
			fade = fade * e;
			col = fmodp (i, 4);
			row = floor (i / 4);
			x = MARGIN + col * (cw + gap);
			k = y + row * (chh + gap);
			foc = (play_slot == i);
			hv1 = Hover (ID_SLOT + i, hot == ID_SLOT + i);
			Hit (ID_SLOT + i, x, k, cw, chh);
			Panel (x, k, cw, chh);
			D_RRect (x, k, cw, chh, 14, C_WHITE, 0.035 * hv1);
			if (foc)
				D_RStroke (x, k, cw, chh, 14, 2, C_SIGNAL, 1);
			else if (hv1 > 0.01)
				D_RStroke (x, k, cw, chh, 14, 1, C_BONE, 0.3 * hv1);
			T_Draw (x + 28, k + 64, (i < 9) ? strcat ("0", ftos (i + 1)) : ftos (i + 1), FAM_D, 40, slot_used[i] ? C_BONE : C_ASH, slot_used[i] ? 1 : 0.55, 0);
			if (slot_used[i])
				T_Wrap (x + 28, k + 104, slot_text[i], FAM_U, 16, C_ASH, 1, cw - 56, 22, 3);
			else if (play_tab == 2 && Can_Save ())
			{
				D_Icon (IC_PLUS, x + 26, k + 89, 18, C_ASH, 0.8);
				T_Draw (x + 50, k + 104, "Save here", FAM_U, 16, C_ASH, 0.9, 0);
			}
			else
				T_Draw (x + 28, k + 104, "Empty", FAM_U, 16, C_ASH, 0.7, 0);
		}
		In_Done ();
	}
	ofs_x = ofs_x - 16 * play_dir * (1 - e) * (!exiting);
	if (play_tab == 0)
		HintBar (strcat (S_LR, "|Skill|ENTER|Start|TAB|Next tab|ESC|Back"));
	else
		HintBar (strcat (S_LR, S_UPDN, "|Slot|ENTER|", (play_tab == 1) ? "Load" : "Save", "|TAB|Next tab|ESC|Back"));
};

float(float k, float c) Play_Key =
{
	if (k == K_TAB)
	{
		Play_SetTab (fmodp (play_tab + (key_shift ? -1 : 1), 3));
		Slots_Scan ();
		return TRUE;
	}
	if (play_tab == 0)
	{
		if (k == K_LEFTARROW)
			play_skill = max (0, play_skill - 1);
		else if (k == K_RIGHTARROW)
			play_skill = min (3, play_skill + 1);
		else if (k == K_ENTER || k == K_KP_ENTER)
			Play_New ();
		else
			return FALSE;
		Snd ("neo/tick.wav");
		return TRUE;
	}
	if (Play_Nothing ())
	{
		if (k != K_ENTER && k != K_KP_ENTER)
			return FALSE;
		Play_SetTab (0);
		return TRUE;
	}
	if (k == K_LEFTARROW)
		play_slot = max (0, play_slot - 1);
	else if (k == K_RIGHTARROW)
		play_slot = min (SLOTS - 1, play_slot + 1);
	else if (k == K_UPARROW)
		play_slot = max (0, play_slot - 4);
	else if (k == K_DOWNARROW)
		play_slot = min (SLOTS - 1, play_slot + 4);
	else if (k == K_ENTER || k == K_KP_ENTER)
		Play_Slot ();
	else
		return FALSE;
	return TRUE;
};

void(float id) Play_Click =
{
	if (id >= ID_PL_TAB && id < ID_PL_TAB + 3)
	{
		Play_SetTab (id - ID_PL_TAB);
		Slots_Scan ();
	}
	else if (id >= ID_SKILL && id < ID_SKILL + 4)
	{
		if (play_skill == id - ID_SKILL)
			Play_New ();
		play_skill = id - ID_SKILL;
	}
	else if (id == ID_PLAY_GO)
		Play_New ();
	else if (id == ID_PLAY_NEWTAB)
		Play_SetTab (0);
	else if (id >= ID_SLOT && id < ID_SLOT + SLOTS && !Play_Nothing ())
	{
		if (play_slot == id - ID_SLOT)
			Play_Slot ();
		play_slot = id - ID_SLOT;
	}
};

void() Play_Hover =
{
	if (!mouse_moved)
		return;
	if (hot >= ID_SKILL && hot < ID_SKILL + 4)
		play_skill = hot - ID_SKILL;
	else if (hot >= ID_SLOT && hot < ID_SLOT + SLOTS)
		play_slot = hot - ID_SLOT;
};
