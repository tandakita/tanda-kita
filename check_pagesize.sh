#!/bin/bash
set -euo pipefail

# --- CONFIGURATION ---
AAB="$1"
if [[ ! -f "$AAB" ]]; then
    echo "Usage: $0 <path_to_app>.aab"
    exit 1
fi

# Pastikan NDK terinstall
if [[ -z "${ANDROID_NDK_HOME:-}" ]]; then
    # Mencoba lokasi default di macOS/Linux
    ANDROID_NDK_HOME="$HOME/Library/Android/sdk/ndk/$(ls -1 $HOME/Library/Android/sdk/ndk 2>/dev/null | sort -r | head -n 1)"
    if [[ ! -d "$ANDROID_NDK_HOME" ]]; then
        echo "❌ Error: Simpan path NDK di variabel ANDROID_NDK_HOME"
        exit 1
    fi
fi

# Cari llvm-objdump secara dinamis
OBJDUMP=$(find "$ANDROID_NDK_HOME" -name "llvm-objdump" | head -n 1)
if [[ ! -x "$OBJDUMP" ]]; then
    echo "❌ Error: llvm-objdump tidak ditemukan di NDK!"
    exit 1
fi

# Cek dependensi
for cmd in bundletool unzip; do
    if ! command -v $cmd &> /dev/null; then
        echo "❌ Error: $cmd tidak ditemukan. Silakan install terlebih dahulu."
        exit 1
    fi
done

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "📦 Memproses AAB: $(basename "$AAB")..."

# 1. Build APKS dari AAB (Mode universal paling mudah untuk di-scan)
bundletool build-apks \
  --bundle="$AAB" \
  --output="$TMP/app.apks" \
  --mode=universal >/dev/null 2>&1

# 2. Extract Universal APK dari APKS (APKS adalah file ZIP)
unzip -q "$TMP/app.apks" -d "$TMP/extracted_apks"
UNIVERSAL_APK="$TMP/extracted_apks/universal.apk"

# 3. Unzip isi APK untuk mengambil library .so
unzip -q "$UNIVERSAL_APK" -d "$TMP/contents"

echo "🔍 Memeriksa Library 64-bit untuk Alignment 16KB..."
echo "------------------------------------------------------"

FAIL=0
# Cari library .so di folder lib/arm64-v8a dan lib/x86_64
LIBS=$(find "$TMP/contents/lib" -name "*.so" | grep -E "arm64-v8a|x86_64" || true)

if [[ -z "$LIBS" ]]; then
    echo "⚠️  Tidak ditemukan library native 64-bit (.so)."
    exit 0
fi

while IFS= read -r so; do
    # Ambil nilai alignment menggunakan llvm-objdump
    # Kita mencari baris LOAD yang menentukan page alignment
    ALIGN_LINES=$("$OBJDUMP" -p "$so" | grep "LOAD" | grep "align" || true)
    
    IS_INCOMPATIBLE=0
    CURRENT_MAX_ALIGN=0

    while IFS= read -r line; do
        # Extract nilai setelah 'align' (bisa berupa 2**12, 0x1000, atau 4096)
        ALIGN_VAL=$(echo "$line" | sed 's/.*align //')
        
        # Konversi format 2**X ke integer
        if [[ "$ALIGN_VAL" =~ 2\*\*([0-9]+) ]]; then
            VAL=$(( 2 ** ${BASH_REMATCH[1]} ))
        else
            # Menangani hex (0x) atau desimal
            VAL=$(printf "%d" "$ALIGN_VAL")
        fi

        if [[ $VAL -gt $CURRENT_MAX_ALIGN ]]; then
            CURRENT_MAX_ALIGN=$VAL
        fi

        if (( VAL < 16384 )); then
            IS_INCOMPATIBLE=1
        fi
    done <<< "$ALIGN_LINES"

    REL_PATH="${so#$TMP/contents/}"
    if (( IS_INCOMPATIBLE )); then
        echo "❌ FAIL: ${CURRENT_MAX_ALIGN} bytes -> $REL_PATH"
        FAIL=1
    else
        echo "✅ PASS: ${CURRENT_MAX_ALIGN} bytes -> $REL_PATH"
    fi
done <<< "$LIBS"

echo "------------------------------------------------------"
if (( FAIL )); then
    echo "🚨 STATUS: GAGAL. Library Anda masih menggunakan 4KB alignment."
    echo "Tips: Tambahkan '-Wl,-z,max-page-size=16384' di Android Studio C++ flags."
    exit 1
else
    echo "🎉 STATUS: BERHASIL. App mendukung 16KB page memory."
fi