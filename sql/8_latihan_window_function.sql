-- 1. Tampilkan order_id, price, dan total price seluruh tabel order_items di tiap baris.
SELECT order_id, price, SUM(price) OVER() AS total_price
FROM order_items;

-- 2. Untuk tiap item, tampilkan price beserta rata-rata price kategori produknya.
SELECT	p.product_id,
		p.product_category_name,
		oi.price,
		AVG(oi.price) OVER(PARTITION BY p.product_category_name) AS avg_category_price
FROM order_items oi
JOIN products p
	ON p.product_id = oi.product_id;

-- 3. Hitung persentase kontribusi tiap item terhadap total harga pesanannya (PARTITION BY order_id).
SELECT	order_id,
		order_item_id,
		price,
		ROUND(100.0 * price / SUM(price) OVER(PARTITION BY order_id), 2) AS item_price_pct,
		SUM(price) OVER(PARTITION BY order_id) AS total_price
FROM order_items;

-- 4. Beri nomor urut pesanan tiap pelanggan (customer_unique_id) berdasarkan waktu pembelian.
SELECT 	c.customer_unique_id,
		o.order_id,
		o.order_purchase_timestamp,
		ROW_NUMBER() OVER(
			PARTITION BY c.customer_unique_id
			ORDER BY o.order_purchase_timestamp
		) AS order_no
FROM orders o
JOIN customers c
	ON c.customer_id = o.customer_id;

-- 5. Tampilkan 10 kategori dengan revenue terbesar beserta peringkatnya.
SELECT	p.product_category_name,
		SUM(oi.price) AS revenue,
		RANK() OVER(ORDER BY SUM(oi.price) DESC) AS category_rank
FROM order_items oi
JOIN products p
	ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY category_rank
LIMIT 10;
		
-- 6. Buat peringkat kategori berdasarkan jumlah pesanan memakai RANK dan DENSE_RANK sekaligus. Apakah ada yang kembar?
SELECT 	p.product_category_name,
		COUNT(DISTINCT oi.order_id) total_order,
		RANK() OVER(ORDER BY COUNT(DISTINCT oi.order_id) DESC) AS quantity_rank,
		DENSE_RANK() OVER(ORDER BY COUNT(DISTINCT oi.order_id) DESC) AS quantity_dense_rank
FROM order_items oi
JOIN products p
	ON p.product_id = oi.product_id
GROUP BY p.product_category_name
ORDER BY quantity_rank, quantity_dense_rank;

-- Ada beberapa kategori yang saling berbagi jumlah pesanan.

-- 7. Cari 3 produk dengan revenue terbesar di tiap kategori (CTE + ROW_NUMBER).
WITH product_revenue AS (
	SELECT	p.product_category_name,
			p.product_id,
			SUM(oi.price) AS revenue,
			ROW_NUMBER() OVER(PARTITION BY p.product_category_name ORDER BY SUM(oi.price) DESC) row_no
	FROM order_items oi
	JOIN products p
		ON p.product_id = oi.product_id
	GROUP BY p.product_category_name, p.product_id
)
SELECT product_category_name, product_id, revenue, row_no
FROM product_revenue
WHERE row_no <=3
ORDER BY row_no, product_category_name;

-- 8. Ambil hanya pesanan pertama tiap pelanggan (rn = 1), lalu hitung jumlah pelanggannya.
WITH customer_order AS (
	SELECT	c.customer_unique_id,
			o.order_id,
			o.order_purchase_timestamp,
			ROW_NUMBER() OVER(
				PARTITION BY c.customer_unique_id
				ORDER BY o.order_purchase_timestamp
			) AS rn
	FROM orders o
	JOIN customers c
		ON c.customer_id = o.customer_id
), customer_first_order AS (
	SELECT  customer_unique_id, order_id, order_purchase_timestamp
	FROM customer_order
	WHERE rn = 1
)
SELECT COUNT(customer_unique_id) total_customer
FROM customer_first_order;

SELECT COUNT(DISTINCT customer_unique_id) AS total_customer
FROM customers;

-- Hasil kedua query sama.

-- 9. Hitung revenue bulanan (DATE_TRUNC('month', ...)), lalu tambahkan kolom running total-nya.
WITH revenue_per_month AS (
	SELECT	DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS months,
			SUM(oi.price) AS monthly_revenue
	FROM orders o
	JOIN order_items oi
		ON oi.order_id = o.order_id
	GROUP BY DATE_TRUNC('month', o.order_purchase_timestamp)::DATE
)
SELECT	months,
		monthly_revenue, 
		SUM(monthly_revenue) OVER(ORDER BY months) AS running_total
FROM revenue_per_month;

-- 10. Bagi kategori ke dalam 4 kelompok berdasarkan revenue memakai NTILE(4). Kategori mana yang masuk kelompok teratas?
WITH category_revenue AS (
	SELECT	p.product_category_name,
			SUM(oi.price) AS revenue,
			NTILE(4) OVER(ORDER BY SUM(oi.price) DESC) AS category_group
	FROM order_items oi
	JOIN products p
		ON p.product_id = oi.product_id
	WHERE p.product_category_name IS NOT NULL
	GROUP BY p.product_category_name
)
SELECT product_category_name, revenue, category_group
FROM category_revenue
WHERE category_group = 1
ORDER BY product_category_name;






























