-- Analisis keterlambatan pengiriman

-- DEFINITION
-- 1.	Pesanan yang dianalisis mencakup pesanan dengan status 'delivered' dan 'tanggal sampai' ke tangan konsumen terisi.
-- 2.	Ambang batas jumlah pesanan per-bulan adalah 500 pesanan. Bulan dengan jumlah pesanan kurang dari ambang batas tidak digunakan untuk kesimpulan,
--		karena 1 pesanan akan menggeser persentase lebih dari 0.2 poin.
-- 3.	Pesanan akan dikategorikan oleh 2 kriteria:
--			A.	Apabila 'tanggal sampai' melebihi 'tanggal estimasi', maka pesanan akan dikategorikan sebagai "PENGIRIMAN TERLAMBAT". (UKURAN UTAMA)
--			B.	Apabila lama pengiriman melebihi 23 hari (kelompok persentil 90), maka pesanan akan dikategorikan "PENGIRIMAN LAMBAT". (UKURAN PENDAMPING)
-- 4.	Keterlambatan akan dihitung dengan satuan hari kalender. Pesanan dihitung terlambat apabila selisih 'tanggal sampai' dan estimasinya
--		lebih dari 0, dengan kriteria berikut:
--			- Selisih 'tanggal sampai' dan estimasi negatif		-> early.
--			- Selisih 'tanggal sampai' dan estimasi 0			-> in time.
--			- Selisih 'tanggal sampai' dan estimasi 1 - 3 hari	-> slightly late.
--			- Selisih 'tanggal sampai' dan estimasi 4 - 7 hari	-> moderately late.
--			- Selisih 'tanggal sampai' dan estimasi > 7 hari	-> very late.
-- 5. 	Data janggal akan terlebih dahulu dianalisa apakah data masuk akal. Jika iya, maka data tetap akan dimasukkan ke dalam hitungan.
--		Jika tidak, maka akan dikecualikan.
--		Temuan data janggal:
--			- Pesanan sampai sebelum dibeli: diperiksa, tidak ditemukan.
--			- Pesanan berstatus delivered tetapi 'tanggal sampai' kosong: 8 baris, dikecualikan.
--			- 23 pesanan dengan tanggal kurir setelah tanggal sampai: dipertahankan, dengan asumsi terlambat mengisi tanggal.
--			- 629 pesanan sampai 1 hari dan 1 pesanan sampai 0 hari: wajar, dipertahankan.
--			- Estimasi ekstrem [5 pesanan > 3 bulan | 30 pesanan > 2 bulan]: dipertahankan, dicatat sebagai batasan.
--			- Nilai pesanan ekstrem (nilai max): 188 hari terlambat, lama pengiriman 210 hari. Urutan waktu logis, dan estimasi wajar, dipertahankan sebagai
--			  kasus ekstrem nyata.
-- 6.	Unit analisis berupa satuan pesanan dan kategori, bukan barang.
-- 7.	Keterlambatan akan dikelompokkan per bulan berdasarkan bulan pesanan dibuat. Hal ini bertujuan untuk mencari penyebab keterlambatan (contoh: kategori dan musim).
-- 8.	Jumlah keterlambatan setiap kategori akan dihitung berdasarkan pesanan yang memuat kategori tersebut. Namun, hal ini menyebabkan jumlah data akan
--		melebihi jumlah pesanan.
-- 9.	Ambang batas pesanan per kategori mengacu pada Definition no. 2, hanya kategori dengan minimal jumlah pesanan 500, dengan alasan yang sama.

