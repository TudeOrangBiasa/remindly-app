#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "[1/4] Checking 22 Figma reference PNGs in docs/design/screens/..."
EXPECTED_SCREENS=(
  "01-beranda.png"
  "02-daftar-tugas.png"
  "03-mata-kuliah.png"
  "04-tambah-tugas.png"
  "05-task-swipe-gestures.png"
  "06-beranda-kosong.png"
  "07-detail-mata-kuliah.png"
  "08-tambah-mata-kuliah.png"
  "09-pilih-tanggal-calendar-modal.png"
  "10-validasi-form-tugas.png"
  "11-filter-terlambat-kosong.png"
  "12-dialog-konfirmasi-hapus.png"
  "13-snackbar-hapus-matkul-ditolak.png"
  "14-ubah-tugas.png"
  "15-ubah-mata-kuliah.png"
  "16-multi-select-tugas.png"
  "17-multi-select-mata-kuliah.png"
  "18-arsip-riwayat.png"
  "19-riwayat-aktivitas.png"
  "20-mata-kuliah-kosong.png"
  "21-beranda-dark-mode.png"
  "22-daftar-tugas-kosong.png"
)

missing=0
for s in "${EXPECTED_SCREENS[@]}"; do
  if [[ ! -f "docs/design/screens/$s" ]]; then
    echo "MISSING baseline screenshot: docs/design/screens/$s"
    missing=1
  fi
done
if [[ "$missing" -ne 0 ]]; then
  exit 1
fi
echo "OK: All 22 reference PNGs present."

echo "[2/4] Checking no hardcoded Color(0x...) or BorderRadius.circular(...) in lib/pages/..."
if command -v ffgrep >/dev/null 2>&1; then
  hardcoded_colors="$(ffgrep 'Color\(0x' lib/pages || true)"
  hardcoded_radius="$(ffgrep 'BorderRadius\.circular\(\s*[0-9]' lib/pages || true)"
else
  hardcoded_colors="$(grep -rnE 'Color\(0x' lib/pages || true)"
  hardcoded_radius="$(grep -rnE 'BorderRadius\.circular\(\s*[0-9]' lib/pages || true)"
fi

if [[ -n "$hardcoded_colors" ]]; then
  echo "FAIL: Hardcoded Color(0x...) found in lib/pages/ (use lib/theme/tokens.dart):"
  echo "$hardcoded_colors"
  exit 1
fi
if [[ -n "$hardcoded_radius" ]]; then
  echo "FAIL: Hardcoded BorderRadius.circular(...) found in lib/pages/ (use lib/theme/tokens.dart):"
  echo "$hardcoded_radius"
  exit 1
fi
echo "OK: No hardcoded colors or radii in lib/pages/."

echo "[3/4] Checking Flutter format, analyze, and tests..."
export PATH="$HOME/fvm/versions/3.47.0/bin:$PATH"
dart format --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test

echo "[4/4] Design parity & functional checks passed!"
