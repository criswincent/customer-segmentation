# Temuan dan Hasil Analisis: Customer Segmentation

## 1. Ringkasan

**Pertanyaan bisnis:** Kelompok customer seperti apa yang ada di data belanja grocery, dan pengalaman belanja personal apa yang bisa direkomendasikan untuk tiap kelompok?

**Data:** Instacart Market Basket Analysis, dengan 206.209 customer dan sekitar 3,21 juta order (`eval_set = 'prior'`).

**Metode:**
1. SQL (DuckDB) untuk membuat 9 fitur perilaku per customer (`sql/user_features.sql`)
2. EDA untuk memahami pola belanja (`notebooks/eda.ipynb`)
3. K-Means clustering dengan fitur yang sudah di-scale (`notebooks/segmentation.ipynb`)

**Hasil singkat:** Customer terbagi menjadi **4 segmen**. Segmen terbesar adalah *Occasional Frozen Shoppers* (37,1% customer), tetapi segmen paling bernilai adalah ***Loyal Regulars***: hanya 20,1% customer, namun menyumbang sekitar **53% dari seluruh order**. Dua segmen lain (*Organic Weekend Shoppers* dan *Snack Grabbers*) punya peluang berbeda: menaikkan frekuensi belanja dan menaikkan ukuran keranjang.

---

## 2. Temuan EDA

### 2.1 Waktu belanja

![Order per hari dan jam](images/01_orders_by_day_hour.png)
![Heatmap hari x jam](images/02_heatmap_day_hour.png)

- **Hari 0 dan 1 paling ramai**: sekitar 600 ribu dan 587 ribu order. Hari lainnya berada di kisaran 427-467 ribu order. Dataset tidak mendokumentasikan arti kode hari; umumnya 0 = Minggu dan 1 = Senin, tapi ini asumsi.
- **Jam paling ramai: pukul 10.00**, dengan sekitar 290 ribu order. Order tetap tinggi sampai pukul 16.00, lalu turun tajam setelah pukul 17.00. Dini hari (00.00-05.00) sangat sepi.
- **Heatmap menunjukkan dua pola berbeda.** Hari 0 paling ramai di sore hari (pukul 13.00-15.00), sedangkan hari 1 paling ramai di pagi hari (pukul 09.00-10.00).

### 2.2 Frekuensi belanja

![Frekuensi belanja](images/03_frequency.png)

- Jarak antar order punya **puncak di 7 hari**, yang menunjukkan kebiasaan belanja mingguan, dan bump kecil di 14 hari.
- Ada lonjakan di **30 hari**. Ini karena nilai `days_since_prior_order` dibatasi maksimum 30, jadi lonjakan itu mewakili semua customer yang jeda belanjanya 30 hari atau lebih, bukan pola belanja asli.
- Jumlah order per customer sangat **miring ke kanan**. Sebagian besar customer hanya punya sedikit order (puncak di sekitar 3-5 order, sekitar 60 ribu customer), dan sebagian kecil punya puluhan order. Lonjakan kecil di 100 order muncul karena jumlah order dibatasi maksimum 100.

### 2.3 Ukuran keranjang

![Ukuran keranjang](images/04_basket_size.png)

- Rata-rata **10,09 item per order**, median **8**, dengan 50% order berisi 5-14 item.
- Distribusinya miring ke kanan: mayoritas order kecil, tetapi ada order sangat besar (maksimum 145 item).

### 2.4 Produk dan departemen

![Top produk](images/05_top_products.png)
![Departemen](images/06_departments.png)

- **Produk terlaris:** Banana (472.565), Bag of Organic Bananas (379.450), Organic Strawberries (264.683), dan Organic Baby Spinach (241.921).
- **14 dari 15 produk teratas adalah buah dan sayur**, dan 11 di antaranya berlabel organic. Satu-satunya produk non-produce adalah Organic Whole Milk.
- **Departemen terbesar:** produce (9,48 juta item) dan dairy eggs (5,41 juta item). Keduanya jauh di atas departemen lain; snacks di urutan ketiga dengan 2,89 juta item.
- **Reorder rate tertinggi:** dairy eggs (0,67), beverages (0,65), produce (0,65). Ini kebutuhan harian yang dibeli ulang.
- **Reorder rate terendah:** personal care (sekitar 0,32) dan pantry (0,35). Produk di departemen ini cenderung dibeli sesekali.

