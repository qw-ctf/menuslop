// core.qc -- palette, screen metrics, the menu clock, easing, small helpers

// palette
#define	C_VOID		'0.031 0.027 0.051'
#define	C_SLAB		'0.078 0.067 0.125'
#define	C_BONE		'0.953 0.933 0.902'
#define	C_ASH		'0.702 0.678 0.753'
#define	C_SMOKE		'0.541 0.518 0.612'
#define	C_SIGNAL	'0.784 0.961 0.235'
#define	C_SIGNAL_HI	'0.831 1 0.333'	// the primary under the pointer
#define	C_INK		'0.047 0.055 0.020'
#define	C_EMBER		'1 0.353 0.235'
#define	C_ORCHID	'0.541 0.357 1'
#define	C_TIDE		'0.247 0.816 1'
#define	C_AMBER		'1 0.710 0.278'
#define	C_WHITE		'1 1 1'
#define	C_BLACK		'0 0 0'

// screen: virtual size (what draw calls take), physical pixels, design units
float	vw, vh;		// virtual
float	pw, ph;		// physical
float	pv;			// virtual units per physical pixel
float	du;			// physical pixels per design unit
float	W, H;		// canvas in design units (1080 tall, >= 1600 wide)
float	MARGIN;		// the side margin: 112, wider past a 1920 du stage, centred
float	in_game;	// a game is running under the menu

void(vector size, vector pixels) Screen_Set =
{
	vw = size_x;
	vh = size_y;
	pw = pixels_x;
	ph = pixels_y;
	if (ph <= 0 || pw <= 0)
	{
		pw = cvar ("vid_pixwidth");
		ph = cvar ("vid_pixheight");
	}
	if (ph <= 0 || pw <= 0)
	{
		pw = vw;
		ph = vh;
	}
	pv = vw / pw;
	du = min (ph / 1080, pw / 1600);
	W = pw / du;
	H = ph / du;
	MARGIN = 112 + max (0, (W - 1920) / 2);
};

// the clock: real time, or frozen for captures (neo_clock >= 0)
float	now;		// menu clock, seconds
float	dt;			// this frame's step, clamped
float	clock_last;
float	clock_frozen;

void() Clock_Tick =
{
	local float real, f;
	real = gettime ();
	f = cvar ("neo_clock");
	if (f >= 0 && cvar_string ("neo_clock") != "")
	{
		if (!clock_frozen)
		{
			clock_frozen = TRUE;
		}
		// a step of the frozen clock animates by its length, at most a second
		dt = bound (0, f - now, 1);
		now = f;
		clock_last = real;
		return;
	}
	clock_frozen = FALSE;
	if (!clock_last)
		clock_last = real;
	dt = real - clock_last;
	clock_last = real;
	if (dt < 0)
		dt = 0;
	if (dt > 0.1)
		dt = 0.1;
	dt = dt * bound (0.05, cvar ("neo_timescale"), 4);
	now = now + dt;
};

float	reduce_motion;

// easing
float(float t) clamp01 = { if (t < 0) return 0; if (t > 1) return 1; return t; };
float(float t) ease_out = { t = clamp01 (t); if (t >= 1) return 1; return 1 - pow (2, -10 * t); };
float(float t) ease_in = { t = clamp01 (t); return t * t; };
float(float t) ease_inout = { t = clamp01 (t); if (t < 0.5) return 4 * t * t * t; t = -2 * t + 2; return 1 - t * t * t / 2; };
float(float t) ease_outc = { t = 1 - clamp01 (t); return 1 - t * t * t; };
float(float a, float b, float t) lerp = { return a + (b - a) * t; };
vector(vector a, vector b, float t) vlerp = { return a + (b - a) * t; };

// exponential approach, frame-rate independent; tau in seconds
float(float cur, float target, float tau) approach =
{
	if (reduce_motion)
		tau = min (tau, 0.04);
	if (tau <= 0 || dt <= 0)
		return (dt <= 0) ? cur : target;
	return target + (cur - target) * pow (2.718282, -dt / tau);
};

// a progress 0..1 of an animation that started at t0 and lasts d
float(float t0, float d) since = { if (reduce_motion) d = min (d, 0.12); return clamp01 ((now - t0) / d); };

// strings kept across frames
string(string old, string s) Keep =
{
	if (old != "")
		strunzone (old);
	if (s == "")
		return "";
	return strzone (s);
};

float(float v, float m) fmodp = { return v - floor (v / m) * m; };

// a sound, quietly
void(string s) Snd = { if (cvar ("neo_sounds")) localsound (s); };

// a cvar's number made if it isn't there
void(string name, string value) Reg = { registercvar (name, value, 0); };
void(string name, string value) RegA = { registercvar (name, value, CVAR_ARCHIVED); };
