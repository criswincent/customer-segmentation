# Customer Segmentation: Grocery Shopping Behavior

Menganalisis perilaku belanja grocery untuk mengelompokkan customer dan merekomendasikan pengalaman belanja yang dipersonalisasi untuk tiap kelompok.

**Tools:** Python, SQL (DuckDB), pandas, scikit-learn, seaborn, matplotlib

## Business Question

Kelompok customer seperti apa yang ada di data belanja grocery, dan pengalaman belanja personal apa yang bisa direkomendasikan untuk tiap kelompok?

## Dataset

[Instacart Market Basket Analysis](https://www.kaggle.com/datasets/psparks/instacart-market-basket-analysis) (Kaggle): sekitar 3,2 juta order dari 206.209 customer.

Data tidak disertakan di repo karena ukurannya besar. Cara memakainya ada di bagian "Cara Menjalankan".

## Pendekatan

1. **SQL (DuckDB):** menggabungkan data order, produk, dan departemen, lalu membuat 9 fitur perilaku per customer: jumlah order, jarak antar order, ukuran keranjang, reorder ratio, proporsi produk organic, proporsi produce, snacks, frozen, dan order di akhir pekan.
2. **EDA:** memahami pola waktu belanja, frekuensi, ukuran keranjang, produk, dan departemen.
3. **Clustering:** K-Means pada fitur yang sudah di-scale. Jumlah cluster dipilih dengan silhouette score dan kemudahan interpretasi bisnis.
4. **Profiling:** memberi nama tiap segmen dan menyusun rekomendasi.

## Hasil Utama

Customer terbagi menjadi 4 segmen:

| Segmen | Customer | Ciri utama | Rekomendasi |
|---|---|---|---|
| **Loyal Regulars** | 20,1% | 41 order rata-rata, belanja tiap 8 hari, reorder ratio 0,69 | Fitur "beli lagi", langganan, program loyalitas |
| **Organic Weekend Shoppers** | 36,1% | Keranjang besar, organic dan produce tinggi, jarang belanja | Pengingat dan promo produk segar di akhir pekan |
| **Occasional Frozen Shoppers** | 37,1% | Order paling sedikit, reorder ratio terendah (0,33) | Kampanye reaktivasi, bundling |
| **Snack Grabbers** | 6,7% | Keranjang terkecil (6,4 item), snacks dominan | Rekomendasi tambahan saat checkout, bundling |

**Insight utama:** Loyal Regulars hanya 20% customer tetapi menyumbang sekitar 53% dari seluruh order, jadi mempertahankan segmen ini adalah prioritas pertama.

![Heatmap segmen](images/segment_heatmap.png)

Detail temuan EDA, tabel profil lengkap, dan keterbatasan analisis ada di [FINDINGS.md](FINDINGS.md).

## Struktur Folder

```
customer-segmentation/
├── data/                  # CSV dataset (tidak di-upload ke GitHub)
├── images/                # Grafik hasil EDA dan segmentasi
├── notebooks/
│   ├── eda.ipynb          # Exploratory data analysis
│   └── segmentation.ipynb # Clustering dan profiling segmen
├── sql/
│   └── user_features.sql  # Query pembuat fitur per customer
├── FINDINGS.md            # Temuan dan rekomendasi lengkap
├── requirements.txt
└── README.md
```

## Cara Menjalankan

1. **Clone repo dan instal library**
   ```bash
   git clone https://github.com/criswincent/customer-segmentation.git
   cd customer-segmentation/customer-segmentation
   pip install -r requirements.txt
   ```

2. **Download dataset** dari Kaggle (link di atas), lalu taruh file berikut di folder `data/`:
   - `orders.csv`
   - `order_products__prior.csv`
   - `products.csv`
   - `departments.csv`

3. **Jalankan notebook secara berurutan** (dari folder `notebooks/`):
   1. `eda.ipynb`, bagian 1-5
   2. `segmentation.ipynb`, yang menyimpan `data/user_segments.csv` dan grafik segmen
   3. `eda.ipynb`, bagian 6 (visualisasi segmen)

   Query SQL dijalankan otomatis dari dalam notebook. Pembacaan file besar bisa memakan waktu sekitar 1 menit.

## Keterbatasan

- Skor silhouette sekitar 0,15, artinya segmen tidak terpisah tegas.
- Tidak ada data harga atau demografi, jadi segmen hanya berdasarkan perilaku.
- Arti kode hari tidak didokumentasikan, sehingga `weekend_share` bergantung pada asumsi.
- Rekomendasi belum diuji dengan A/B test.

## Langkah Lanjutan

- Membandingkan K-Means dengan Gaussian Mixture atau Hierarchical Clustering
- Menambah fitur perilaku lain
- Membuat dashboard dari `user_segments.csv`
- Merancang A/B test untuk rekomendasi prioritas
