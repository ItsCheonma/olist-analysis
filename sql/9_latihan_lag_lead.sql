-- 1. Hitung jumlah pesanan per bulan, lalu tambahkan kolom baru untuk jumlah pesanan bulan sebelumnya. [Clue: gunakan LAG & OVER]
WITH month_CTE AS(
	SELECT	TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS order_months,
			COUNT(order_id) AS total_orders
	FROM orders
	GROUP BY order_months
)
SELECT	order_months,
		total_orders,
		LAG(total_orders) OVER(ORDER BY order_months) AS previous_month_order
FROM month_CTE;

-- 2. Hitung revenue per bulan, lalu tambahkan kolom baru untuk revenue bulan sebelumnya.
WITH monthly_revenue AS(
	SELECT	TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS order_months,
			SUM(oi.price) AS revenue
	FROM orders o
	JOIN order_items oi
		ON oi.order_id = o.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY order_months
)
SELECT	order_months,
		revenue,
		LAG(revenue) OVER(ORDER BY order_months) AS previous_month_revenue
FROM monthly_revenue
ORDER BY order_months;

-- 3. Hitung Selisih dan % growth bulanan
WITH monthly_revenue AS (
	SELECT	TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS order_months,
			SUM(oi.price) AS revenue
	FROM orders o
	JOIN order_items oi
		ON oi.order_id = o.order_id
	WHERE order_status = 'delivered'
	GROUP BY order_months
), revenue_with_lag AS(
	SELECT	order_months,
			revenue,
			LAG(revenue) OVER(ORDER BY order_months) AS previous_month_revenue
	FROM monthly_revenue
)
SELECT	order_months,
		revenue,
		previous_month_revenue,
		revenue - previous_month_revenue AS revenue_difference,
		ROUND(100.0 * (
			revenue - previous_month_revenue
			) / previous_month_revenue, 2
		) AS growth_pct
FROM revenue_with_lag
ORDER BY order_months;

-- 4. Hitung running total revenue
WITH monthly_revenue AS(
	SELECT	TO_CHAR(o.order_purchase_timestamp, 'YYYY-MM') AS order_months,
			SUM(oi.price) AS revenue
	FROM orders o
	JOIN order_items oi
		ON oi.order_id = o.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY order_months
), revenue_with_lag AS(
	SELECT	order_months,
			revenue,
			LAG(revenue) OVER(ORDER BY order_months) AS previous_revenue
	FROM monthly_revenue
)
SELECT	order_months,
		revenue,
		previous_revenue,
		revenue - previous_revenue AS revenue_difference,
		ROUND(100.0 * (
			revenue - previous_revenue
			) / previous_revenue, 2
		) AS growth_pct,
		SUM(revenue) OVER(ORDER BY order_months) AS running_total
FROM revenue_with_lag
ORDER BY order_months;

-- 5. Hitung jarak hari antar pesanan untuk tiap pelanggan. Kemudian, hitung median jarak hari antar pembelian,
--	  dan berapa persen pelanggan yang memiliki lebih dari 1 pesanan.
WITH customer_CTE AS (
	SELECT	c.customer_unique_id,
			o.order_purchase_timestamp::DATE
				-
			LAG(o.order_purchase_timestamp::DATE)
			OVER(
				PARTITION BY c.customer_unique_id
				ORDER BY o.order_purchase_timestamp
			) AS day_gap
	FROM customers c
	JOIN orders o
		ON o.customer_id = c.customer_id
)
SELECT	PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY day_gap),
		ROUND(100.0 *
			COUNT(DISTINCT customer_unique_id)
				FILTER(WHERE day_gap IS NOT NULL)
			/ COUNT(DISTINCT customer_unique_id), 2
		) AS repeat_order_pct
FROM customer_CTE;




















	