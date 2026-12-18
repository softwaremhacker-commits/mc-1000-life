#!/bin/sh
# Baixa os componentes externos do core ZX-Uno MC 1000 para
# src/vendor/, nas versoes e licencas declaradas no README:
#   T80 (CPU Z80)        -- Daniel Wallner/MikeJ/Sorgelig, BSD
#   mc6847 + CharRom     -- David Banks (hoglet67), Apache-2.0
# Confira os cabecalhos de licenca apos baixar.
set -e
cd "$(dirname "$0")/.."
mkdir -p src/vendor/t80 src/vendor/mc6847
tmp=$(mktemp -d)
git clone --depth 1 https://github.com/mist-devel/T80.git "$tmp/T80"
cp "$tmp"/T80/T80*.vhd src/vendor/t80/
git clone --depth 1 https://github.com/hoglet67/AtomGodilVideo.git "$tmp/AtomGodilVideo"
cp "$tmp/AtomGodilVideo/src/MC6847/mc6847.vhd" src/vendor/mc6847/
cp "$tmp/AtomGodilVideo/src/MC6847/CharRom.vhd" src/vendor/mc6847/
cp "$tmp/AtomGodilVideo/LICENSE" src/vendor/mc6847/LICENSE-Apache-2.0.txt 2>/dev/null || true
rm -rf "$tmp"
echo "Componentes em src/vendor/. Confira as licencas nos cabecalhos."
