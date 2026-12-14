-- 1. Gabungkan table orders dan customers, filter order_status = 'delivered', dan tampilkan
--	  customer_unique_id serta bulan pembelian.
SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
FROM orders o
JOIN customers c
	ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'

-- 2. Cari bulan pembelian paling awal untuk setiap customer.
WITH months AS(
	SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
)
SELECT customer_unique_id, MIN(month_order) AS cohort_month
FROM months
GROUP BY customer_unique_id;

-- 3. Gabungkan CTE months dan query nomor 2 (namai cohorts) lewat customer_unique_id, lalu hitung month index
--	  dengan cara mencari selisih bulan antara month_order dan cohort_month. Tampilkan customer_unique_id,
--	  cohort_month, month_order, dan month_index.
WITH months AS(
	SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohorts AS(
	SELECT customer_unique_id, MIN(month_order) AS cohort_month
	FROM months
	GROUP BY customer_unique_id
)
SELECT	m.customer_unique_id,
		c.cohort_month,
		m.month_order,
		(EXTRACT(YEAR FROM m.month_order) - EXTRACT(YEAR FROM c.cohort_month)) * 12
			+ (EXTRACT(MONTH FROM m.month_order) - EXTRACT(MONTH FROM c.cohort_month)) AS month_index
FROM months m
JOIN cohorts c
	ON c.customer_unique_id = m.customer_unique_id;

-- 4. Hitung jumlah pelanggan per cohort (beri alias total_customer), kelompokkan berdasarkan cohort_month dan month_index,
--	  urutkan berdasarkan cohort_month dan month_index.
WITH months AS(
	SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohorts AS(
	SELECT customer_unique_id, MIN(month_order) AS cohort_month
	FROM months
	GROUP BY customer_unique_id
), cohort_data AS(
	SELECT	m.customer_unique_id,
			c.cohort_month,
			m.month_order,
			(EXTRACT(YEAR FROM m.month_order) - EXTRACT(YEAR FROM c.cohort_month)) * 12
				+ (EXTRACT(MONTH FROM m.month_order) - EXTRACT(MONTH FROM c.cohort_month)) AS month_index
	FROM months m
	JOIN cohorts c
		ON c.customer_unique_id = m.customer_unique_id
)
SELECT	cohort_month,
		month_index,
		COUNT(DISTINCT customer_unique_id) AS total_customer
FROM cohort_data
GROUP BY cohort_month, month_index
ORDER BY cohort_month, month_index;

-- 5. Hitung ukuran cohort month (month_index = 0).
WITH months AS(
	SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohorts AS(
	SELECT customer_unique_id, MIN(month_order) AS cohort_month
	FROM months
	GROUP BY customer_unique_id
), cohort_data AS(
	SELECT	m.customer_unique_id,
			c.cohort_month,
			m.month_order,
			(EXTRACT(YEAR FROM m.month_order) - EXTRACT(YEAR FROM c.cohort_month)) * 12
				+ (EXTRACT(MONTH FROM m.month_order) - EXTRACT(MONTH FROM c.cohort_month)) AS month_index
	FROM months m
	JOIN cohorts c
		ON c.customer_unique_id = m.customer_unique_id
), cohort_counts AS(
	SELECT	cohort_month,
			month_index,
			COUNT(DISTINCT customer_unique_id) AS total_customer
	FROM cohort_data
	GROUP BY cohort_month, month_index
)
SELECT	cohort_month,
		FIRST_VALUE(total_customer)
			OVER(
				PARTITION BY cohort_month
				ORDER BY month_index
			) AS cohort_size
FROM cohort_counts
ORDER BY cohort_month;

-- 6. Hitung persentase retensi (retention percentage) menggunakan cohort_size
WITH months AS(
	SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohorts AS(
	SELECT customer_unique_id, MIN(month_order) AS cohort_month
	FROM months
	GROUP BY customer_unique_id
), cohort_data AS(
	SELECT	m.customer_unique_id,
			c.cohort_month,
			m.month_order,
			(EXTRACT(YEAR FROM m.month_order) - EXTRACT(YEAR FROM c.cohort_month)) * 12
				+ (EXTRACT(MONTH FROM m.month_order) - EXTRACT(MONTH FROM c.cohort_month)) AS month_index
	FROM months m
	JOIN cohorts c
		ON c.customer_unique_id = m.customer_unique_id
), cohort_counts AS(
	SELECT	cohort_month,
			month_index,
			COUNT(DISTINCT customer_unique_id) AS total_customer
	FROM cohort_data
	GROUP BY cohort_month, month_index
)
SELECT	cohort_month,
		month_index,
		total_customer,
		ROUND(100.0 * total_customer /
			FIRST_VALUE(total_customer) OVER(
				PARTITION BY cohort_month
				ORDER BY month_index
			), 2
		) AS retention_pct
FROM cohort_counts
ORDER BY cohort_month, month_index;

-- 6. Buat matriks cohort berdasarkan cohort_month untuk month_index. Urutkan berdasarkan cohort_month.
WITH months AS(
	SELECT c.customer_unique_id, DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS month_order
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
	WHERE o.order_status = 'delivered'
), cohorts AS(
	SELECT customer_unique_id, MIN(month_order) AS cohort_month
	FROM months
	GROUP BY customer_unique_id
), cohort_data AS(
	SELECT	m.customer_unique_id,
			c.cohort_month,
			m.month_order,
			(EXTRACT(YEAR FROM m.month_order) - EXTRACT(YEAR FROM c.cohort_month)) * 12
				+ (EXTRACT(MONTH FROM m.month_order) - EXTRACT(MONTH FROM c.cohort_month)) AS month_index
	FROM months m
	JOIN cohorts c
		ON c.customer_unique_id = m.customer_unique_id
), cohort_counts AS(
	SELECT	cohort_month,
			month_index,
			COUNT(DISTINCT customer_unique_id) AS total_customer
	FROM cohort_data
	GROUP BY cohort_month, month_index
), retention AS(
	SELECT	cohort_month,
			month_index,
			total_customer,
			ROUND(100.0 * total_customer /
				FIRST_VALUE(total_customer) OVER(
					PARTITION BY cohort_month
					ORDER BY month_index
				), 2
			) AS retention_pct
	FROM cohort_counts
)
SELECT	cohort_month,
		MAX(CASE WHEN month_index = 0 THEN retention_pct END) AS m0,
		MAX(CASE WHEN month_index = 1 THEN retention_pct END) AS m1,
		MAX(CASE WHEN month_index = 2 THEN retention_pct END) AS m2,
		MAX(CASE WHEN month_index = 3 THEN retention_pct END) AS m3,
		MAX(CASE WHEN month_index = 4 THEN retention_pct END) AS m4,
		MAX(CASE WHEN month_index = 5 THEN retention_pct END) AS m5,
		MAX(CASE WHEN month_index = 6 THEN retention_pct END) AS m6
FROM retention
GROUP BY cohort_month
ORDER BY cohort_month;















