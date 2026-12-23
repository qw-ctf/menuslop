#!/usr/bin/env python3
"""Dump a version 6 progs.dat: header, opcode histogram, functions' statements.

  progsdump.py FILE               header and opcode histogram, fails on any
                                  opcode above 65 (not one of id's 66)
  progsdump.py FILE FUNC [FUNC]   also each named function's statements
  progsdump.py FILE --all         every function's statements
"""
import struct
import sys

OPS = (
    "DONE MUL_F MUL_V MUL_FV MUL_VF DIV_F ADD_F ADD_V SUB_F SUB_V EQ_F EQ_V EQ_S EQ_E EQ_FNC NE_F NE_V "
    "NE_S NE_E NE_FNC LE_F GE_F LT_F GT_F LOAD_F LOAD_V LOAD_S LOAD_ENT LOAD_FLD LOAD_FNC ADDRESS STORE_F "
    "STORE_V STORE_S STORE_ENT STORE_FLD STORE_FNC STOREP_F STOREP_V STOREP_S STOREP_ENT STOREP_FLD "
    "STOREP_FNC RETURN NOT_F NOT_V NOT_S NOT_ENT NOT_FNC IF IFNOT CALL0 CALL1 CALL2 CALL3 CALL4 CALL5 "
    "CALL6 CALL7 CALL8 STATE GOTO AND_F OR_F BITAND_F BITOR_F "
    # FTE's from here on: named only so a dump says what crept in
    "MULSTORE_F MULSTORE_VF MULSTOREP_F MULSTOREP_VF DIVSTORE_F DIVSTOREP_F ADDSTORE_F ADDSTORE_V "
    "ADDSTOREP_F ADDSTOREP_V SUBSTORE_F SUBSTORE_V SUBSTOREP_F SUBSTOREP_V FETCH_GBL_F FETCH_GBL_V "
    "FETCH_GBL_S FETCH_GBL_E FETCH_GBL_FNC CSTATE CWSTATE THINKTIME BITSETSTORE_F BITSETSTOREP_F "
    "BITCLRSTORE_F BITCLRSTOREP_F RAND0 RAND1 RAND2 RANDV0 RANDV1 RANDV2 SWITCH_F SWITCH_V SWITCH_S "
    "SWITCH_E SWITCH_FNC CASE CASERANGE CALL1H CALL2H CALL3H CALL4H CALL5H CALL6H CALL7H CALL8H STORE_I "
    "STORE_IF STORE_FI ADD_I ADD_FI ADD_IF SUB_I SUB_FI SUB_IF CONV_ITOF CONV_FTOI LOADP_ITOF LOADP_FTOI "
    "LOAD_I STOREP_I STOREP_IF STOREP_FI BITAND_I BITOR_I MUL_I DIV_I EQ_I NE_I IFNOT_S IF_S NOT_I DIV_VF "
    "BITXOR_I RSHIFT_I LSHIFT_I GLOBALADDRESS ADD_PIW LOADA_F LOADA_V LOADA_S LOADA_ENT LOADA_FLD "
    "LOADA_FNC LOADA_I STORE_P LOAD_P LOADP_F LOADP_V LOADP_S LOADP_ENT LOADP_FLD LOADP_FNC LOADP_I LE_I "
    "GE_I LT_I GT_I LE_IF GE_IF LT_IF GT_IF LE_FI GE_FI LT_FI GT_FI EQ_IF EQ_FI ADD_SF SUB_S STOREP_C "
    "LOADP_C MUL_IF MUL_FI MUL_VI MUL_IV DIV_IF DIV_FI BITAND_IF BITOR_IF BITAND_FI BITOR_FI AND_I OR_I "
    "AND_IF OR_IF AND_FI OR_FI NE_IF NE_FI"
).split()

TYPES = ["void", "string", "float", "vector", "entity", "field", "function", "pointer", "integer"]


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    data = open(sys.argv[1], "rb").read()
    hdr = struct.unpack_from("<15i", data, 0)
    (version, crc, ofs_st, num_st, ofs_gd, num_gd, ofs_fd, num_fd, ofs_fn, num_fn, ofs_str, num_str,
     ofs_gl, num_gl, entfields) = hdr
    print("version %d crc %d statements %d globaldefs %d fielddefs %d functions %d strings %d "
          "numglobals %d entityfields %d" % (version, crc, num_st, num_gd, num_fd, num_fn, num_str, num_gl,
                                            entfields))
    if version != 6:
        print("FAIL: not version 6")
        return 1

    strings = data[ofs_str:ofs_str + num_str]

    def getstr(o):
        if o < 0 or o >= len(strings):
            return "<bad string %d>" % o
        e = strings.index(b"\0", o)
        return strings[o:e].decode("latin-1")

    globals_raw = data[ofs_gl:ofs_gl + 4 * num_gl]

    names = {}
    for i in range(num_gd):
        t, ofs, sname = struct.unpack_from("<HHi", data, ofs_gd + 8 * i)
        n = getstr(sname)
        names.setdefault(ofs, "%s:%s" % (n, TYPES[t & 0x7fff] if (t & 0x7fff) < len(TYPES) else t))

    funcs = []
    for i in range(num_fn):
        first, parm_start, nlocals, profile, sname, sfile, nparms = struct.unpack_from("<7i", data, ofs_fn + 36 * i)
        funcs.append((getstr(sname), first, parm_start, nlocals, nparms))

    stmts = [struct.unpack_from("<Hhhh", data, ofs_st + 8 * i) for i in range(num_st)]

    hist = {}
    for op, a, b, c in stmts:
        hist[op] = hist.get(op, 0) + 1
    bad = sorted(op for op in hist if op > 65)
    print("opcodes: " + ", ".join("%s=%d" % (OPS[op] if op < len(OPS) else op, hist[op]) for op in sorted(hist)))

    # the last function's temporaries must end within numglobals
    hi = 0
    for name, first, parm_start, nlocals, nparms in funcs:
        if first > 0:
            hi = max(hi, parm_start + nlocals)
    print("highest local end %d of numglobals %d" % (hi, num_gl))

    def operand(v, u):
        o = v & 0xffff if u else v
        n = names.get(o)
        if 0 <= o < num_gl:
            f = struct.unpack_from("<f", globals_raw, 4 * o)[0]
            iv = struct.unpack_from("<i", globals_raw, 4 * o)[0]
        else:
            f = iv = None
        if n:
            return "%d(%s)" % (o, n)
        if f is None:
            return "%d" % o
        return "%d[i%d f%g]" % (o, iv, f)

    want = sys.argv[2:]
    for name, first, parm_start, nlocals, nparms in funcs:
        if first <= 0 or not want or (want != ["--all"] and name not in want):
            continue
        print("\nfunction %s first %d parms@%d locals %d" % (name, first, parm_start, nlocals))
        i = first
        while i < len(stmts):
            op, a, b, c = stmts[i]
            on = OPS[op] if op < len(OPS) else str(op)
            if on in ("GOTO",):
                print("  %5d %-10s -> %d" % (i, on, i + a))
            elif on in ("IF", "IFNOT"):
                print("  %5d %-10s %s -> %d" % (i, on, operand(a, True), i + b))
            else:
                print("  %5d %-10s %s %s %s" % (i, on, operand(a, True), operand(b, True), operand(c, True)))
            if op == 0:
                break
            i += 1

    if bad:
        print("FAIL: opcodes beyond id's 66: " + ", ".join(OPS[op] if op < len(OPS) else str(op) for op in bad))
        return 1
    if hi > num_gl:
        print("FAIL: locals end past numglobals")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
