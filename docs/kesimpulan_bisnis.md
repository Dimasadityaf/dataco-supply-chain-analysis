# Laporan Bisnis: Rantai Pasok & Profitabilitas DataCo

**Periode data:** 1 Januari 2015 – 31 Januari 2018 · **Cakupan:** 180.519 item dari 65.752 pesanan · **Sumber angka:** query di folder [`sql/`](../sql/)

## Ringkasan

1. **Penjualan bulanan turun sekitar separuh karena katalog berganti, bukan karena pesanan berkurang.** Setelah 2 Oktober 2017, kategori lama berhenti terjual dan nilai per pesanan turun dari $664 (September 2017) menjadi $156 (Januari 2018).
2. **Keterlambatan First Class berasal dari janji yang tidak pernah bisa dipenuhi.** Barang selalu tiba dalam 2 hari, sedangkan janjinya 1 hari. Mengubah janji menjadi 2 hari menurunkan keterlambatan total dari 57,3% menjadi 41,9% pada data historis.
3. **Diskon, wilayah, dan keterlambatan tidak menjelaskan kerugian.** Porsi item rugi tetap sekitar 18–20% di semua tingkat diskon, jadi pembatasan diskon tidak didukung sebagai solusi item rugi.

### KPI utama

| KPI | Semua pesanan | Tanpa pengiriman batal |
| :--- | ---: | ---: |
| Pesanan | 65.752 | 62.897 |
| Penjualan kotor | $36,78 juta | $35,21 juta |
| Profit | $3,97 juta | $3,81 juta |
| Margin profit | 10,8% | 10,8% |
| Item terlambat | 54,8% | **57,3%** |

*Pengiriman batal* mencakup seluruh pesanan berstatus `CANCELED` dan `SUSPECTED_FRAUD`. Barangnya tidak dikirim, tetapi dataset tetap mencatat penjualan, profit, dan status "tidak terlambat". Karena itu, analisis pengiriman di laporan ini dan seluruh dashboard memakai kolom kanan. *(Query 10)*

---

## Temuan 1: Katalog berganti pada Oktober 2017

| Bulan | Pesanan | Kategori aktif | Item per pesanan | Nilai per pesanan | Penjualan |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Sep 2017 | 1.723 | 26 | 3,01 | $664 | $1,14 juta |
| Okt 2017 | 2.101 | 20 | 1,07 | $511 | $1,07 juta |
| Nov 2017 | 2.055 | 8 | 1,00 | $305 | $0,63 juta |
| Des 2017 | 2.124 | 14 | 1,00 | $237 | $0,50 juta |
| Jan 2018 | 2.123 | 10 | 1,00 | $156 | $0,33 juta |