-- SANITY CHECK
-- 1.	Total data yang dianalisa: 96,470.
-- 2.	Total pesanan sampai tepat waktu: 1,292 (1.34% dari total).
-- 3.	Total pesanan sampai lebih cepat: 88,644 (91.89% dari total).
-- 4.	Total pesanan sampai terlambat: 6,534 (6.77% dari total).
-- 5.	Sebaran keterlambatan [Min, rata-rata, median, persentil(75, 90, 95), max]: 1 hari | 10.62 hari | 7 hari | 13 hari | 22 hari | 31 hari | 188 hari
-- 6.	Sebaran pengiriman [Min, rata-rata, median, persentil(75, 90, 95, 99), max]: 0 hari | 12.5 hari | 10 hari | 16 hari | 23 hari | 29 hari | 46 hari | 210 hari
-- 7.	Total pesanan berbasis kategori: 97,268.
-- 8.	Total pesanan terlambat berbasi kategori: 6,551.
-- 9.	Total pesanan multi-kategori: 798.

-- LIMITATION
-- 1.	Bias pada bulan akhir belum diperiksa. Pesanan yang dibuat mendekati akhir periode dan belum sampai tidak ikut terhitung, dengan asumsi pesanan yang terlambat
--		belum sampai tujuan, alhasil data 'tanggal sampai' belum terisi dan data seperti ini tersisihkan (lihat kembali Definition no. 1), sehingga persentase keterlambatan
--		di bulan-bulan akhir bisa lebih rendah dari kenyataan. Sebagai indikasi awal, volume dan persentase [2018-08] (6,351 pesanan | 6.19%) sebanding dengan
--		bulan-bulan lain di atas ambang.
-- 2.	Pesanan pada bulan [2016-09, 2016-10, 2016-12] memiliki data pesanan di bawah ambang batas (masing-masing berjumlah 1, 265, 1), dan bulan [2016-11] tidak
--		muncul karena tidak memiliki data pesanan.
-- 3.	

-- FINDINGS
-- 1.	Dari 6,534 pesanan terlambat, sejumlah 43.80% di antaranya terlambat lebih dari 7 hari. Hal ini mengindikasikan bahwa keterlambatan yang terjadi cenderung parah.
-- 2.	Estimasi platform cenderung longgar, dengan persentase pesanan yang datang lebih cepat dari estimasi mencapai hampir 92%,
-- 		sehingga persentase keterlambatan sebesar 6.77% tidak otomatis berarti performa pengiriman baik.
-- 3.	Bulan dengan jumlah pesanan terlambat paling adalah 2018-03 (1,328 pesanan, 18.96%), 2018-02 (926 pesanan, 14.13%), 2017-11 (904 pesanan, 12.40%).
--		Pada 2017-11, lonjakan keterlambatan terjadi bersamaan dengan lonjakan pesanan, sedangkan 2018-02 dan 2018-03 tidak terjadi pelonjakan volume.
-- 4.	Persentase keterlambatan antar-kategori relatif seragam. Pada 26 kategori dengan minimal 500 pesanan (92% dari seluruh pesanan), persentase terlambat berkisar 4.32%
--		(luggage_accessories) sampai 8.05% (office_furniture dan baby), dibanding rata-rata sekitar 6.7%. Tidak ada kategori besar yang menyimpang jauh dari rata-rata.
-- 5.	Kategori dengan jumlah pesanan terlambat terbanyak ditentukan oleh volumenya, bukan oleh masalah khusus kategori itu.
--		bed_bath_table (689 pesanan terlambat) dan health_beauty (649 pesanan terlambat) menyumbang masing-masing sekitar 10.5% dan 9.9% dari seluruh pesanan terlambat,
--		hanya sedikit di atas porsi pesanannya (9.5% dan 8.9%).
-- 6.	Selisih sekitar 1 poin di atas rata-rata belum tentu bermakna pada kategori berukuran ribuan pesanan. baby (2,809, 8.05% terlambat) lebih layak disebut kandidat
--		dibanding office_furniture (1,254 pesanan, 8.05% terlambat) karena datanya lebih banyak. Keduanya perlu diselidiki lebih lanjut sebelum disebut bermasalah.
-- 7.	Kategori di bawah ambang batas 500 pesanan tidak dipakai untuk kesimpulan. Persentase tertinggi justru muncul di kategori kecil,
--		seperti furniture_mattress_and_upholstery (13.51% dari 37 pesanan) dan home_comfort_2 (12.5% dari 24 pesanan), dengan satu pesanan terlambat menggeser persentase
--		lebih dari 2.5 poin

