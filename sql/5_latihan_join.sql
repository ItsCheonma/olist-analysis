SELECT *
FROM orders;

SELECT *
FROM order_items;

-- 1
-- Tampilkan 20 baris order_id, order_status, product_id, price dari orders dan order_items
SELECT o.order_id, o.order_status, oi.product_id, oi.price
FROM orders o
INNER JOIN order_items oi
	ON o.order_id = oi.order_id
LIMIT 20;

-- 2
-- Hitung baris hasil JOIN itu (COUNT(*)), lalu bandingkan dengan COUNT(*) di orders saja.
-- Kenapa angkanya berbeda?
SELECT COUNT(*) AS total_orders
FROM orders;

SELECT COUNT(*) AS total_row_join
FROM orders o
INNER JOIN order_items oi
	ON o.order_id = oi.order_id;
-- Angkanya berbeda karena 1 pesanan (order_id table orders) bisa berisi banyak item (product_id table order_items) yang menyebabkan order_id terhitung berulang setelah JOIN.
-- Sebagian kecil pesanan (order_id) yang tidak punya item (product_table) dibuang karena INNER JOIN.

-- 3
-- Tampilkan order_id dan jumlah item per pesanan, urutkan dari yang terbanyak (pakai GROUP BY)
SELECT order_id, COUNT(*) AS total_items
FROM order_items
GROUP BY 1
ORDER BY 2 DESC;

-- 4
-- Gabungkan orders, order_items, dan products. Tampilkan order_id, product_category_name, price, freight_value untuk
-- pesanan 'delivered', 50 baris.
SELECT o.order_id, p.product_category_name, oi.price, oi.freight_value
FROM orders o
INNER JOIN order_items oi
	ON o.order_id = oi.order_id
INNER JOIN products p
	ON oi.product_id = p.product_id
WHERE o.order_status = 'delivered'
LIMIT 50;

-- 5
-- Revenue (SUM(price)) per nama kategori produk, urutkan dari terbesar, ambil 10 teratas.
SELECT p.product_category_name, SUM(oi.price) AS revenue
FROM products p
INNER JOIN order_items oi
	ON p.product_id = oi.product_id
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;

-- 6
-- Jumlah pesanan (bukan item) per kategori
SELECT p.product_category_name, COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
INNER JOIN order_items oi
	ON o.order_id = oi.order_id
INNER JOIN products p
	ON oi.product_id = p.product_id
GROUP BY 1
ORDER BY 2 DESC;

-- 7
-- Hitung baris orders INNER JOIN order_items dan orders LEFT JOIN order_items.
-- Kalau beda, cari pesanan (order_id) yang tidak memiliki item, dan lihat status order-nya.
SELECT COUNT(*) AS total_row
FROM orders o
INNER JOIN order_items oi
	ON o.order_id = oi.order_id;

SELECT COUNT(*) AS total_row
FROM orders o
LEFT JOIN order_items oi
	ON o.order_id = oi.order_id;

SELECT o.order_id, o.order_status
FROM orders o
LEFT JOIN order_items oi
	ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;

SELECT o.order_status, COUNT(*)
FROM orders o
LEFT JOIN order_items oi
	ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY 1
ORDER BY 2 DESC;

-- 8
-- Dari order_items LEFT JOIN products, adakah item yang product_category_name-nya NULL? Jika ada, berapa jumlahnya?
SELECT oi.product_id, p.product_category_name
FROM order_items oi
LEFT JOIN products p
	ON oi.product_id = p.product_id
WHERE p.product_category_name IS NULL;

SELECT COUNT(*)
FROM order_items oi
LEFT JOIN products p
	ON oi.product_id = p.product_id
WHERE p.product_category_name IS NULL;

-- 9
-- Revenue per bulan per kategori untuk 3 kategori teratas.
SELECT DATE_TRUNC('month', o.order_purchase_timestamp) AS months, p.product_category_name, SUM(oi.price) AS revenue
FROM orders o
JOIN order_items oi
	ON o.order_id = oi.order_id
JOIN products p
	ON oi.product_id = p.product_id
WHERE p.product_category_name IN (
	SELECT p.product_category_name
	FROM products p
	JOIN order_items oi
		ON oi.product_id = p.product_id
	GROUP BY 1
	ORDER BY SUM(oi.price) DESC
	LIMIT 3
)
GROUP BY 1, 2
ORDER BY 2, 1 DESC;