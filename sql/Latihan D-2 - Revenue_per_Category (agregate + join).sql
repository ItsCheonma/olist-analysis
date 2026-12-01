-- 1
-- Join order_items dengan products lewat product_id, tampilkan price dan kategori, limit 20
SELECT p.product_category_name, oi.price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LIMIT 20;

-- 2
-- Tambahkan total price dan kelompokkan dari kategori, urutkan dari yang terbesar
SELECT p.product_category_name, SUM(oi.price) AS revenue
FROM order_items AS oi
JOIN products AS p ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC;

-- 3
-- Gabungkan dengan tabel terjemahan agar nama kategori dalam bahasa inggris
SELECT COALESCE(pt.product_category_name_english, p.product_category_name, 'uncategorized') AS category, SUM(oi.price) AS revenue
FROM order_items AS oi
JOIN products AS p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS pt ON p.product_category_name = pt.product_category_name
GROUP BY category
ORDER BY revenue DESC;

-- 4
-- Cek hasilnya: 5 kategori teratas dan tidak ada kategori NULL
SELECT COALESCE(pt.product_category_name_english, p.product_category_name, 'uncategorized') AS category, SUM(oi.price) AS revenue
FROM order_items AS oi
JOIN products AS p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS pt ON p.product_category_name = pt.product_category_name
GROUP BY category
ORDER BY revenue DESC
LIMIT 5;

SELECT SUM(revenue)
FROM (
	SELECT COALESCE(pt.product_category_name_english, p.product_category_name, 'uncategorized') AS category, SUM(oi.price) AS revenue
	FROM order_items AS oi
	JOIN products AS p ON oi.product_id = p.product_id
	LEFT JOIN product_category_name_translation AS pt ON p.product_category_name = pt.product_category_name
	GROUP BY category
	ORDER BY revenue DESC
) AS total_revenue;

-- 5
-- Tambahkan count dan rata-rata harga per kategori, coba satu HAVING
SELECT  COALESCE(pt.product_category_name_english, p.product_category_name, 'uncategorized') AS category,
		COUNT(*) AS total_items,
		ROUND(AVG(oi.price), 2) AS avg_price,
		SUM(oi.price) AS revenue
FROM order_items AS oi
JOIN products AS p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation AS pt ON p.product_category_name = pt.product_category_name
GROUP BY category
HAVING COUNT(*) > 100
ORDER BY revenue DESC;