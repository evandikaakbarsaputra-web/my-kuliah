# Prediksi Bagian A: Memori dan Batas Sumber Daya

Dibuat SEBELUM pengukuran. Acuan: pengukuran dasar saya (23,3 token/detik,
pgmajfault 0, memori 1168 MB) dan ukuran berkas model (sekitar 397 MB).

## Asumsi working set
Tiap token yang dihasilkan membaca seluruh bobot model (berkas, sekitar 397 MB)
ditambah buffer kerja aktif (sekitar 100-150 MB). Saya memperkirakan working
set aktif sekitar 450-550 MB. Sisa memori yang tercatat 1168 MB (runtime,
konteks, page cache) jarang disentuh sehingga bisa dibuang atau di-swap.

## A1: dengan swap

| Batas | token/detik | pgmajfault | Perkiraan hasil |
|---|---|---|---|
| 2g | sekitar 23 (sama dengan dasar) | 0 | normal |
| 1g | sekitar 23 | 0 atau sangat kecil | normal |
| 700m | sekitar 22-23 | kecil (0-puluhan) | normal, page cache mulai dibuang |
| 500m | turun sedikit (sekitar 20-23) | puluhan | mulai ada major fault |
| 400m | turun 10-30 persen | ratusan | working set tidak muat penuh |
| 300m | mendekati 0 / tidak selesai | ribuan atau lebih | thrashing |

Alasan: selama batas di atas working set, kernel hanya membuang halaman yang
jarang dipakai, jadi kecepatan hampir tidak berubah. Begitu batas turun ke
bawah working set aktif, halaman yang dibutuhkan tiap token dibuang lalu
dibaca ulang dari disk atau swap (major fault), sehingga waktu habis untuk I/O
dan kecepatan runtuh tajam (thrashing), bukan menurun pelan-pelan.

## A2: tanpa swap (--memory-swap sama dengan --memory)

| Batas | Perkiraan hasil |
|---|---|
| 500m | kemungkinan besar dihentikan (OOMKilled=true); keyakinan sedang |
| 400m | dihentikan (OOM) |
| 300m | dihentikan (OOM), lebih cepat |

Alasan: tanpa swap, halaman memori program (anonim) tidak punya tempat
pindah. Kernel hanya bisa membuang halaman berkas. Jika memori anonim ditambah
halaman berkas minimum yang harus ada melebihi batas, OOM killer mengirim
SIGKILL (exit 137). Dengan swap, halaman anonim yang jarang dipakai dipindah
ke swap sehingga proses selamat pada batas yang sama.

## Jawaban sementara Pertanyaan A
1. Kecepatan stabil sampai 400m karena working set masih (hampir) muat;
   runtuh di 300m karena working set tidak muat lagi dan terjadi thrashing.
2. 500m selamat jika ada swap karena halaman anonim bisa dipindah ke swap;
   tanpa swap tidak ada tempat pindah, sehingga OOM killer bekerja.
3. Titik runtuh terjadi saat batas memori turun di bawah working set aktif.
