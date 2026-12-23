// sfx.qc -- the sound cues (tools/sfx.py); the last function after them

void() Sfx_Init =
{
	precache_sound ("neo/tick.wav");
	precache_sound ("neo/select.wav");
	precache_sound ("neo/back.wav");
	precache_sound ("neo/toggle.wav");
	precache_sound ("neo/error.wav");
	precache_sound ("neo/whoosh.wav");
};

// the last function: its temporaries end within the globals
void() zz_last = {};
