import os
import oracledb

def connect():
    return oracledb.connect(user=os.environ.get("DB_USER","ledger"),password=os.environ["DB_PASSWORD"],dsn=os.environ.get("DB_DSN","localhost:1521/FREEPDB1"))
