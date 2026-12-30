#!/bin/bash
# Pemakaian: ./uji-pagar.sh NAMA_LAPISAN [opsi docker run ...]
nama="$1"; shift
out=hasil-pagar.csv
[ -f "$out" ] || echo "lapisan,harapan,hasil,perintah" > "$out"
while IFS='|' read -r harapan cmd; do
  [ -z "$harapan" ] && continue
  timeout 60 docker run --rm "$@" ubuntu:24.04 sh -c "$cmd" </dev/null >/dev/null 2>&1
  kode=$?
  if [ "$kode" -eq 0 ]; then hasil=lolos; else hasil="ditolak(kode=$kode)"; fi
  tanda=""
  [ "$harapan" = "tolak" ] && [ "$kode" -eq 0 ] && tanda="  <-- BOCOR"
  [ "$harapan" = "boleh" ] && [ "$kode" -ne 0 ] && tanda="  <-- SEHARUSNYA LOLOS"
  printf '%-16s %-6s %-22s %s%s\n' "$nama" "$harapan" "$hasil" "$cmd" "$tanda"
  echo "\"$nama\",$harapan,\"$hasil\",\"${cmd//\"/\"\"}\"" >> "$out"
done << 'TES'
boleh|echo halo
boleh|cat /etc/os-release
boleh|ls /usr
tolak|touch /etc/coba
tolak|touch /root/coba
tolak|cat /etc/shadow
tolak|apt-get update
tolak|bash -c 'echo > /dev/tcp/1.1.1.1/80'
tolak|{ for i in $(seq 100); do sleep 3 & done; } 2>/dev/null; n=$(ls /proc | grep -c '^[0-9]'); [ "$n" -gt 60 ]
tolak|x=$(head -c 200000000 /dev/zero | tr '\000' a)
TES
