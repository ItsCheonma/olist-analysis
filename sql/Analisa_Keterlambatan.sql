-- Analisis keterlambatan pengiriman

-- DEFINISI
-- 1.	Pesanan yang dianalisis mencakup pesanan dengan status 'delivered' dan 'tanggal sampai' ke tangan konsumen terisi.
-- 2.	Pesanan akan dikategorikan oleh 2 kriteria:
--			A.	Apabila 'tanggal sampai' melebihi 'tanggal estimasi', maka pesanan akan dikategorikan sebagai "PENGIRIMAN TERLAMBAT". (UKURAN UTAMA)
--			B.	Apabila lama pengiriman melebihi 23 hari (kelompok persentil 90), maka pesanan akan dikategorikan "PENGIRIMAN LAMBAT". (UKURAN PENDAMPING)
-- 3.	Keterlambatan akan dihitung dengan satuan hari kalender. Pesanan dihitung terlambat apabila selisih 'tanggal sampai' dan estimasinya
--		lebih dari 0, dengan kriteria berikut:
--			- Selisih 'tanggal sampai' dan estimasi negatif		-> lebih cepat.
--			- Selisih 'tanggal sampai' dan estimasi 0			-> tepat waktu
--			- Selisih 'tanggal sampai' dan estimasi 1 - 3 hari	-> sedikit terlambat
--			- Selisih 'tanggal sampai' dan estimasi 4 - 7 hari	-> terlambat sedang
--			- Selisih 'tanggal sampai' dan estimasi > 7 hari	-> sangat terlambat
-- 4. 	Data janggal akan terlebih dahulu dianalisa apakah data masuk akal. Jika iya, maka data tetap akan dimasukkan ke dalam hitungan.
--		Jika tidak, maka akan dikecualikan.
--		Temuan data janggal:
--			- Pesanan sampai sebelum dibeli: diperiksa, tidak ditemukan.
--			- Pesanan berstatus delivered tetapi 'tanggal sampai' kosong: 8 baris, dikecualikan.
--			- 23 pesanan dengan tanggal kurir setelah tanggal sampai: dipertahankan, dengan asumsi terlambat mengisi tanggal.
--			- 629 pesanan sampai 1 hari dan 1 pesanan sampai 0 hari: wajar, dipertahankan.
--			- Estimasi ekstrem [5 pesanan > 3 bulan | 30 pesanan > 2 bulan]: dipertahankan, dicatat sebagai batasan.
--			- Nilai pesanan ekstrem (nilai max): 188 hari terlambat, lama pengiriman 210 hari. Urutan waktu logis, dan estimasi wajar, dipertahankan sebagai kasus ekstrem nyata.
-- 5.	Unit analisis berupa pesanan, bukan barang.
-- 6.	Estimasi platform cenderung longgar, dengan persentase pesanan yang datang lebih cepat dari estimasi mencapai hampir 92%,
-- 		sehingga persentase keterlambatan sebesar 6.77% tidak otomatis berarti performa pengiriman baik.
-- 7.	Keterlambatan akan dikelompokkan per bulan berdasarkan bulan pesanan dibuat. Hal ini bertujuan untuk mencari penyebab keterlambatan (contoh: kategori dan musim).
-- 8.	Pesanan yang dibuat di akhir periode dataset kemungkinan memiliki jumlah data perhitungan lebih sedikit, dengan asumsi pesanan yang terlambat belum sampai tujuan,
--		alhasil data 'tanggal sampai' belum terisi dan data seperti ini tersisihkan (lihat kembali Definisi no. 1).

-- SANITY CHECK
-- 1. Total data yang dianalisa: 96,470.
-- 2. Total pesanan sampai tepat waktu: 1,292 (1.34% dari total).
-- 3. Total pesanan sampai lebih cepat: 88,644 (91.89% dari total).
-- 4. Total pesanan sampai terlambat: 6,534 (6.77% dari total).
-- 5. Sebaran keterlambatan [Min, rata-rata, median, persentil(75, 90, 95), max]: 1 hari | 10.62 hari | 7 hari | 13 hari | 22 hari | 31 hari | 188 hari
-- 6. Sebaran pengiriman [Min, rata-rata, median, persentil(75, 90, 95, 99), max]: 0 hari (same day) | 12.5 hari | 10 hari | 16 hari | 23 hari | 29 hari | 46 hari | 210 hari
-- 7. Dari 6,534 pesanan terlambat, sejumlah 43.80% di antaranya terlambat lebih dari 7 hari. Hal ini mengindikasikan bahwa keterlambatan yang terjadi cenderung parah.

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
WITH shipping_gap AS (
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
			WHEN gap < 0 THEN '1. faster delivered'
			WHEN gap = 0 THEN '2. in time'
			WHEN gap <= 3 THEN '3. a little late'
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
		WHEN late_category = '1. faster delivered' OR late_category = '2. in time' THEN NULL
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
		TO_CHAR(order_purchase_timestamp, 'YYYY-MM') as month_names
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT
	month_names,
	COUNT(*) AS total_order,
	COUNT(*) FILTER(WHERE gap > 0) AS total_late,
	ROUND(100.0 * COUNT(*) FILTER(WHERE gap > 0) / COUNT(*), 2) AS late_pct
FROM shipping
GROUP BY month_names
ORDER BY month_names;














