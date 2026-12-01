select count(*) AS total_item, sum(price) AS total_revenue
from order_items;

SELECT order_status, COUNT(*) AS total_order
FROM orders
GROUP BY order_status
ORDER BY total_order DESC;

SELECT  seller_id,
		COUNT(product_id) AS total_items,
		ROUND(AVG(price), 2) AS avg_price
FROM order_items
GROUP BY seller_id
HAVING COUNT(product_id) > 100
ORDER BY total_items DESC;