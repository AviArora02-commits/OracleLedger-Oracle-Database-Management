INSERT INTO supplier(name) VALUES('Demo Supplier');
INSERT INTO customer(name) VALUES('Demo Customer');
INSERT INTO product(supplier_id,sku,name,unit_price,stock)
SELECT supplier_id,'DEMO-001','Network Adapter',1250,100 FROM supplier WHERE name='Demo Supplier';
