-- Billing workflow procedures

CREATE OR REPLACE PROCEDURE open_sale(
    p_customer_id IN  sales.customer_id%TYPE,
    p_sale_id     OUT sales.sale_id%TYPE
) AS
BEGIN
    INSERT INTO sales (customer_id) VALUES (p_customer_id)
      RETURNING sale_id INTO p_sale_id;
END open_sale;
/

CREATE OR REPLACE PROCEDURE add_sale_item(
    p_sale_id    IN sale_items.sale_id%TYPE,
    p_product_id IN sale_items.product_id%TYPE,
    p_quantity   IN sale_items.quantity%TYPE
) AS
    l_price   products.unit_price%TYPE;
    l_stock   products.stock_qty%TYPE;
    l_name    products.product_name%TYPE;
BEGIN
    SELECT unit_price, stock_qty, product_name
      INTO l_price, l_stock, l_name
      FROM products
     WHERE product_id = p_product_id
       FOR UPDATE;

    IF l_stock < p_quantity THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Insufficient stock for ' || l_name || ': ' || l_stock || ' left');
    END IF;

    -- trg_sale_items_stock decrements stock when this row lands
    INSERT INTO sale_items (sale_id, product_id, quantity, unit_price)
    VALUES (p_sale_id, p_product_id, p_quantity, l_price);
END add_sale_item;
/

CREATE OR REPLACE PROCEDURE record_payment(
    p_sale_id IN payments.sale_id%TYPE,
    p_amount  IN payments.amount%TYPE,
    p_method  IN payments.method%TYPE
) AS
    l_total sales.total_amount%TYPE;
    l_paid  NUMBER;
BEGIN
    SELECT total_amount INTO l_total FROM sales WHERE sale_id = p_sale_id;

    SELECT NVL(SUM(amount), 0) INTO l_paid FROM payments WHERE sale_id = p_sale_id;

    IF l_paid + p_amount > l_total THEN
        RAISE_APPLICATION_ERROR(-20002, 'Payment exceeds outstanding balance');
    END IF;

    INSERT INTO payments (sale_id, amount, method) VALUES (p_sale_id, p_amount, p_method);

    UPDATE sales
       SET status = CASE WHEN l_paid + p_amount >= l_total THEN 'PAID' ELSE 'PARTIAL' END
     WHERE sale_id = p_sale_id;
END record_payment;
/

CREATE OR REPLACE PROCEDURE receive_purchase_order(p_po_id IN purchase_orders.po_id%TYPE) AS
BEGIN
    UPDATE purchase_orders
       SET status = 'RECEIVED', received_on = SYSDATE
     WHERE po_id = p_po_id AND status = 'OPEN';

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Purchase order not found or not open');
    END IF;
END receive_purchase_order;
/
