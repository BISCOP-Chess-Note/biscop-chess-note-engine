#!/usr/bin/env bash
# The engine the app ships beside itself: Stockfish, unchanged, built from its public source.
# Its binaries are a hundred megabytes each and are not kept in git — this makes them again, the same every time:
#   build.sh <ndk folder>   →   android/src/main/jniLibs/<abi>/libstockfish.so
# Needs bash, curl, tar, sha256sum and the Android NDK (Stockfish asks for r27c or later; these were built with r30).
set -euo pipefail

TAG=sf_19
SOURCE_SHA256=519b653d0d1ffb96531d982ccbe5c6a19425e8388e0e3c2f70f34b424ab32d76
# The network src/evaluate.h names. A network's name is the start of its sha256, so the name checks the file.
NET=nn-1a298aa575a0.nnue
# The app's minSdk (android/build.gradle.kts): the engine must start on every phone the app installs on.
API=26
# abi:ARCH:compiler. «armv8» asks for nothing a 64-bit ARM phone can lack; x86_64 is for the emulator.
BUILDS="arm64-v8a:armv8:aarch64 x86_64:x86-64-sse41-popcnt:x86_64"

# As the shell spells it: a drive letter's colon would cut PATH in two.
NDK=$(cd "${1:?usage: build.sh <ndk folder>}" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$HERE/../android/src/main/jniLibs
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) HOST=windows-x86_64 ;;
  Darwin) HOST=darwin-x86_64 ;;
  *) HOST=linux-x86_64 ;;
esac
export PATH="$NDK/toolchains/llvm/prebuilt/$HOST/bin:$NDK/prebuilt/$HOST/bin:$PATH"

mkdir -p "$HERE/work"
cd "$HERE/work"
fetch() { [ -f "$2" ] || curl -sSL --fail -o "$2" "$1"; }
fetch "https://github.com/official-stockfish/Stockfish/archive/refs/tags/$TAG.tar.gz" "$TAG.tar.gz"
echo "$SOURCE_SHA256  $TAG.tar.gz" | sha256sum -c -
fetch "https://tests.stockfishchess.org/api/nn/$NET" "$NET" || fetch "https://github.com/official-stockfish/networks/raw/master/$NET" "$NET"
case "$(sha256sum "$NET")" in
  "${NET:3:12}"*) ;;
  *) echo "$NET is not the network its name says"; exit 1 ;;
esac

for build in $BUILDS; do
  IFS=: read -r abi arch compiler <<< "$build"
  rm -rf "$abi"
  mkdir "$abi"
  tar -xzf "$TAG.tar.gz" -C "$abi" --strip-components=1
  cp "$NET" "$abi/src/"
  make -C "$abi/src" -j"$(nproc 2>/dev/null || echo 4)" build ARCH="$arch" COMP=ndk CXX="$compiler-linux-android$API-clang++" > "$abi/build.log" 2>&1 \
    || { tail -n 30 "$abi/build.log"; exit 1; }
  llvm-strip "$abi/src/stockfish"
  mkdir -p "$OUT/$abi"
  cp "$abi/src/stockfish" "$OUT/$abi/libstockfish.so"
done
sha256sum "$OUT"/*/libstockfish.so
