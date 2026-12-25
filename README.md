# 📦 DataCo Supply Chain & Profitability Analysis

Analisis 180.519 item dari 65.752 pesanan e-commerce (Januari 2015 – Januari 2018) untuk mencari penyebab keterlambatan pengiriman, sumber kerugian, dan perubahan tren penjualan. Dikerjakan dengan Python, SQL, dan Looker Studio.

📊 **[Dashboard interaktif](https://datastudio.google.com/reporting/594a9977-9064-4861-a246-9080e7188b60)** · 📑 **[Laporan bisnis (PDF)](docs/laporan_bisnis.pdf)** · 📽️ **[Slide ringkas (PDF)](docs/presentasi.pdf)** · 📝 **[Laporan rinci](docs/kesimpulan_bisnis.md)** · 🗂️ **[Dataset asli (Kaggle)](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis)**

## 🔍 Temuan Utama

1. **Penjualan bulanan turun sekitar separuh karena katalog berganti, bukan karena pesanan berkurang.** Setelah 2 Oktober 2017, 32 dari 33 kategori lama tidak terjual lagi. Nilai per pesanan turun dari $664 (September 2017) menjadi $156 (Januari 2018), padahal jumlah pesanan naik.
2. **First Class selalu terlambat karena janjinya tidak realistis.** Barang selalu tiba dalam 2 hari, sedangkan janjinya 1 hari. Dengan janji 2 hari, keterlambatan total turun dari 57,3% menjadi 41,9% pada data historis.
3. **Diskon tidak menjelaskan item yang rugi.** Porsi item rugi 18,4% tanpa diskon dan 18,5% pada diskon 25%. Penyebabnya perlu ditelusuri lewat data biaya, bukan langsung membatasi diskon.

**Rekomendasi utama:** pastikan penyebab pergantian katalog, ubah janji First Class menjadi 2 hari, dan tinjau ulang Second Class yang kecepatannya sama dengan Standard Class. Rekomendasi lengkap dan ukuran keberhasilannya ada di [laporan bisnis](docs/kesimpulan_bisnis.md#rekomendasi).

## 🖥️ Dashboard

[![Supply Chain & Profitability Dashboard](dashboard/screenshot.png)](https://datastudio.google.com/reporting/594a9977-9064-4861-a246-9080e7188b60)

> **Cara membaca:** dashboard tidak menghitung pesanan yang pengirimannya batal, sehingga angkanya sama dengan kolom "Tanpa pengiriman batal" di [laporan bisnis](docs/kesimpulan_bisnis.md#kpi-utama). Jika semua pesanan dihitung, keterlambatannya 54,8%. Nilai uang dalam dolar AS (jt = juta, rb = ribu).

## 🎯 Pertanyaan Bisnis & Jawaban

| No | Pertanyaan | Jawaban singkat | SQL |
| :---: | :--- | :--- | :---: |
| 1 | Mode pengiriman mana yang paling sering terlambat? | First Class, 95,3% dari semua item (100% tanpa pengiriman batal) | [Level 1](sql/level1_dasar.sql) |
| 2 | Kategori apa yang penjualannya terbesar? | Fishing, $6,93 juta | [Level 1](sql/level1_dasar.sql) |
| 3 | Pasar dan wilayah mana yang paling untung atau rugi? | Europe tertinggi ($1,17 juta). Tidak ada wilayah yang rugi | [Level 2](sql/level2_profit_wilayah.sql) |
| 4 | Apakah margin antarsegmen berbeda? | Hampir sama, 10,6–10,9% | [Level 2](sql/level2_profit_wilayah.sql) |
| 5 | Bagaimana tren penjualan dan laba bulanan? | Stabil sekitar $1 juta, lalu turun mulai November 2017 | [Level 3](sql/level3_tren_bulanan.sql) |
| 6 | Apakah keterlambatan punya pola musiman? | Tidak, hanya 54,1–55,8% per bulan kalender | [Level 3](sql/level3_tren_bulanan.sql) |
| 7 | Produk apa yang paling merugi di tiap kategori? | Hanya 3 produk yang total profitnya negatif, masing-masing 10–15 transaksi | [Level 4](sql/level4_window_function.sql) |
| 8 | Berapa pesanan yang rugi sekaligus terlambat? | 7.678 pesanan, setara dengan yang diharapkan secara kebetulan (7.625) | [Level 4](sql/level4_window_function.sql) |
| 9 | Berapa nilai dugaan fraud dan di mana? | $825.935, seluruhnya lewat `TRANSFER`. Tingkatnya mirip di semua pasar (2,1–2,4%) | [Level 4](sql/level4_window_function.sql) |

Query [Level 5](sql/level5_validasi_temuan.sql) menguji temuan di atas sebelum dijadikan rekomendasi.

## 🛠️ Alat

- **Python (Pandas):** pembersihan spasi dan format tanggal, serta pemilihan 28 dari 53 kolom, tanpa data pribadi seperti nama dan email pelanggan
- **SQL (SQLite):** agregasi, `CASE WHEN`, CTE, CTE rekursif, dan window function
- **Looker Studio:** dashboard interaktif

## 🚀 Cara Menjalankan

```bash
git clone https://github.com/Dimasadityaf/dataco-supply-chain-analysis.git
cd dataco-supply-chain-analysis
pip install -r requirements.txt
python scripts/clean_data.py
```

Skrip membuat `dataco.db` (tabel `orders`) dari `data/dataco_clean.csv.gz` yang sudah tersedia di repo. Untuk mengulang pembersihan dari awal, unduh dataset Kaggle dan simpan sebagai `data_raw/DataCoSupplyChainDataset.csv` sebelum menjalankan skrip.

Buka `dataco.db` dengan DB Browser for SQLite atau DBeaver, lalu jalankan file di folder `sql/`. Dengan SQLite CLI:

```bash
sqlite3 dataco.db ".read sql/level5_validasi_temuan.sql"
```

## 📁 Struktur Repositori

```text
├── data/
│   ├── dataco_clean.csv.gz         # Dataset bersih terkompresi
│   └── data_dictionary.csv         # Kamus data
├── scripts/
│   └── clean_data.py               # Pembersihan data & pembuatan database
├── sql/
│   ├── level1_dasar.sql            # Agregasi dasar
│   ├── level2_profit_wilayah.sql   # Profit per wilayah & segmen
│   ├── level3_tren_bulanan.sql     # Tren & pola musiman
│   ├── level4_window_function.sql  # Produk rugi, risiko, fraud
│   └── level5_validasi_temuan.sql  # Pengujian temuan & simulasi janji kirim
├── dashboard/
│   └── screenshot.png
└── docs/
    ├── kesimpulan_bisnis.md        # Laporan rinci (teks)
    ├── laporan_bisnis.pdf          # Laporan bisnis (10 halaman)
    ├── laporan_bisnis.pptx         # Sumber laporan, bisa diedit
    ├── presentasi.pdf              # Slide ringkas (6 halaman)
    └── presentasi.html             # Sumber slide
```

## ⚠️ Keterbatasan

Dataset tidak memuat harga pokok, ongkos kirim, atau alasan pergantian katalog. Beberapa polanya terlalu rapi untuk data operasional biasa, sehingga sebagian mungkin disimulasikan. Rinciannya ada di [laporan bisnis](docs/kesimpulan_bisnis.md#keterbatasan).

<details>
<summary><b>📊 Kamus data (28 kolom)</b></summary>

| No | Kolom (*snake_case*) | Tipe Data | Deskripsi |
| :---: | :--- | :--- | :--- |
| 1 | `order_id` | INTEGER | ID unik pesanan pelanggan |
| 2 | `order_item_id` | INTEGER | ID unik item barang dalam pesanan (Primary Key) |
| 3 | `order_date` | DATETIME | Tanggal dan waktu pesanan dibuat (`YYYY-MM-DD HH:MM:SS`) |
| 4 | `shipping_date` | DATETIME | Tanggal dan waktu barang dikirim (`YYYY-MM-DD HH:MM:SS`) |
| 5 | `type` | TEXT | Metode pembayaran (DEBIT, TRANSFER, PAYMENT, CASH) |
| 6 | `days_for_shipping_real` | INTEGER | Jumlah hari riil pengiriman |
| 7 | `days_for_shipment_scheduled` | INTEGER | Target jadwal hari pengiriman |
| 8 | `delivery_status` | TEXT | Status pengiriman (Late delivery, Shipping on time, Advance shipping, Shipping canceled) |
| 9 | `late_delivery_risk` | INTEGER | Indikator keterlambatan (1 = Terlambat, 0 = Tidak terlambat atau pengiriman batal) |
| 10 | `category_name` | TEXT | Nama kategori produk |
| 11 | `department_name` | TEXT | Nama departemen produk |
| 12 | `product_name` | TEXT | Nama spesifik produk |
| 13 | `customer_id` | INTEGER | ID unik pelanggan |
| 14 | `customer_segment` | TEXT | Segmen pelanggan (Consumer, Corporate, Home Office) |
| 15 | `customer_country` | TEXT | Negara asal pelanggan (EE. UU. = Amerika Serikat, Puerto Rico) |
| 16 | `market` | TEXT | Pasar tujuan pengiriman (Europe, LATAM, Pacific Asia, USCA, Africa) |
| 17 | `order_region` | TEXT | Wilayah geografis pengiriman pesanan |
| 18 | `order_country` | TEXT | Negara tujuan pesanan (nama dalam bahasa Spanyol sesuai sumber) |
| 19 | `order_status` | TEXT | Status pesanan (COMPLETE, PENDING, CLOSED, CANCELED, SUSPECTED_FRAUD, dll.) |
| 20 | `shipping_mode` | TEXT | Metode pengiriman (Standard Class, First Class, Second Class, Same Day) |
| 21 | `order_item_quantity` | INTEGER | Jumlah kuantitas produk yang dipesan |
| 22 | `order_item_discount` | REAL | Nilai nominal potongan harga (diskon) |
| 23 | `order_item_discount_rate` | REAL | Persentase diskon yang diberikan |
| 24 | `order_item_product_price` | REAL | Harga satuan produk sebelum diskon |
| 25 | `sales` | REAL | Total nilai kotor transaksi item (`quantity * price`) |
| 26 | `order_item_total` | REAL | Total penerimaan bersih setelah diskon |
| 27 | `order_profit_per_order` | REAL | Keuntungan/kerugian bersih yang dihasilkan item |
| 28 | `order_item_profit_ratio` | REAL | Rasio profit terhadap penerimaan bersih (`order_item_total`) |

</details>

## 📄 Lisensi

[MIT](LICENSE)
