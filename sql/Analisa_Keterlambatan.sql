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

-- SANITY CHECK
-- 1. Total data yang dianalisa: 96,470.
-- 2. Total pesanan sampai tepat waktu: 1,292 (1.34% dari total).
-- 3. Total pesanan sampai lebih cepat: 88,644 (91.89% dari total).
-- 4. Total pesanan sampai terlambat: 6,534 (6.77% dari total).
-- 5. Sebaran keterlambatan [Min, rata-rata, median, persentil(75, 90, 95), max]: 1 hari | 10.62 hari | 7 hari | 13 hari | 22 hari | 31 hari | 188 hari
-- 6. Sebaran pengiriman [Min, rata-rata, median, persentil(75, 90, 95, 99), max]: 0 hari (same day) | 12.5 hari | 10 hari | 16 hari | 23 hari | 29 hari | 46 hari | 210 hari

-- Hitung total pesanan yang dianalisa (status pesanan 'delivered' & 'tanggal sampai' terisi)
SELECT COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- Hitung jumlah pesanan tepat waktu
WITH selisih_estimasi_pengiriman AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS selisih
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT COUNT(*) AS total_in_time
FROM selisih_estimasi_pengiriman
WHERE selisih = 0;

-- Hitung jumlah pesanan lebih cepat
WITH selisih_estimasi_pengiriman AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS selisih
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT COUNT(*) AS total_faster
FROM selisih_estimasi_pengiriman
WHERE selisih < 0;

-- Menampilkan pesanan dengan keterlambatan 188 hari
WITH selisih_estimasi_pengiriman AS (
	SELECT	order_purchase_timestamp,
			order_estimated_delivery_date,
			order_delivered_customer_date,
			order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS selisih_keterlambatan
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT *
FROM selisih_estimasi_pengiriman
WHERE selisih_keterlambatan = 188;

-- Menampilkan pesanan dengan lama pengiriman 210 hari
WITH selisih_pengiriman AS (
	SELECT	order_purchase_timestamp,
			order_estimated_delivery_date,
			order_delivered_customer_date,
			order_delivered_customer_date::DATE - order_purchase_timestamp::DATE AS selisih_pengiriman
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT *
FROM selisih_estimasi_pengiriman
WHERE selisih_pengiriman = 210;

-- Hitung jumlah pesanan terlambat, persentasenya, dan sebarannya
WITH selisih_estimasi_pengiriman AS (
	SELECT order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE AS selisih
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT	COUNT(*) AS total_orders,
		COUNT(*) FILTER(WHERE selisih > 0) AS total_late,
		ROUND(100.0 * COUNT(*) FILTER(WHERE selisih > 0) / COUNT(*), 2) AS late_pct,
		MIN(selisih) FILTER(WHERE selisih > 0) AS min_late,
		ROUND(AVG(selisih) FILTER(WHERE selisih > 0), 2) AS avg_late,
		ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY selisih) FILTER(WHERE selisih > 0))::NUMERIC, 2) AS median_late,
		ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY selisih) FILTER(WHERE selisih > 0))::NUMERIC, 2) AS percentile75_late,
		ROUND((PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY selisih) FILTER(WHERE selisih > 0))::NUMERIC, 2) AS percentile90_late,
		ROUND((PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY selisih) FILTER(WHERE selisih > 0))::NUMERIC, 2) AS percentile95_late,
		MAX(selisih) FILTER(WHERE selisih > 0) AS max_late
FROM selisih_estimasi_pengiriman;

-- Hitung sebaran lama pengiriman sebenarnya
WITH selisih_pengiriman AS (
	SELECT order_delivered_customer_date::DATE - order_purchase_timestamp::DATE AS selisih
	FROM orders
	WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
)
SELECT	COUNT(*) AS total_orders,
		MIN(selisih) AS min_deliv_day,
		ROUND(AVG(selisih), 2) AS avg_deliv_day,
		ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY selisih)::NUMERIC, 2) AS median_deliv_day,
		ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY selisih)::NUMERIC, 2) AS percentile75_deliv_day,
		ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY selisih)::NUMERIC, 2) AS percentile90_deliv_day,
		ROUND(PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY selisih)::NUMERIC, 2) AS percentile95_deliv_day,
		ROUND(PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY selisih)::NUMERIC, 2) AS percentile99_deliv_day,
		MAX(selisih) AS max_deliv_day
FROM selisih_pengiriman;






