### 2.5 Fitur customer

![Distribusi fitur](images/07_feature_distributions.png)
![Korelasi fitur](images/08_correlation.png)

- **[ISI: tulis 1-2 hal yang kamu lihat di histogram dan heatmap korelasi, misalnya fitur yang berkorelasi kuat atau berdistribusi miring.]**

---

## 3. Hasil Segmentasi

### 3.1 Pemilihan jumlah cluster

| k | Silhouette score |
|---|---|
| 2 | 0,159 |
| 3 | 0,146 |
| 4 | 0,149 |
| 5 | 0,144 |
| 6 | 0,146 |
| 7 | 0,145 |
| 8 | 0,138 |

Dipilih **k = 4**. Skor silhouette tertinggi memang ada di k = 2, tetapi dua segmen terlalu kasar untuk membuat rekomendasi yang berbeda-beda. k = 4 punya skor tertinggi kedua dan menghasilkan segmen yang bisa dibedakan secara bisnis. Skor di semua k relatif rendah (sekitar 0,14-0,16), artinya batas antar segmen tidak tegas (lihat bagian Keterbatasan).

### 3.2 Ukuran dan profil segmen

![Ukuran segmen](images/09_segment_size.png)
![Heatmap segmen](images/segment_heatmap.png)
![Boxplot segmen](images/10_segment_boxplots.png)
![PCA segmen](images/11_segment_pca.png)

Heatmap menunjukkan nilai yang sudah distandarkan, jadi angka positif berarti di atas rata-rata semua segmen dan angka negatif berarti di bawah. Tabel di bawah menunjukkan nilai aslinya.

| Segmen | Nama | Customer | % | n_orders | avg_days_between | avg_basket_size | reorder_ratio | organic_ratio | produce_share | snacks_share | frozen_share | weekend_share |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | Organic Weekend Shoppers | 74.456 | 36,1% | 9,18 | 16,68 | 10,74 | 0,39 | 0,41 | 0,42 | 0,06 | 0,05 | 0,42 |
| 1 | Snack Grabbers | 13.792 | 6,7% | 12,07 | 16,05 | 6,41 | 0,46 | 0,14 | 0,12 | 0,36 | 0,03 | 0,30 |
| 2 | Occasional Frozen Shoppers | 76.446 | 37,1% | 8,70 | 17,51 | 9,28 | 0,33 | 0,12 | 0,15 | 0,08 | 0,10 | 0,32 |
| 3 | Loyal Regulars | 41.515 | 20,1% | 40,95 | 8,06 | 10,95 | 0,69 | 0,33 | 0,31 | 0,08 | 0,06 | 0,35 |

`weekend_share` dihitung dari hari 0 dan 1, sesuai asumsi di bagian 2.1.

---

## 4. Deskripsi dan Rekomendasi per Segmen

### Segmen 3: Loyal Regulars (20,1% customer)
- **Ciri:** Paling sering belanja (rata-rata 41 order, jarak hanya 8 hari antar order) dan reorder ratio tertinggi (0,69). Organic dan produce di atas rata-rata.
- **Peran bisnis:** Dari tabel profil, segmen ini menyumbang sekitar 53% dari seluruh order (rata-rata order x jumlah customer, dibanding total sekitar 3,2 juta order).
- **Rekomendasi:** Lindungi dan perdalam loyalitas. Fitur "beli lagi" satu klik, jadwal belanja berulang (langganan), dan program loyalitas atau akses awal ke promo.
- **Metrik:** retention rate, frekuensi order, penggunaan fitur reorder.

