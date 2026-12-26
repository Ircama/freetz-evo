# LAME 4.0 (binary only)
  - Homepage: [https://lame.sourceforge.io/](https://lame.sourceforge.io/)
  - Manpage: [https://lame.sourceforge.io/using.php](https://lame.sourceforge.io/using.php)
  - Changelog: [https://svn.code.sf.net/p/lame/svn/trunk/lame/doc/html/history.html](https://svn.code.sf.net/p/lame/svn/trunk/lame/doc/html/history.html)
  - Repository: [https://sourceforge.net/p/lame/svn/HEAD/tree/](https://sourceforge.net/p/lame/svn/HEAD/tree/)
  - Package: [master/make/pkgs/lame/](https://github.com/Freetz-NG/freetz-ng/tree/master/make/pkgs/lame/)
  - Steward: -

  - Provides: `/usr/bin/lame` and the shared library `libmp3lame.so`
  - Externalization: supported

LAME (LAME Ain't an MP3 Encoder) is a high-quality MPEG Audio Layer 3 (MP3) encoder. The package provides the `lame` command line encoder; the library can also be selected on its own for target-side applications that need MP3 encoding (for example FFmpeg).

## Freetz integration

- the CLI uses the shared `libmp3lame` by default; `Link libmp3lame statically` builds a self-contained encoder instead
- headers and `pkg-config` metadata are installed only in staging for cross-build consumers
- the binary and the library can be externalized to save internal flash
- replaces the former EVO library-only package `make/libs/lame` (3.100)
