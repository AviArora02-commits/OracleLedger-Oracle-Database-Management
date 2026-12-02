"""Initialize a fresh Oracle schema. DDL is not transactional."""
from pathlib import Path
from db import connect

def statements(path):
    text=path.read_text(encoding="utf-8")
    if path.name=="02_logic.sql":
        yield from (s.strip() for s in text.split("\n/") if s.strip())
    else:
        yield from (s.strip() for s in text.split(";") if s.strip())

def main():
    with connect() as conn, conn.cursor() as cur:
        for path in sorted(Path(__file__).with_name("sql").glob("*.sql")):
            for stmt in statements(path): cur.execute(stmt)
            if path.name=="02_logic.sql":
                cur.execute("SELECT name,line,text FROM user_errors WHERE attribute='ERROR'")
                errors=cur.fetchall()
                if errors: raise RuntimeError(str(errors))
            print("Applied",path.name)
        conn.commit()
if __name__=="__main__": main()