### Segmen 0: Organic Weekend Shoppers (36,1% customer)
- **Ciri:** Keranjang besar (10,7 item), organic dan produce paling tinggi di antara semua segmen, dan paling sering belanja di akhir pekan (0,42). Tapi jarang belanja (jeda 16,7 hari) dan reorder ratio rendah (0,39).
- **Rekomendasi:** Naikkan frekuensi. Kirim pengingat dan penawaran buah-sayur organic di akhir pekan, paket mingguan produk segar, dan rekomendasi produk organic baru supaya mereka kembali lebih cepat.
- **Metrik:** jarak antar order, jumlah order per bulan.

### Segmen 2: Occasional Frozen Shoppers (37,1% customer)
- **Ciri:** Segmen terbesar, tapi paling tidak aktif: order paling sedikit (8,7), jeda paling lama (17,5 hari), dan reorder ratio paling rendah (0,33). Organic rendah, frozen paling tinggi (0,10).
- **Rekomendasi:** Dorong engagement dan cegah churn. Kampanye reaktivasi, bundling makanan beku dengan produk lain, dan rekomendasi produk yang relevan untuk meningkatkan kebiasaan belanja ulang.
- **Metrik:** reactivation rate, reorder ratio.

### Segmen 1: Snack Grabbers (6,7% customer)
- **Ciri:** Segmen terkecil dengan keranjang paling kecil (6,4 item) dan snacks sangat dominan (0,36). Organic dan produce paling rendah.
- **Rekomendasi:** Naikkan nilai keranjang. Rekomendasi tambahan saat checkout (misalnya minuman atau makanan ringan pendamping), bundling, dan ambang gratis ongkir yang mendorong menambah item.
- **Metrik:** rata-rata ukuran keranjang.

---

## 5. Prioritas Rekomendasi

| Prioritas | Segmen | Alasan |
|---|---|---|
| 1 | Loyal Regulars | Hanya 20% customer tetapi sekitar 53% order. Kehilangan segmen ini paling berisiko. |
| 2 | Organic Weekend Shoppers | Segmen besar (36%) dengan keranjang besar. Menaikkan frekuensi punya dampak besar. |
| 3 | Occasional Frozen Shoppers | Segmen terbesar dengan engagement terendah. Potensi naik besar, tapi perlu usaha reaktivasi. |
| 4 | Snack Grabbers | Segmen paling kecil (6,7%), jadi dampak total terbatas. |

Urutan ini adalah hipotesis awal dan perlu diuji dengan eksperimen.

---

## 6. Keterbatasan

- **Segmen tidak terpisah tegas.** Skor silhouette hanya sekitar 0,15 di semua jumlah cluster, artinya perilaku customer cenderung berupa kontinum, bukan kelompok yang jelas terpisah.
- Data hanya berisi riwayat belanja. Tidak ada harga, demografi, atau pendapatan, jadi segmen hanya berdasarkan perilaku dan tidak bisa dihubungkan ke nilai uang (revenue).
- Dataset tidak punya tanggal pasti dan arti kode hari tidak didokumentasikan, sehingga `weekend_share` dan pola harian bergantung pada asumsi.
- `days_since_prior_order` dibatasi maksimum 30 dan jumlah order per customer dibatasi maksimum 100, sehingga customer yang sangat jarang atau sangat sering belanja terlihat sama dengan batasnya.
- `organic_ratio` dihitung dari kata "organic" pada nama produk, jadi tidak mencakup produk organic yang namanya tidak memuat kata itu.
- K-Means mengasumsikan cluster berbentuk bulat dan sensitif terhadap scaling dan outlier.
- Rekomendasi belum divalidasi lewat A/B test.

## 7. Langkah Lanjutan

- Coba algoritma lain (Gaussian Mixture atau Hierarchical Clustering) dan bandingkan kestabilan segmennya.
- Tambahkan fitur lain, misalnya variasi produk, jumlah departemen berbeda yang dibeli, atau jam belanja.
- Buat dashboard (misalnya di Tableau) dari `data/user_segments.csv`.
- Rancang A/B test untuk rekomendasi prioritas 1 dan 2.
