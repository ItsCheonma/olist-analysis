SELECT DISTINCT order_status
FROM orders;

-- 1
-- Buat kolom kelompok_status dari order_status dengan CASE WHEN, lalu hitung jumlah pesanan per kelompok.
SELECT
	CASE
		WHEN order_status = 'delivered' THEN 'success'
		WHEN order_status IN ('canceled', 'unavailable') THEN 'failed'
		ELSE 'processing'
	END AS kelompok_status,
	COUNT(*) AS jumlah
FROM orders
WHERE order_status IS NOT NULL
GROUP BY kelompok_status;

-- 2
-- Hitung jumlah pesanan per bulan menggunakan DATE_TRUNC.
SELECT
	DATE_TRUNC('month', order_purchase_timestamp)::date AS months,
	COUNT(*) AS total_order
FROM orders
GROUP BY 1
ORDER BY 1;

-- 3
-- Hitung rata-rata lama pengiriman (hari) dari pembelian sampai barang sampai, hanya untuk pesanan 'delivered'.

SELECT
	ROUND(AVG(order_delivered_customer_date::date - order_purchase_timestamp::date), 2) AS avg_delivery_time_day
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- 4
-- Hitung persentase pesanan terlambat per tahun.
SELECT
	EXTRACT(YEAR FROM order_purchase_timestamp) AS year_delivery,
	COUNT(*) AS total_orders,
	SUM(CASE
			WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0
		END) AS total_late,
	ROUND(100.0 * SUM(
		CASE
			WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0
		END) / COUNT(*), 2) AS late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NUll
GROUP BY 1
ORDER BY 1;

-- 5
-- Kelompokkan pesanan berdasarkan hari dan cari hari dengan pesanan terbanyak.
WITH a AS (
	SELECT 
		TO_CHAR(order_purchase_timestamp, 'Day') AS day_name,
		COUNT(*) AS total_orders
	FROM orders
	GROUP BY 1
)
SELECT day_name, total_orders
FROM a
WHERE total_orders IN (
	SELECT MAX(total_orders)
	FROM a
);