from db import connect
import oracledb

def main():
    with connect() as c,c.cursor() as cur:
        cur.execute("SELECT customer_id FROM customer WHERE name='Demo Customer'")
        customer=cur.fetchone()[0]
        cur.execute("SELECT product_id FROM product WHERE sku='DEMO-001'")
        product=cur.fetchone()[0]
        order=cur.var(oracledb.DB_TYPE_NUMBER)
        cur.callproc("place_order",[customer,product,2,order])
        total=cur.callfunc("order_total",oracledb.DB_TYPE_NUMBER,[order.getvalue()])
        print("Order",order.getvalue(),"total",total)
        c.commit()
        cur.execute("SELECT sku,units_sold,revenue FROM product_revenue")
        for row in cur: print(row)
if __name__=="__main__": main()
