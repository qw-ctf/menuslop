"""Compiles qc/progs.src and checks the result.

compile.py <compiler> <out menu.dat>   compile, check, write <out>
compile.py --check <menu.dat>          check only

The checks: a version 6 progs of id's 66 opcodes (progsdump.py), header CRC
10020 (a menu), globals within 16-bit range. Exits non-zero when one fails.
"""
import os
import re
import shutil
import struct
import subprocess
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
QC = os.path.join(ROOT, "qc")
DAT = os.path.join(QC, "menu.dat")
MENU_CRC = 10020


def run(cmd, cwd=None):
    """exit code and output (stdout and stderr together, plain ASCII)"""
    p = subprocess.run(cmd, cwd=cwd, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return p.returncode, p.stdout.decode("ascii", "replace").replace("\ufffd", "?").replace("\r", "")


def check(path):
    """what is wrong with a compiled module: a list of messages"""
    if not os.path.isfile(path):
        return ["no %s" % path]
    with open(path, "rb") as f:
        head = f.read(60)
    if len(head) < 60:
        return ["%s is too short for a progs header" % path]
    version, crc = struct.unpack_from("<2i", head, 0)
    numglobals = struct.unpack_from("<i", head, 52)[0]
    print("version %d header crc %d numglobals %d" % (version, crc, numglobals))
    fail = []
    if version != 6:
        fail.append("version %d, not 6" % version)
    if crc != MENU_CRC:
        fail.append("header crc %d, not %d" % (crc, MENU_CRC))
    if numglobals >= 32768:
        fail.append("numglobals %d, not below 32768" % numglobals)
    code, dump = run([sys.executable, os.path.join(TOOLS, "progsdump.py"), path])
    print(dump.rstrip())
    if code:
        why = [line for line in dump.split("\n") if "FAIL" in line] or dump.rstrip().split("\n")[-1:]
        fail.append("progsdump: " + "; ".join(why))
    return fail


def compile_qc(compiler):
    """runs the compiler in qc/ without arguments; a list of messages"""
    # a name is looked up on the PATH, a path is meant from the project directory
    cmd = shutil.which(compiler) or compiler
    cmd = os.path.abspath(cmd) if os.path.dirname(cmd) else cmd
    if os.path.exists(DAT):
        os.remove(DAT)
    try:
        code, out = run([cmd], cwd=QC)
    except OSError as e:
        return ["cannot run the compiler %s: %s" % (compiler, e)]
    pattern = re.compile("error|warning|Forcing|Globals|Compile|numglobals", re.I)
    lines = out.split("\n")
    print("\n".join(line for line in lines if code or pattern.search(line)))
    fail = []
    if code:
        fail.append("compiler exit code %d" % code)
    if re.search("Forcing target", out, re.I):
        fail.append("the compiler forced another target")
    if re.search("Globals exceeds", out, re.I):
        fail.append("globals exceed 32k")
    return fail


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    if sys.argv[1] == "--check":
        fail = check(sys.argv[2])
    else:
        out = sys.argv[2]
        if os.path.exists(out):
            os.remove(out)
        fail = compile_qc(sys.argv[1])
        fail += check(DAT)
        if not fail:
            with open(DAT, "rb") as f:
                data = f.read()
            # the compiler notes the day behind the header: blank it, so that
            # the same sources give the same file on any day
            data = re.sub(rb"(Compiled \[)\d{4}/\d\d/\d\d\]", rb"\g<1>0000/00/00]", data, count=1)
            with open(out, "wb") as f:
                f.write(data)
    if fail:
        print("FAILED: " + "; ".join(fail))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
