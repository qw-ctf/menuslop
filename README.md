# NEO

A menu for QuakeWorld clients, written in QuakeC. The sources in `qc/` compile
to `menu.dat`; Python scripts in `tools/` make the glyph atlases (from the
fonts in `fonts/`), the pictures and the sounds. A build packs everything into
one file, `menu.pk3`. The client must support MenuQC, as FTE and ezQuake
versions with MenuQC do.

## Video

<div align="center">
  <a href="http://www.youtube.com/watch?feature=player_embedded&v=_XyKIiCnfoo" target="_blank">
   <img src="http://img.youtube.com/vi/_XyKIiCnfoo/maxresdefault.jpg" alt="Watch the video" width="70%" border="10" />
</div>

## Try it now

Latest release is found under [Releases](https://github.com/qw-ctf/menuslop/releases), place `menu.pk3` in any of `ezquake/`, `id1/`, or `qw/` directories.

## Prompt

Crude one-shot slop while adding MenuQC to ezQuake. Took about 2-3 hours of iterations between implementor and art critic until it reached the final result.

> _"Spawn a subagent that creates a new version of the current menuqc menu.dat demo with similar functionality but with zero ties to the original aesthetics. Make it really modern, animating styles on hover, animated transitions between views, really beautiful graphics, beautiful fonts etc. First target FTE, then we'll make sure it works in ezQuake. Think Overwatch 2 style, very polished, very artsy, pair the plan with a very picky art critic subagent."_

What's referred to as _"the current menuqc menu.dat"_ here is the fairly original looking menuqc in [SoftWorld](https://github.com/dsvensson/SoftWorld). While a clear slop appearance, it does showcase various style aspects expected in a modern UI and with some human artistic guidance it might actually turn into something good, but that's out of scope here.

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
