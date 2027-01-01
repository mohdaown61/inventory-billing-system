-- Reporting views

CREATE OR REPLACE VIEW v_low_stock AS
SELECT product_id, sku, product_name, stock_qty, reorder_level, supplier_id
  FROM products
 WHERE stock_qty <= reorder_level;

CREATE OR REPLACE VIEW v_daily_sales AS
SELECT TRUNC(sale_date) AS sale_day,
       COUNT(*)         AS orders,
       SUM(total_amount) AS revenue
  FROM sales
 WHERE status <> 'CANCELLED'
 GROUP BY TRUNC(sale_date);

CREATE OR REPLACE VIEW v_product_sales AS
SELECT p.product_id, p.sku, p.product_name,
       SUM(si.quantity)   AS units_sold,
       SUM(si.line_total) AS revenue
  FROM sale_items si
  JOIN products p ON p.product_id = si.product_id
  JOIN sales    s ON s.sale_id    = si.sale_id AND s.status <> 'CANCELLED'
 GROUP BY p.product_id, p.sku, p.product_name;

CREATE OR REPLACE VIEW v_customer_balance AS
SELECT s.sale_id,
       c.full_name,
       s.total_amount,
       NVL((SELECT SUM(amount) FROM payments pm WHERE pm.sale_id = s.sale_id), 0) AS paid_amount,
       s.total_amount
         - NVL((SELECT SUM(amount) FROM payments pm WHERE pm.sale_id = s.sale_id), 0) AS balance
  FROM sales s
  LEFT JOIN customers c ON c.customer_id = s.customer_id
 WHERE s.status IN ('PENDING', 'PARTIAL');
