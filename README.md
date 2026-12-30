# Praktikum Container: Model Bahasa Kecil di Docker

Anggota:
- Evandika Akbar S (NIM 260203001)
- Faiz Ramdhan M (NIM 260203002)
- Mohammad Alfin F.R (NIM 260203034)

## Isi repositori
- ukur.py: alat ukur dari modul (mengirim pertanyaan 3 kali, mencatat nilai tengah ke hasil.csv)
- sibuk.py dan Dockerfile: beban kerja Bagian 1 (dari modul)
- jalankan.sh: fungsi jalankan untuk membuat container so-ollama baru
- hasil.csv: seluruh hasil pengukuran (kolom: label, threads, token_per_detik, pgfault, pgmajfault, context_switch, memori_mb)
- prediksi-A.md, prediksi-B.md: prediksi yang ditulis SEBELUM pengukuran (lihat riwayat commit)
- agent/: skrip dan hasil uji pagar container (Bagian C)
- spesifikasi.md: spesifikasi komputer yang dipakai

## Prasyarat
Docker Desktop (backend WSL2) berjalan, Ubuntu di WSL, Python 3. Tutup aplikasi berat dan pasang charger sebelum mengukur.

## Persiapan
    docker pull ollama/ollama:0.40.22
    source jalankan.sh
    jalankan
    docker exec so-ollama ollama pull qwen2.5:0.5b

## Menjalankan ulang
Bagian A (memori). Ulangi untuk 1g, 700m, 500m, 400m, 300m:
    jalankan --memory 2g --memory-swap 3g
    python3 ukur.py --label mem-2g

Tanpa swap. Ulangi untuk 400m dan 300m:
    jalankan --memory 500m --memory-swap 500m
    python3 ukur.py --label noswap-500m --ulang 1 --batas-waktu 60
    docker inspect so-ollama --format 'OOM={{.State.OOMKilled}} status={{.State.Status}}'

Bagian B (thread). Ulangi untuk 1, 2, 4, 8 thread:
    jalankan
    python3 ukur.py --label thread-1 --threads 1

Dibatasi dua CPU:
    jalankan --cpuset-cpus 0,1
    python3 ukur.py --label core2-thread-4 --threads 4 --token 10 --batas-waktu 90

Container yang diperketat (label aman): jalankan --cpuset-cpus 0,1
docker exec -d so-ollama sh -c 'timeout 200 sh -c "while :; do :; done" & timeout 200 sh -c "while :; do :; done"'
python3 ukur.py --label pesaing-thread-1 --threads 1 --token 40

Bagian C (pagar untuk agent):
    ./agent/uji-pagar.sh L0-polos
    ./agent/uji-pagar.sh L1-network --network none

## Catatan
Hasil berbeda antar komputer. Selisih di bawah sekitar 20 persen dianggap derau. Jalankan jalankan lagi setelah percobaan yang melewati batas waktu. Jangan menaruh kunci API di repositori ini.
