-- Stock is maintained by triggers so every write path stays consistent:
-- sale items decrement stock, a received purchase order increments it,
-- and the sale header total is kept in sync with its lines.

CREATE OR REPLACE TRIGGER trg_sale_items_stock
AFTER INSERT ON sale_items
FOR EACH ROW
BEGIN
    UPDATE products
       SET stock_qty = stock_qty - :NEW.quantity
     WHERE product_id = :NEW.product_id;
END;
/

CREATE OR REPLACE TRIGGER trg_po_receipt_stock
AFTER UPDATE OF status ON purchase_orders
FOR EACH ROW
WHEN (NEW.status = 'RECEIVED' AND OLD.status <> 'RECEIVED')
BEGIN
    UPDATE products p
       SET p.stock_qty = p.stock_qty +
             (SELECT SUM(pi.quantity)
                FROM po_items pi
               WHERE pi.po_id = :NEW.po_id
                 AND pi.product_id = p.product_id)
     WHERE EXISTS (SELECT 1
                     FROM po_items pi
                    WHERE pi.po_id = :NEW.po_id
                      AND pi.product_id = p.product_id);

    INSERT INTO stock_ledger (product_id, movement_type, quantity, reference)
    SELECT pi.product_id, 'IN', pi.quantity, 'PO#' || :NEW.po_id
      FROM po_items pi
     WHERE pi.po_id = :NEW.po_id;
END;
/

CREATE OR REPLACE TRIGGER trg_sale_total
AFTER INSERT OR UPDATE OR DELETE ON sale_items
FOR EACH ROW
DECLARE
    l_sale_id sales.sale_id%TYPE;
BEGIN
    l_sale_id := NVL(:NEW.sale_id, :OLD.sale_id);
    UPDATE sales
       SET total_amount = (SELECT NVL(SUM(line_total), 0)
                             FROM sale_items
                            WHERE sale_id = l_sale_id)
     WHERE sale_id = l_sale_id;
END;
/
