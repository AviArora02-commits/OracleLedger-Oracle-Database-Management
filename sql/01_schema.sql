CREATE TABLE supplier (
 supplier_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name VARCHAR2(120) NOT NULL
);
CREATE TABLE customer (
 customer_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 name VARCHAR2(120) NOT NULL
);
CREATE TABLE product (
 product_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 supplier_id NUMBER NOT NULL REFERENCES supplier(supplier_id),
 sku VARCHAR2(40) UNIQUE NOT NULL,
 name VARCHAR2(120) NOT NULL,
 unit_price NUMBER(12,2) NOT NULL CHECK(unit_price>=0),
 stock NUMBER(10,0) NOT NULL CHECK(stock>=0)
);
CREATE TABLE sales_order (
 order_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 customer_id NUMBER NOT NULL REFERENCES customer(customer_id),
 created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);
CREATE TABLE order_line (
 order_id NUMBER REFERENCES sales_order(order_id),
 product_id NUMBER REFERENCES product(product_id),
 quantity NUMBER(10,0) NOT NULL CHECK(quantity>0),
 unit_price NUMBER(12,2) NOT NULL CHECK(unit_price>=0),
 PRIMARY KEY(order_id,product_id)
);
CREATE TABLE stock_audit (
 audit_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 product_id NUMBER NOT NULL REFERENCES product(product_id),
 old_stock NUMBER NOT NULL,
 new_stock NUMBER NOT NULL,
 changed_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);
CREATE INDEX ix_order_customer ON sales_order(customer_id);
CREATE INDEX ix_line_product ON order_line(product_id);
CREATE INDEX ix_product_supplier ON product(supplier_id);
CREATE INDEX ix_audit_product ON stock_audit(product_id);
