# NEO

A menu for QuakeWorld clients, written in QuakeC. The sources in `qc/` compile
to `menu.dat`; Python scripts in `tools/` make the glyph atlases (from the
fonts in `fonts/`), the pictures and the sounds. A build packs everything into
one file, `menu.pk3`. The client must support MenuQC, as FTE and ezQuake
versions with MenuQC do.

## Prerequisites

- A POSIX shell. On Windows, use Git Bash.
- A QuakeC compiler that writes version 6 progs: fteqcc, from
  <https://www.fteqcc.org> or built from `engine/qclib` of the FTE sources.
- Python 3.9 or newer with Pillow, numpy and fonttools:
  `python3 -m pip install -r requirements.txt`

## Building

    ./build.sh          build what is out of date, write build/menu.pk3
    ./build.sh clean    remove everything a build makes
    ./build.sh help     list the commands and settings

`FTEQCC` and `PYTHON` name the compiler and the interpreter when they are not
on the PATH. Set them in the environment, or in a file `build.local` next to
the script, which is not shared:

    FTEQCC=/opt/fteqcc/fteqcc

`qc/fontdata.qc`, `qc/artdata.qc` and `qc/probe.qc` are made by the build; do not
edit them. Another version of Pillow can give slightly different glyphs and
tables.

## Installing

Copy `build/menu.pk3` to the `qw` directory of your Quake directory. `id1`
works as well, and for ezQuake so does `ezquake`.
