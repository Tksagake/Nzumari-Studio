# Nzumari Studio

**Compose · Preserve · Evolve · Distribute**

Nzumari Studio is an open-source music notation and composition application developed by Vivace Music Consultancy. It is built on the **MuseScore Studio 4.7.8 stable** codebase.

The project retains the established MuseScore notation workspace, engraving engine, playback, score formats and core composition capabilities while developing a distinct Nzumari desktop identity.

## Source baseline

- Product: Nzumari Studio
- Upstream project: [MuseScore Studio](https://github.com/musescore/MuseScore)
- Upstream release baseline: [v4.7.8](https://github.com/musescore/MuseScore/tree/v4.7.8)
- Upstream baseline commit: `f40e076428f6d549a05bb20cba7ac155c449a057`
- Version: `4.7.8`
- Application identifier: `ke.co.vivace.nzumari.studio`

The migration branch is `migration/musescore-4.7.8`. The existing Nzumari 5.0 development work remains on its original branches and is retained as a reference; it is not merged into this stable 4.7.8 baseline.

## Features

Nzumari Studio retains the core MuseScore Studio capabilities, including:

- WYSIWYG music notation and score editing
- Note entry and comprehensive score-editing tools
- High-quality music engraving and printing
- MusicXML, MIDI and MEI import/export
- MIDI input for note entry
- Integrated score playback and synthesizer support
- PDF export and printing

## Building

The project uses the upstream MuseScore 4.7.8 CMake build system. Build requirements and dependency versions must follow the 4.7.8 source tree and its official developer documentation; do not assume that build scripts from the 5.0 development branch are compatible.

The standard build entry point is:

```powershell
cmake -P build.cmake -DCMAKE_BUILD_TYPE=Release -DMUSE_APP_BUILD_MODE=release
```

To run the compiled application:

```powershell
cmake -P build.cmake -DCMAKE_BUILD_TYPE=Release run
```

The Nzumari application has not yet been verified by a completed native Windows build on this migration branch. A successful build and packaging run are required before distributing installers.

## Upstream project and attribution

Nzumari Studio is derived from [MuseScore Studio](https://github.com/musescore/MuseScore). The upstream project supplies the notation engine and much of the desktop application architecture. This fork retains the upstream licensing and attribution obligations.

- [MuseScore Studio developer documentation](https://musescore.org/en/handbook/developers-handbook)
- [MuseScore Studio build documentation](https://github.com/musescore/MuseScore/wiki)

## License

Nzumari Studio is distributed under the GNU General Public License, version 3.0 (GPL-3.0), in accordance with the upstream MuseScore Studio codebase. See [LICENSE.txt](LICENSE.txt) for the license text and notices.
