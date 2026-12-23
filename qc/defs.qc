// defs.qc -- the menu API: entry points, builtins by their menu numbers,
// fields the menu scene reads, key codes. Version 6 progs: float and string
// words; int only where a builtin hands one over.

#ifndef NEO_VERSION
#define NEO_VERSION "0.1"
#endif

// the system globals; header CRC 10020
entity		self;
void		end_sys_globals;
void		end_sys_fields;

// read by the scene builtins by name
.string		model;
.vector		origin;
.vector		angles;
.vector		mins;
.vector		maxs;
.float		modelindex;
.float		skin;
.float		frame;
.float		frame2;
.float		lerpfrac;
.float		frame1time;
.float		frame2time;
.float		colormap;
.float		renderflags;
.vector		colormod;
.float		alpha;
.float		scale;
.float		effects;

// set by the engine, found by name
float		time;
float		frametime;

#define	TRUE	1
#define	FALSE	0

// math
vector(vector v) normalize = #8;
float(vector v) vlen = #9;
float() random = #12;
float(float f) rint = #34;
float(float f) floor = #35;
float(float f) ceil = #36;
float(float f) sin = #38;
float(float f) cos = #39;
float(float f) sqrt = #40;
float(float a, float b, ...) min = #43;
float(float a, float b, ...) max = #44;
float(float lo, float v, float hi) bound = #45;
float(float a, float b) pow = #46;
float(float f) fabs = #18;

// console and cvars
void(string text, ...) error = #2;
void(string text, ...) print = #4;
void(string text, ...) dprint = #16;
void(string cmd) localcmd = #13;
float(string name) cvar = #14;
void(string name, string value) cvar_set = #15;
string(string name) cvar_string = #71;
string(string name) cvar_defstring = #89;
string(string name) cvar_description = #518;
float(string name, string value, float flags) registercvar = #42;
#define	CVAR_ARCHIVED	32
float(string name) checkcommand = #294;
void(string cmd) registercommand = #352;
float(string s) tokenize = #58;
string(float n) argv = #59;

// strings
string(float f) ftos = #17;
float(string s) stof = #21;
float(string s) strlen = #52;
string(string s, ...) strcat = #53;
string(string s, float start, float length) substring = #54;
vector(string s) stov = #55;
string(string s) strzone = #56;
void(string s) strunzone = #57;
float(string haystack, string needle, optional float offset) strstrofs = #221;
float(string s, float index) str2chr = #222;
string(float c, ...) chr2str = #223;
string(float pad, string s, ...) strpad = #225;
float(string a, string b) strcasecmp = #229;
float(string a, string b, float n) strncasecmp = #230;
string(float uselocaltime, string format, ...) strftime = #478;
float(string s, string separator, ...) tokenizebyseparator = #479;
string(string s) strtolower = #480;
string(string s) strtoupper = #481;
string(string search, string replace, string subject) strreplace = #484;
string(string format, ...) sprintf = #627;
string(string s) strdecolorize = #477;
string(string s) uri_escape = #510;

// engine state
float() isserver = #60;
float() clientstate = #62;
float() isdemo = #349;
float() gettime = #67;
float(__variant f) checkbuiltin = #0:checkbuiltin;

// sound
string(string s) precache_sound = #29;
void(string sample) localsound = #65;

// 2D
string(string name, optional float flags) precache_pic = #452;
float(vector pos, string pic, vector size, vector rgb, float alpha, optional float flag) drawpic = #456;
float(vector pos, vector size, vector rgb, float alpha, optional float flag) drawfill = #457;
void(float x, float y, float w, float h) drawsetcliparea = #458;
void() drawresetcliparea = #459;
vector(string pic) drawgetimagesize = #460;
void(float width, vector pos1, vector pos2, vector rgb, float alpha, optional float flags) drawline = #466;
float(vector pos, string text, vector scale, vector rgb, float alpha, optional float flag) drawstring = #467;
void(vector pos, vector sz, string pic, vector srcpos, vector srcsz, vector rgb, float alpha, optional float flag) drawsubpic = #469;

// input
vector() getmousepos = #66;
void(float usecursor, optional string cursorimage, optional vector hotspot) setcursormode = #343;
void(float dest) setkeydest = #601;
float() getkeydest = #602;
string(float key) keynumtostring = #609;
string(string command, optional float bindmap) findkeysforcommand = #610;
float(string key) stringtokeynum = #614;
string(float key, optional float bindmap) getkeybind = #342;
float(float key, string binding, optional float bindmap) setkeybind = #630;
#define	KEY_GAME	0
#define	KEY_MENU	2

