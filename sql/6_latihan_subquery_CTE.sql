SELECT COUNT(*)
FROM orders;

SELECT COUNT(DISTINCT order_id)
FROM order_items;

SELECT *
FROM products;

SELECT *
FROM order_payments
ORDER BY order_id, payment_sequential;


-- 1 
-- Tampilkan produk di order_items yang memiliki harga di atas rata-rata harga semua item
SELECT p.product_id, p.product_category_name, oi.price
FROM order_items oi
JOIN products p
	ON oi.product_id = p.product_id
WHERE price > (
	SELECT AVG(price)
	FROM order_items
)
ORDER BY price DESC;

-- 2
-- Cari produk di tabel products yang tidak pernah terjual. Kerjakan 2 cara: 1. NOT IN. 2. LEFT JOIN ... IS NULL. Bandingkan jumlah barisnya.
SELECT product_id, product_category_name
FROM products
WHERE product_id NOT IN (
	SELECT DISTINCT product_id
	FROM order_items
);

SELECT p.product_id, p.product_category_name
FROM products p
LEFT JOIN order_items oi
	ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

SELECT COUNT(DISTINCT product_id)
FROM order_items;

SELECT COUNT(*)
FROM products;
-- Hasil kedua query bernilai sama-sama kosong.

-- 3
-- Tampilkan pesanan yang total pembayarannya (order_payment) di atas rata-rata total pembayaran per pesanan.
-- NOTES: 1 pesanan bisa memiliki beberapa baris pembayaran.
SELECT order_id, SUM(payment_value) AS total_payment
FROM order_payments
GROUP BY order_id
HAVING SUM(payment_value) > (
	SELECT AVG(total)
	FROM (
		SELECT SUM(payment_value) AS total
		FROM order_payments
		GROUP BY order_id
	) AS t
);

SELECT order_id, SUM(payment_value) AS total_payment
FROM order_payments
GROUP BY order_id
HAVING SUM(payment_value) > (
	SELECT SUM(payment_value) / COUNT(DISTINCT order_id)
	FROM order_payments
)
ORDER BY 2 DESC;
-- Query ini (query ke 2 dari nomor 3) terlihat lebih ringkas, namun sebenarnya lebih rapuh jika terdapat NULL value pada kolom payment_value

-- 4
-- Hitung total revenue per product_id, lalu dari hasil itu cari rata-rata revenue per produk. Hitungan kedua harus mengambil dari hitungan pertama.
SELECT ROUND(AVG(total), 2) AS avg_revenue_per_product
FROM (
	SELECT SUM(price) AS total
	FROM order_items
	GROUP BY product_id
) AS t;

-- 5
-- Tulis ulang soal 4 menggunakan CTE. Bandingkan mana yang lebih mudah dibaca.
WITH revenue_per_product AS (
	SELECT SUM(price) AS revenue
	FROM order_items
	GROUP BY product_id
)
SELECT ROUND(AVG(revenue), 2) AS avg_revenue_per_product
FROM revenue_per_product;

-- 6
-- CTE pertama menghitung revenue per produk. Gabungkan dengan products untuk revenue per kategori, lalu tampilkan kategori yang revenue-nya di atas rata-rata semua kategori.
WITH revenue_per_product AS (
	SELECT product_id, SUM(price) AS revenue_product
	FROM order_items
	GROUP BY product_id
), revenue_per_category AS (
	SELECT p.product_category_name AS product_category_name, SUM(r.revenue_product) AS revenue_category
	FROM revenue_per_product r
	JOIN products p
	ON r.product_id = p.product_id
	WHERE p.product_category_name IS NOT NULL
	GROUP BY p.product_category_name
)
SELECT product_category_name, revenue_category
FROM revenue_per_category
WHERE revenue_category > (
	SELECT AVG(revenue_category) AS avg_revenue
	FROM revenue_per_category
);
-- Produk dengan kategori NULL dikecualikan dari perhitungan, karena NULL bukan sebuah kategori sungguhan. Hal ini akan menggeser nilai rata-rata jika dibiarkan.

-- 7
-- Dua CTE: satu untuk jumlah pesanan per customer_state, satu lagi untuk revenue per state. Gabungkan keduanya dan hitung revenue per pesanan di tiap state.
WITH order_state AS (
	SELECT c.customer_state AS customer_state, COUNT(DISTINCT o.order_id) AS order_per_state
	FROM customers c
	JOIN orders o
		ON c.customer_id = o.customer_id
	JOIN order_items oi
		ON o.order_id = oi.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY c.customer_state
), revenue_state AS (
	SELECT c.customer_state AS customer_state, SUM(oi.price) AS revenue_per_state
	FROM customers c
	JOIN orders o
		ON c.customer_id = o.customer_id
	JOIN order_items oi
		ON o.order_id = oi.order_id
	WHERE o.order_status = 'delivered'
	GROUP BY c.customer_state
)
SELECT rs.customer_state, ROUND(rs.revenue_per_state / os.order_per_state, 2) AS revenue_per_order_per_state
FROM revenue_state rs
JOIN order_state os
	ON rs.customer_state = os.customer_state
ORDER BY revenue_per_order_per_state DESC;
-- Revenue yang digunakan hanya sum price tanpa freight, dengan hanya pesanan dengan status 'delivered' yang dihitung.

-- 8
-- Cari 5 kategori dengan rata-rata review-score terendah, hanya untuk kategori yang punya minimal 100 pesanan.
WITH total_order_per_category AS (
	SELECT p.product_category_name AS product_category_name, COUNT(DISTINCT oi.order_id) AS total_orders
	FROM products p
	JOIN order_items oi
		ON p.product_id = oi.product_id
	WHERE p.product_category_name IS NOT NULL
	GROUP BY p.product_category_name
	HAVING COUNT(DISTINCT oi.order_id) >= 100
), total_score_reviews AS(
	SELECT r.product_category_name AS product_category_name, AVG(r.review_score) AS avg_score
	FROM (
		SELECT DISTINCT p.product_category_name, ors.review_id, ors.review_score
		FROM products p
		JOIN order_items oi
			ON p.product_id = oi.product_id
		JOIN order_reviews ors
			ON oi.order_id = ors.order_id
		) r
	GROUP BY r.product_category_name
)
SELECT toc.product_category_name, ROUND(ts.avg_score, 2) AS rounded_avg_score
FROM total_order_per_category toc
JOIN total_score_reviews ts
	ON toc.product_category_name = ts.product_category_name
ORDER BY rounded_avg_score
LIMIT 5;