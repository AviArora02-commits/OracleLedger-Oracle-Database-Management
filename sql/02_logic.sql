CREATE OR REPLACE TRIGGER trg_stock_audit
AFTER UPDATE OF stock ON product
FOR EACH ROW
BEGIN
 IF :OLD.stock <> :NEW.stock THEN
  INSERT INTO stock_audit(product_id,old_stock,new_stock)
  VALUES(:NEW.product_id,:OLD.stock,:NEW.stock);
 END IF;
END;
/
CREATE OR REPLACE PROCEDURE place_order(
 p_customer IN NUMBER, p_product IN NUMBER, p_qty IN NUMBER,
 p_order OUT NUMBER
) AS
 v_stock product.stock%TYPE;
 v_price product.unit_price%TYPE;
BEGIN
 SAVEPOINT before_order;
 p_order := NULL;
 IF p_qty IS NULL OR p_qty <= 0 OR p_qty <> TRUNC(p_qty) THEN
  RAISE_APPLICATION_ERROR(-20001,'Quantity must be a positive integer');
 END IF;
 SELECT stock,unit_price INTO v_stock,v_price FROM product
 WHERE product_id=p_product FOR UPDATE;
 IF v_stock < p_qty THEN
  RAISE_APPLICATION_ERROR(-20002,'Insufficient stock');
 END IF;
 INSERT INTO sales_order(customer_id) VALUES(p_customer)
 RETURNING order_id INTO p_order;
 INSERT INTO order_line(order_id,product_id,quantity,unit_price)
 VALUES(p_order,p_product,p_qty,v_price);
 UPDATE product SET stock=stock-p_qty WHERE product_id=p_product;
EXCEPTION
 WHEN OTHERS THEN
  ROLLBACK TO before_order;
  p_order := NULL;
  RAISE;
END;
/
CREATE OR REPLACE FUNCTION order_total(p_order NUMBER) RETURN NUMBER AS
 v_total NUMBER;
BEGIN
 SELECT NVL(SUM(quantity*unit_price),0) INTO v_total FROM order_line WHERE order_id=p_order;
 RETURN v_total;
END;
/