// the menu scene
entity() spawn = #22;
void(entity e) remove = #23;
void(entity e, string m) setmodel = #90;
string(string s) precache_model = #91;
void(entity e, vector o) setorigin = #92;
void() clearscene = #300;
void(entity e) addentity = #302;
float(float property, ...) setproperty = #303;
void() renderscene = #304;
void(entity e, vector lightdir, vector ambient, vector diffuse) addentity_lighting = #0:addentity_lighting;
#define	VF_MIN		1
#define	VF_SIZE		4
#define	VF_FOV		8
#define	VF_ORIGIN	11
#define	VF_ANGLES	15
#define	VF_DRAWWORLD	19

// files
float(string filename, float mode, optional float mmapminsize) fopen = #48;
void(float fhandle) fclose = #49;
string(float fhandle) fgets = #50;
float(float idx) argv_start_index = #515;
int(float fhandle, string data, int size, optional int offset) fwrite = #0:fwrite;
#define	FILE_READ	0
#define	FILE_WRITE	2
float(string pattern, float caseinsensitive, float quiet) search_begin = #74;
void(float handle) search_end = #75;
float(float handle) search_getsize = #76;
string(float handle, float num) search_getfilename = #77;
float(float handle, float num) search_getfilesize = #0:search_getfilesize;
string(float handle, float num) search_getfilemtime = #0:search_getfilemtime;

// web and JSON (nodes are engine words kept in int variables, only copied and
// tested)
float(string uri, float id, optional string postmimetype, optional string postdata) uri_get = #513;
typedef int	jsonnode;
jsonnode(string text) json_parse = #0:json_parse;
void(jsonnode node) json_free = #0:json_free;
int(jsonnode node) json_get_value_type = #0:json_get_value_type;
float(jsonnode node) json_get_float = #0:json_get_float;
string(jsonnode node) json_get_string = #0:json_get_string;
jsonnode(jsonnode node, string key) json_find_object_child = #0:json_find_object_child;
int(jsonnode node) json_get_length = #0:json_get_length;
jsonnode(jsonnode node, int index) json_get_child_at_index = #0:json_get_child_at_index;
float(int i) itof = #0:itof;
int(float f) ftoi = #0:ftoi;
#define	JSON_TYPE_STRING	0
#define	JSON_TYPE_NUMBER	1
#define	JSON_TYPE_OBJECT	2
#define	JSON_TYPE_ARRAY		3
#define	JSON_TYPE_TRUE		4
#define	JSON_TYPE_FALSE		5
#define	JSON_TYPE_NULL		6

// the server list
float(float type) gethostcachevalue = #611;
string(float key, float hostnr) gethostcachestring = #612;
void() resethostcachemasks = #615;
void(float mask, float key, string text, float op) sethostcachemaskstring = #616;
void(float mask, float key, float number, float op) sethostcachemasknumber = #617;
void() resorthostcache = #618;
void(float key, float flags) sethostcachesort = #619;
void(optional float purge) refreshhostcache = #620;
float(float key, float hostnr) gethostcachenumber = #621;
float(string key) gethostcacheindexforkey = #622;
string(string address, optional float defport) netaddress_resolve = #625;
#define	SLIST_HOSTCACHEVIEWCOUNT	0
#define	SLIST_HOSTCACHETOTALCOUNT	1
#define	SLIST_TEST_CONTAINS			0
#define	SLIST_TEST_LESSEQUAL		2
#define	SLIST_TEST_EQUAL			4
#define	SLIST_TEST_GREATER			5
#define	SLIST_TEST_NOTEQUAL			7
#define	SLIST_MASK_AND				0
#define	SLIST_MASK_OR				512
#define	SLIST_SORT_DESCENDING		1

// key codes
#define	K_TAB			9
#define	K_ENTER			13
#define	K_ESCAPE		27
#define	K_SPACE			32
#define	K_BACKSPACE		127
#define	K_UPARROW		128
#define	K_DOWNARROW		129
#define	K_LEFTARROW		130
#define	K_RIGHTARROW	131
#define	K_ALT			132
#define	K_CTRL			133
#define	K_SHIFT			134
#define	K_F1			135
#define	K_INS			147
#define	K_DEL			148
#define	K_PGDN			149
#define	K_PGUP			150
#define	K_HOME			151
#define	K_END			152
#define	K_KP_ENTER		172
#define	K_MOUSE1		512
#define	K_MOUSE2		513
#define	K_MOUSE3		514
#define	K_MWHEELUP		515
#define	K_MWHEELDOWN	516
