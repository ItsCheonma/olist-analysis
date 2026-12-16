-- Catatan membaca hasil:
-- * Sel NULL = belum teramati (data Olist berakhir sekitar Agustus 2018), bukan retensi 0%.
-- * Cohort 2016-09, 2016-10, 2016-12 sangat kecil (1-262 pelanggan), jangan ditafsirkan.
-- * FIRST_VALUE dipakai sebagai cohort_size: baris month_index = 0 selalu ada di tiap cohort.

-- Cohort month: bulan pembelian pertama
-- Month index: bulan ke-n setelah bulan pembelian pertama (month index 0 = cohort month)
-- Retention percentage: berapa persen pelanggan dari suatu cohort month yang kembali belanja di month index ke-n

-- Langkah membuat cohort analysis:
-- 1. Kelompokkan setiap tanggal menjadi bulan & tahun (Contoh: [2026-12-01, 2026-12-03] -> kelompok 2026-12). ==> sebut saja order_months
-- 2. Pasangkan setiap pepesanan berdasarkan unique id konsumen dan bulan pembeliannya. ==> otomatis saat memanggil kolom unique id + order_months
-- 3. Cari bulan pertama tiap konsumen belanja (ibarat angkatan masuk kampus). ==> Hasilnya menjadi cohort_month.
-- 4. Cari month index pembelian setiap konsumen. ==> menjadi month_index
--	  Cara hitung index jika berbeda tahun beli -> (tahun pembelian ke-n - tahun pembelian pertama) * 12 + (bulan pembelian ke-n - bulan pembelian pertama)
--	  => satuannya bulan, makanya dikali 12.
-- 5. Hitung total konsumen di setiap month index. ==> disebut cohort_counts
-- 6. Hitung total pelanggan di setiap cohort_month. ==> menjadi cohort_size
-- 7. Hitung retention% -> 100 * cohort_count / cohort_size. ==> menjadi retention_pct untuk 1 kolom.
-- 8. Buat matriksnya dengan pivot table. Ambil 1 pasangan (cohort_month, month_index) untuk 1 baris.

WITH months AS(				-- Mengambil unique id tiap pelanggan beserta bulan tiap pembelian.
	SELECT	c.customer_unique_id,
			DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_months
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohort AS(				-- Mencari bulan pembelian pertama tiap pelanggan.
	SELECT	customer_unique_id,
			MIN(order_months) AS cohort_months
	FROM months
	GROUP BY customer_unique_id
), cohort_data AS(			-- Menghitung month index setiap pembelian untuk setiap unique id.
	SELECT	m.customer_unique_id,
			c.cohort_months,
			m.order_months,
			(EXTRACT(YEAR FROM m.order_months) - EXTRACT(YEAR FROM c.cohort_months)) * 12
				+ (EXTRACT(MONTH FROM m.order_months) - EXTRACT(MONTH FROM c.cohort_months))
			AS month_index
	FROM cohort c
	JOIN months m
		ON m.customer_unique_id = c.customer_unique_id
), customer_per_month AS(	-- Menghitung total unique id di setiap month index.
	SELECT	cohort_months,
			month_index,
			COUNT(DISTINCT customer_unique_id) AS cohort_counts
	FROM cohort_data
	GROUP BY cohort_months, month_index
), retention AS(			-- Menghitung retensi.
	SELECT	cohort_months,
			month_index,
			cohort_counts,
			ROUND(100.0 * cohort_counts
				/ FIRST_VALUE(cohort_counts) OVER(		-- Menghitung cohort size
					PARTITION BY cohort_months
					ORDER BY month_index), 2
			) AS retention_pct
	FROM customer_per_month
)
SELECT	cohort_months,
		MAX(CASE WHEN month_index = 0 THEN retention_pct END) AS m0,
		MAX(CASE WHEN month_index = 1 THEN retention_pct END) AS m1,
		MAX(CASE WHEN month_index = 2 THEN retention_pct END) AS m2,
		MAX(CASE WHEN month_index = 3 THEN retention_pct END) AS m3,
		MAX(CASE WHEN month_index = 4 THEN retention_pct END) AS m4,
		MAX(CASE WHEN month_index = 5 THEN retention_pct END) AS m5,
		MAX(CASE WHEN month_index = 6 THEN retention_pct END) AS m6
FROM retention
GROUP BY cohort_months
ORDER BY cohort_months;


--		##REPEAT PURCHASE RATE##
WITH months AS(
	SELECT	c.customer_unique_id,
			DATE_TRUNC('month', o.order_purchase_timestamp) AS order_months
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
), cohort AS(
	SELECT	customer_unique_id,
			MIN(order_months) AS cohort_months,
			COUNT(*) AS total_orders			--	-> jumlah pembelian per unique id pelanggan
	FROM months
	GROUP BY customer_unique_id
)
SELECT	COUNT(*) AS cohort_size,				--	-> jumlah pelanggan di tiap cohort month
		SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customer,
		ROUND(100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
			/ COUNT(*), 2
		) AS repeat_purchase_rate
FROM cohort;

-- Persentase pelanggan di bulan index ke-1
WITH months AS(				-- Mengambil unique id tiap pelanggan beserta bulan tiap pembelian.
	SELECT	c.customer_unique_id,
			DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_months
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohort AS(				-- Mencari bulan pembelian pertama tiap pelanggan.
	SELECT	customer_unique_id,
			MIN(order_months) AS cohort_months
	FROM months
	GROUP BY customer_unique_id
), cohort_data AS(			-- Menghitung month index setiap pembelian untuk setiap unique id.
	SELECT	m.customer_unique_id,
			c.cohort_months,
			m.order_months,
			(EXTRACT(YEAR FROM m.order_months) - EXTRACT(YEAR FROM c.cohort_months)) * 12
				+ (EXTRACT(MONTH FROM m.order_months) - EXTRACT(MONTH FROM c.cohort_months))
			AS month_index
	FROM cohort c
	JOIN months m
		ON m.customer_unique_id = c.customer_unique_id
), customer_per_month AS(	-- Menghitung total unique id di setiap month index.
	SELECT	cohort_months,
			month_index,
			COUNT(DISTINCT customer_unique_id) AS cohort_counts
	FROM cohort_data
	GROUP BY cohort_months, month_index
), retention AS(			-- Menghitung retensi.
	SELECT	cohort_months,
			month_index,
			cohort_counts,
			ROUND(100.0 * cohort_counts
				/ FIRST_VALUE(cohort_counts) OVER(		-- Menghitung cohort size
					PARTITION BY cohort_months
					ORDER BY month_index), 2
			) AS retention_pct
	FROM customer_per_month
)
SELECT	SUM(cohort_counts) FILTER(WHERE month_index = 0) AS total_m0,
		SUM(cohort_counts) FILTER(WHERE month_index = 1) AS total_m1,
		ROUND(100.0 * SUM(cohort_counts) FILTER(WHERE month_index = 1)
			/ SUM(cohort_counts) FILTER(WHERE month_index = 0), 2
		) AS m1_pct
FROM retention
WHERE cohort_months BETWEEN '2017-01-01' AND '2018-07-01'