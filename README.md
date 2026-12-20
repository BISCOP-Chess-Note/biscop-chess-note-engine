# Engine source for BISCOP Chess Note

BISCOP Chess Note ships the chess engine **Stockfish 19** as a separate program beside the app and talks to it only over UCI text.
The engine is unchanged from its public source. This repository is the place to get everything needed to build the very same binaries.

- Source: Stockfish tag `sf_19` (https://github.com/official-stockfish/Stockfish) — a copy of the source archive is attached to the release `sf_19` here (sha256 `519b653d0d1ffb96531d982ccbe5c6a19425e8388e0e3c2f70f34b424ab32d76`).
- Network: `nn-1a298aa575a0.nnue`, the one the source names — also attached to the release.
- Build script: `build.sh` — `build.sh <Android NDK folder>` (NDK r27c or later; the shipped binaries were built with r30, API 26, `armv8` and `x86-64-sse41-popcnt`, then stripped).

In the app's own source tree the script lives at `engine/build.sh` and writes to `android/src/main/jniLibs/<abi>/libstockfish.so`; here it writes to `../android/src/main/jniLibs` relative to itself — change `OUT` as you like.

## License

Stockfish is free software under the GNU General Public License version 3 — see `COPYING`. Copyright (C) The Stockfish developers (see AUTHORS in the source).
The build script in this repository is offered under the same license.
