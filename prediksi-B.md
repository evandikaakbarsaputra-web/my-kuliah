# Prediksi Bagian B: Thread dan Penjadwalan CPU
nproc = [N]. Dibuat SEBELUM pengukuran.

## B1: semua CPU
- 1 -> 2 thread: naik jelas (sekitar 1,5-2 kali).
- 4 thread: naik sedikit lagi atau mendatar.
- 8 thread: mendatar atau turun; jika 8 > [N], bisa sangat lambat.
Alasan: pembangkitan token dibatasi bandwidth memori dan sinkronisasi antar
thread. Thread tambahan membantu hanya sampai bandwidth jenuh; setelah itu
yang bertambah hanya biaya sinkronisasi dan context switch.

## B2: dibatasi 2 CPU
- 1 dan 2 thread: sama dengan B1.
- 4 thread: sangat lambat atau tidak selesai.
Alasan: thread lebih banyak daripada CPU. Thread yang menunggu temannya
berputar (busy waiting) memakai CPU, padahal temannya tidak sedang berjalan.

## B3: ada 2 proses pesaing di 2 CPU
- 1 thread: turun sedang (berbagi CPU dengan pesaing).
- 2 thread: turun drastis, jauh lebih buruk daripada 1 thread.
Alasan: saat penjadwal menunda satu thread inferensi, thread lainnya
berputar sia-sia menunggunya.
