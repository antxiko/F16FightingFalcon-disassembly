# F16 Fighting Falcon - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **F16 Fighting Falcon** (ASCII, 1985) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 12,805 bytes of code and 3,579 of named data; not one byte unassigned.
- **48.6 %** of the instructions commented, 615 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- A simulator that joins two MSX computers with a cable: [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).
- The cockpit, the missiles and every key: [THE GAME](docs/THE-GAME.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/F16FightingFalcon-disassembly/>
(in Spanish: <https://antxiko.github.io/F16FightingFalcon-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `f16falcon.rom` (sha1 `5c7a13b6...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
