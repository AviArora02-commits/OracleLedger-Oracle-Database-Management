CREATE OR REPLACE VIEW product_revenue AS
SELECT p.sku,p.name,NVL(SUM(l.quantity),0) units_sold,
 NVL(SUM(l.quantity*l.unit_price),0) revenue
FROM product p LEFT JOIN order_line l ON l.product_id=p.product_id
GROUP BY p.sku,p.name;
