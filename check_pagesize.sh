#!/bin/bash
progname="${0##*/}"
progname="${progname%.sh}"

# penggunaan: check_elf_alignment.sh [path ke *.so | path ke *.apk]

cleanup_trap() {
  if [ -n "${tmp}" -a -d "${tmp}" ]; then
    rm -rf ${tmp}
  fi
  exit $1
}

usage() {
  echo "Script host-side untuk memeriksa alignment ELF pada shared library."
  echo "Library akan ditandai SELARAS (ALIGNED) jika segment ELF-nya"
  echo "memiliki alignment 16 KB atau 64 KB. Jika tidak, akan ditandai TIDAK SELARAS (UNALIGNED)."
  echo
  echo "Penggunaan: ${progname} [path-input|APK-input|APEX-input]"
}

if [ ${#} -ne 1 ]; then
  usage
  exit
fi

case ${1} in
  --help | -h | -\?)
    usage
    exit
    ;;

  *)
    dir="${1}"
    ;;
esac

if ! [ -f "${dir}" -o -d "${dir}" ]; then
  echo "File tidak valid: ${dir}" >&2
  exit 1
fi

# --- Jika input adalah APK ---
if [[ "${dir}" == *.apk ]]; then
  trap 'cleanup_trap' EXIT

  echo
  echo "Menganalisis APK secara rekursif: $dir"
  echo

  if { zipalign --help 2>&1 | grep -q "\-P <pagesize_kb>"; }; then
    echo "=== Pemeriksaan ZIP Alignment APK ==="
    zipalign -v -c -P 16 4 "${dir}" | egrep 'lib/arm64-v8a|lib/x86_64|Verification'
    echo "====================================="
  else
    echo "CATATAN: Pemeriksaan zip alignment memerlukan build-tools 35.0.0-rc3 atau lebih baru."
    echo "  Install dengan perintah:"
    echo
    echo "    sdkmanager \"build-tools;35.0.0-rc3\""
  fi

  dir_filename=$(basename "${dir}")
  tmp=$(mktemp -d -t "${dir_filename%.apk}_out_XXXXX")
  unzip "${dir}" lib/* -d "${tmp}" >/dev/null 2>&1
  dir="${tmp}"
fi

# --- Jika input adalah APEX ---
if [[ "${dir}" == *.apex ]]; then
  trap 'cleanup_trap' EXIT

  echo
  echo "Menganalisis APEX secara rekursif: $dir"
  echo

  dir_filename=$(basename "${dir}")
  tmp=$(mktemp -d -t "${dir_filename%.apex}_out_XXXXX")
  deapexer extract "${dir}" "${tmp}" || { echo "Gagal mengekstrak APEX." && exit 1; }
  dir="${tmp}"
fi

RED="\e[31m"
GREEN="\e[32m"
ENDCOLOR="\e[0m"

unaligned_libs=()

echo
echo "=== Pemeriksaan ELF Alignment ==="

matches="$(find "${dir}" -type f)"
IFS=$'\n'
for match in $matches; do
  [[ "${match}" == *".apk" ]] && echo "PERINGATAN: script tidak menganalisis .apk secara rekursif: ${match}"
  [[ "${match}" == *".apex" ]] && echo "PERINGATAN: script tidak menganalisis .apex secara rekursif: ${match}"

  [[ $(file "${match}") == *"ELF"* ]] || continue

  res="$(objdump -p "${match}" | grep LOAD | awk '{ print $NF }' | head -1)"
  if [[ $res =~ 2\*\*(1[4-9]|[2-9][0-9]|[1-9][0-9]{2,}) ]]; then
    echo -e "${match}: ${GREEN}SELARAS${ENDCOLOR} ($res)"
  else
    echo -e "${match}: ${RED}TIDAK SELARAS${ENDCOLOR} ($res)"
    unaligned_libs+=("${match}")
  fi
done

if [ ${#unaligned_libs[@]} -gt 0 ]; then
  echo -e "${RED}Ditemukan ${#unaligned_libs[@]} library yang TIDAK SELARAS (hanya arm64-v8a/x86_64 yang perlu selaras).${ENDCOLOR}"
elif [ -n "${dir_filename}" ]; then
  echo -e "Verifikasi ELF Berhasil"
fi

echo "================================="