-- CONCLUSION (dugaan, belum diuji)
--		Keterlambatan tersebar relatif merata di semua kategori, sejalan dengan pola bulanan yang menyentuh seluruh platform.
--		Hal ini mengarah pada penyebab sistemik (misalnya logistik atau pembuatan estimasi), bukan masalah satu kategori.

-- Hitung total pesanan yang dianalisa (status pesanan 'delivered' & 'tanggal sampai' terisi)
SELECT COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- Hitung jumlah pesanan tepat waktu
WITH shipping_estimate_gap AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT COUNT(*) AS total_in_time
FROM shipping_estimate_gap
WHERE gap = 0;

-- Hitung jumlah pesanan lebih cepat
WITH shipping_estimate_gap AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT COUNT(*) AS total_faster
FROM shipping_estimate_gap
WHERE gap < 0;

-- Menampilkan pesanan dengan keterlambatan 188 hari
WITH shipping_estimate_gap AS (
	SELECT	order_purchase_timestamp,
			order_estimated_delivery_date,
			order_delivered_customer_date,
			order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS delay_gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT *
FROM shipping_estimate_gap
WHERE delay_gap = 188;

-- Menampilkan pesanan dengan lama pengiriman 210 hari
WITH shipping_gap AS(
	SELECT	order_purchase_timestamp,
			order_estimated_delivery_date,
			order_delivered_customer_date,
			order_delivered_customer_date::DATE - order_purchase_timestamp::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT *
FROM shipping_gap
WHERE gap = 210;

-- Hitung jumlah pesanan terlambat, persentasenya, dan sebarannya
WITH shipping_estimate_gap AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT	COUNT(*) AS total_orders,
		COUNT(*) FILTER(WHERE gap > 0) AS total_late,
		ROUND(100.0 * COUNT(*) FILTER(WHERE gap > 0) / COUNT(*), 2) AS late_pct,
		MIN(gap) FILTER(WHERE gap > 0) AS min_late,
		ROUND(AVG(gap) FILTER(WHERE gap > 0), 2) AS avg_late,
		ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY gap) FILTER(WHERE gap > 0))::NUMERIC, 2) AS median_late,
		ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY gap) FILTER(WHERE gap > 0))::NUMERIC, 2) AS percentile75_late,
		ROUND((PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY gap) FILTER(WHERE gap > 0))::NUMERIC, 2) AS percentile90_late,
		ROUND((PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY gap) FILTER(WHERE gap > 0))::NUMERIC, 2) AS percentile95_late,
		MAX(gap) FILTER(WHERE gap > 0) AS max_late
FROM shipping_estimate_gap;

-- Hitung sebaran lama pengiriman sebenarnya
WITH shipping_gap AS (
	SELECT order_delivered_customer_date::DATE - order_purchase_timestamp::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT	COUNT(*) AS total_orders,
		MIN(gap) AS min_deliv_day,
		ROUND(AVG(gap), 2) AS avg_deliv_day,
		ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY gap)::NUMERIC, 2) AS median_deliv_day,
		ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY gap)::NUMERIC, 2) AS percentile75_deliv_day,
		ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY gap)::NUMERIC, 2) AS percentile90_deliv_day,
		ROUND(PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY gap)::NUMERIC, 2) AS percentile95_deliv_day,
		ROUND(PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY gap)::NUMERIC, 2) AS percentile99_deliv_day,
		MAX(gap) AS max_deliv_day
FROM shipping_gap;