- Dari 33 kategori yang pernah terjual sampai 2 Oktober 2017, hanya *Books* yang masih terjual sesudahnya.
- Lima kategori terbesar (*Fishing, Cleats, Camping & Hiking, Cardio Equipment, Women's Apparel*) menyumbang 61% penjualan seluruh periode, lalu berhenti total.
- Rata-rata penjualan bulanan turun dari $1,04 juta (Januari 2015 – September 2017) menjadi $0,49 juta (November 2017 – Januari 2018).
- Sejak 3 Oktober 2017 ada 8.288 pesanan dari 8.288 pelanggan. Tidak satu pun pernah membeli sebelumnya.

**Batas kesimpulan:** data menunjukkan *apa* yang berubah, bukan *mengapa*. Polanya juga janggal: setiap pelanggan membeli tepat satu kali dan tiap kategori baru hanya terjual pada beberapa hari. Ini bisa berarti perubahan bisnis, perubahan sistem pencatatan, atau cara dataset ini disusun. *(Query 11, 12, 13)*

## Temuan 2: Janji pengiriman tidak sesuai dengan kemampuan

| Mode | Janji | Rata-rata aktual | Rentang aktual | Terlambat |
| :--- | ---: | ---: | ---: | ---: |
| First Class | 1 hari | 2,00 hari | 2 hari | **100,0%** |
| Second Class | 2 hari | 3,99 hari | 2–6 hari | **79,8%** |
| Same Day | 0 hari | 0,48 hari | 0–1 hari | 47,9% |
| Standard Class | 4 hari | 3,99 hari | 2–6 hari | 39,8% |

- **First Class** konsisten 2 hari. Masalahnya ada pada janji, bukan pada kecepatan yang berubah-ubah.
- **Second Class** tidak lebih cepat daripada Standard Class. Rata-rata dan rentangnya sama, hanya janjinya yang lebih ketat.
- **Tidak ada pola musiman.** Keterlambatan per bulan kalender hanya bergerak antara 54,1% dan 55,8% (semua pesanan).

*(Query 6b, 14, 15, 15b, 15c)*

## Temuan 3: Kerugian tersebar merata dan penyebabnya belum terlihat

Sebanyak 18,7% item merugi, dengan total kerugian $3,88 juta. Faktor yang diuji tidak menjelaskannya:

| Dugaan | Hasil uji | Kesimpulan |
| :--- | :--- | :--- |
| Diskon besar membuat item rugi | Item rugi 18,4% pada diskon 0% dan 18,5% pada diskon 25% | Tidak didukung data |
| Pesanan rugi lebih sering terlambat | 55,2% terlambat pada pesanan rugi, 54,7% pada pesanan lain | Tidak ada hubungan berarti |
| Ada wilayah yang merugi | Seluruh 23 wilayah untung, dengan margin 9,9–13,5% | Tidak ada |
| Ada segmen yang lebih buruk | Margin Consumer 10,9%, Corporate 10,8%, Home Office 10,6% | Hampir sama |

- Sebanyak **7.678 pesanan** rugi sekaligus terlambat. Jika keduanya tidak berhubungan, jumlah yang diharapkan sekitar 7.625. Jadi ini bukan kelompok risiko khusus.
- Diskon tetap mengurangi nilai yang diterima, dengan total $3,73 juta. Jumlah unit per item sama (sekitar 2,13) di semua tingkat diskon, sehingga tidak terlihat bahwa diskon menambah unit per item.
- Hanya tiga produk yang total profitnya negatif: *SOLE E35 Elliptical* (-$965), *Bushnell Pro X7 Rangefinder* (-$256), dan *SOLE E25 Elliptical* (-$170). Masing-masing hanya punya 10–15 transaksi, terlalu sedikit untuk disimpulkan.

*(Query 3, 4, 7, 8, 16, 16b, 17)*

## Temuan 4: Dugaan fraud terpusat pada metode pembayaran, bukan pasar

- Seluruh **1.488 pesanan** `SUSPECTED_FRAUD` (nilai kotor $825.935) memakai metode `TRANSFER`. Ini setara 8,2% dari pesanan `TRANSFER`, sedangkan metode lain 0%.
- Eropa punya kasus terbanyak (426) karena pesanannya memang paling banyak. Tingkatnya mirip di semua pasar: 2,1% di Pacific Asia hingga 2,4% di USCA.
- Tidak ada pesanan ini yang dikirim. Nilai $825.935 adalah **transaksi yang tertahan**, bukan kerugian yang terbukti.

*(Query 9a, 9b, 18a, 18b)*

## Gambaran profit

- **Pasar:** Europe ($1,17 juta) dan LATAM ($1,12 juta) menyumbang 58% profit, diikuti Pacific Asia ($0,86 juta), USCA ($0,56 juta), dan Africa ($0,25 juta).
- **Kategori dengan profit terendah** tidak otomatis buruk. *Toys* dan *CDs* hanya terjual pada 11 dan 6 hari, tetapi marginnya 14,8% dan 12,5%, di atas rata-rata. Yang benar-benar tipis adalah *Strength Training* (0,6%) dan *As Seen on TV!* (3,5%), keduanya sudah berhenti terjual.

---

## Rekomendasi

| Prioritas | Tindakan | Dasar | Ukuran keberhasilan |
| :---: | :--- | :--- | :--- |
| 1 | **Pastikan penyebab pergantian katalog** bersama tim produk dan pemilik data sebelum mengambil keputusan stok atau gudang. | Temuan 1 | Penyebab terkonfirmasi, nilai per pesanan dipantau bulanan |
| 2 | **Ubah janji First Class menjadi 2 hari**, atau perbaiki prosesnya jika 1 hari wajib secara komersial. | Temuan 2 | Keterlambatan total turun ke sekitar 42% |
| 3 | **Tinjau ulang Second Class.** Percepat prosesnya agar berbeda dari Standard, atau samakan janjinya menjadi 4 hari. | Temuan 2 | Keterlambatan Second Class turun dari 80% ke sekitar 40% |
| 4 | **Telusuri komponen biaya item rugi** sebelum mengubah kebijakan diskon. Perlu data harga pokok dan ongkos kirim. | Temuan 3 | Penyebab utama kerugian $3,88 juta teridentifikasi |
| 5 | **Perketat verifikasi pembayaran `TRANSFER`** di semua pasar, misalnya konfirmasi dana sebelum pesanan diproses. | Temuan 4 | Tingkat dugaan fraud `TRANSFER` turun dari 8,2% |
| 6 | **Pisahkan pengiriman batal dari KPI** penjualan, profit, dan keterlambatan. | KPI utama | Satu definisi KPI di semua laporan |

Mengubah janji memperbaiki **ketepatan**, bukan kecepatan. Dampaknya pada penjualan tidak bisa diukur dari dataset ini dan perlu diuji bertahap.

## Keterbatasan

- Dataset tidak memuat harga pokok, ongkos kirim, biaya gudang, kepuasan pelanggan, atau hasil investigasi fraud.
- Simulasi janji pengiriman memakai data historis dan menganggap kinerja pengiriman tidak berubah.
- Sebagian pola terlalu rapi untuk data operasional biasa. Lama pengiriman Second dan Standard Class tersebar hampir rata dari 2 sampai 6 hari, dan setiap tingkat diskon punya jumlah item yang nyaris sama. Dataset ini mungkin sebagian disimulasikan, jadi perlakukan hasilnya sebagai latihan analisis.
- Persentase keterlambatan dihitung per item, bukan per pesanan.
