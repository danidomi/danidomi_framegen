#!/usr/bin/env bash
# danidomi fork: build danidomi_framegen.elf with no network (LPZ_NO_WEB: no browser menu, LPZ_NO_UPDATE_CHECK: no
# GitHub check) and without "Report a problem" (LPZ_NO_REPORT), as the README describes:
# boot3, the injector (-DMODE=2 -DAUTO -DNO_LSFG), then the launcher embedding both.
# Usage: PS5_PAYLOAD_SDK=<sdk> [LLVM_CONFIG=<llvm-config>] source/build_noweb.sh [out-dir]
set -e
S="${PS5_PAYLOAD_SDK:?set PS5_PAYLOAD_SDK to your ps5-payload-sdk folder}"
SRC="$(cd "$(dirname "$0")" && pwd)"; O="$(mkdir -p "${1:-$SRC/../build-noweb}" && cd "${1:-$SRC/../build-noweb}" && pwd)"
CC="$S/bin/prospero-clang"
CF=(-fno-stack-protector -fno-plt -femulated-tls -Wall -O2 -DLPZ_NO_WEB -DLPZ_NO_REPORT -DLPZ_NO_UPDATE_CHECK)
LIBS=(-lc -lkernel_web -lSceLibcInternal -lSceNet -lSceNotification)
(cd "$SRC/boot3"  && "$CC" "${CF[@]}" -o "$O/menoli_boot3.elf" main.c "${LIBS[@]}")
(cd "$SRC/mihawk" && "$CC" "${CF[@]}" -DMODE=2 -DAUTO -DNO_LSFG -o "$O/menoli_mihawk.elf" main.c weights.c "${LIBS[@]}")
(cd "$SRC/auto"   && "$CC" "${CF[@]}" -DBOOT3_ELF="$O/menoli_boot3.elf" -DMIHAWK_ELF="$O/menoli_mihawk.elf" \
    -o "$O/danidomi_framegen.elf" main.c "${LIBS[@]}")
ls -la "$O/danidomi_framegen.elf"
