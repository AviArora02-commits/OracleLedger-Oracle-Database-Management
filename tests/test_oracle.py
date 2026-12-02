import unittest
import oracledb
from db import connect

class Integration(unittest.TestCase):
    def setUp(self):
        self.conn=connect()
        self.cur=self.conn.cursor()
        self.cur.execute("SELECT customer_id FROM customer WHERE name='Demo Customer'")
        self.customer=self.cur.fetchone()[0]
        self.cur.execute("SELECT product_id,stock FROM product WHERE sku='DEMO-001'")
        self.product,self.stock=self.cur.fetchone()
    def tearDown(self):
        self.conn.rollback()
        self.cur.close()
        self.conn.close()
    def place(self,qty):
        out=self.cur.var(oracledb.DB_TYPE_NUMBER)
        self.cur.callproc("place_order",[self.customer,self.product,qty,out])
        return out.getvalue()
    def test_order_and_audit(self):
        self.cur.execute("SELECT COUNT(*) FROM stock_audit WHERE product_id=:p",p=self.product)
        before=self.cur.fetchone()[0]
        order=self.place(1)
        self.assertEqual(self.cur.callfunc("order_total",oracledb.DB_TYPE_NUMBER,[order]),1250)
        self.cur.execute("SELECT stock FROM product WHERE product_id=:p",p=self.product)
        self.assertEqual(self.cur.fetchone()[0],self.stock-1)
        self.cur.execute("SELECT COUNT(*) FROM stock_audit WHERE product_id=:p",p=self.product)
        self.assertEqual(self.cur.fetchone()[0],before+1)
    def test_insufficient_stock(self):
        with self.assertRaises(oracledb.DatabaseError) as ctx: self.place(self.stock+1)
        self.assertEqual(ctx.exception.args[0].code,20002)
        self.cur.execute("SELECT stock FROM product WHERE product_id=:p",p=self.product)
        self.assertEqual(self.cur.fetchone()[0],self.stock)
    def test_invalid_quantity(self):
        with self.assertRaises(oracledb.DatabaseError) as ctx: self.place(0)
        self.assertEqual(ctx.exception.args[0].code,20001)