-- Mengelompokkan pesanan berdasarkan tingkat keparahan
WITH shipping_estimate_gap AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
), category AS (
	SELECT
		CASE
			WHEN gap < 0 THEN '1. early'
			WHEN gap = 0 THEN '2. in time'
			WHEN gap <= 3 THEN '3. slightly late'
			WHEN gap <= 7 THEN '4. moderately late'
			ELSE '5. very late'
		END AS late_category,
		gap
	FROM shipping_estimate_gap
)
SELECT
	late_category,
	COUNT(late_category) AS total,
	ROUND(100.0 * COUNT(late_category)/ (
		SELECT COUNT(*)
		FROM shipping_estimate_gap
	), 2) AS pct_from_total,
	CASE
		WHEN late_category = '1. early' OR late_category = '2. in time' THEN NULL
		ELSE ROUND(100.0 * COUNT(late_category) FILTER(WHERE gap > 0) / (
			SELECT COUNT(*)
			FROM category
			WHERE gap > 0
		), 2)
	END AS pct_from_late
FROM category
GROUP BY late_category
ORDER BY late_category;

-- Menghitung keterlambatan dan mengkategorikan berdasarkan bulan pembelian
WITH shipping AS (
	SELECT
		order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS gap,
		TO_CHAR(order_purchase_timestamp, 'YYYY-MM') as month_names,
		order_delivered_customer_date::DATE - order_purchase_timestamp::DATE AS delivery_days,
		order_estimated_delivery_date::DATE - order_purchase_timestamp::DATE AS estimate_days
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT
	month_names,
	COUNT(*) AS total_orders,
	COUNT(*) FILTER(WHERE gap > 0) AS total_late,
	ROUND(100.0 * COUNT(*) FILTER(WHERE gap > 0) / COUNT(*), 2) AS late_pct,
	CASE
		WHEN COUNT(*) >= 500 THEN 'fair' ELSE 'low'
	END AS quantity,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_days) AS median_delivery_days,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY estimate_days) AS median_estimate_days
FROM shipping
GROUP BY month_names
ORDER BY total_late DESC
LIMIT 1;

-- Menghitung jumlah keterlambatan dan mengkategorikan berdasarkan kategori item
WITH shipping_estimate_gap AS (
	SELECT order_id, order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS gap
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
), products_english AS (
	SELECT
		p.product_id,
		COALESCE(pt.product_category_name_english, p.product_category_name, 'uncategorized') AS category_name
	FROM products p
	LEFT JOIN product_category_name_translation pt
		ON p.product_category_name = pt.product_category_name
), category AS (
	SELECT
		oi.order_id,
		COALESCE(p.category_name, 'uncategorized') AS product_category
	FROM order_items oi
	LEFT JOIN products_english p
		ON oi.product_id = p.product_id
)
SELECT
	c.product_category,
	COUNT(DISTINCT s.order_id) AS total_orders,
	COUNT(DISTINCT s.order_id) FILTER(WHERE s.gap > 0) AS total_late,
	ROUND(100.0 * COUNT(DISTINCT s.order_id) FILTER(WHERE s.gap > 0) / COUNT(DISTINCT s.order_id), 2) AS late_pct,
	CASE
		WHEN COUNT(DISTINCT s.order_id) >= 500 THEN 'fair' ELSE 'low'
	END AS quantity
FROM shipping_estimate_gap s
JOIN category c
	ON s.order_id = c.order_id
GROUP BY c.product_category
ORDER BY quantity, late_pct DESC;

-- Menghitung kategori dengan revenue terbesar by revenue
WITH product_translation AS(
	SELECT pt.product_category_name_english AS product_category, p.product_id
	FROM products p
	JOIN product_category_name_translation pt
		ON pt.product_category_name = p.product_category_name
)
SELECT	pt.product_category,
		SUM(oi.price) AS revenue,
		ROUND(100.0 * SUM(oi.price) / SUM(SUM(oi.price)) OVER(), 2) revenue_pct
FROM order_items oi
JOIN product_translation pt
	ON pt.product_id = oi.product_id
JOIN orders o
	ON o.order_id = oi.order_id
WHERE order_status = 'delivered'
GROUP by pt.product_category
ORDER BY revenue DESC
LIMIT 1;









