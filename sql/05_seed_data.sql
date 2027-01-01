-- Sample data for local testing

INSERT INTO suppliers (supplier_name, contact_email, city) VALUES
  ('Northline Traders',  'sales@northline.example',   'Karachi'),
  ('Valley Supplies Co', 'orders@valleysup.example',  'Islamabad');

INSERT INTO products (sku, product_name, category, unit_price, stock_qty, reorder_level, supplier_id) VALUES
  ('SKU-1001', 'USB-C Cable 1m',     'Accessories', 850.00,  120, 20, 1),
  ('SKU-1002', 'Wireless Mouse',     'Peripherals', 2200.00,  45, 10, 1),
  ('SKU-1003', 'Mechanical Keyboard','Peripherals', 8500.00,   8,  5, 2);

INSERT INTO customers (full_name, phone, email) VALUES
  ('Ali Raza',    '0300-0000001', 'ali.raza@example.com'),
  ('Sana Malik',  '0300-0000002', 'sana.malik@example.com');

COMMIT;
