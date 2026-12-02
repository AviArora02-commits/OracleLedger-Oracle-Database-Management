# OracleLedger | Inventory and Order Management

AI-assisted Oracle Database portfolio prototype demonstrating relational modelling, PL/SQL transactions, row locking, audit triggers, views, indexes and Python integration.

## Run locally
Install Docker and Python 3.10+. Copy .env.example to .env and replace both passwords with strong local secrets. Run:
```sh
docker compose up -d --wait
python -m pip install -r requirements.txt
```
Set DB_USER=ledger, DB_PASSWORD to your app password, and DB_DSN=localhost:1521/FREEPDB1 in your shell (the Python scripts do not automatically load .env).
Then run:
```sh
python setup_db.py
python demo.py
python -m unittest discover -s tests -v
```
The Oracle Free community container can take several minutes to initialize. The database port is bound to loopback only. The setup script is intended for a fresh schema; do not run it repeatedly against an existing database. DDL implicitly commits in Oracle. Use a disposable local instance.

## Data model
```mermaid
erDiagram
 CUSTOMER ||--o{ SALES_ORDER : places
 SALES_ORDER ||--|{ ORDER_LINE : contains
 PRODUCT ||--o{ ORDER_LINE : appears_in
 PRODUCT ||--o{ STOCK_AUDIT : tracks
 SUPPLIER ||--o{ PRODUCT : supplies
```

## Design
The place_order procedure locks the selected product row before checking stock, creates an order and line, then decrements inventory. A savepoint rolls back only the procedure's work on failure; the caller controls commit. The trigger records inventory changes in the same transaction. Prices are stored in NUMBER columns and captured at sale time. The example accepts one product per order; the schema allows multiple lines. The revenue view aggregates completed order lines. The database runs with an application schema rather than SYSTEM credentials.

## Limitations and validation
This is a local learning prototype, not an enterprise production deployment. It has no payment processing, UI, or purchase-order workflow. The supplier table models supplier relationships only. Oracle runtime and integration test results have not been verified by the authoring environment. CI runs Python syntax checks only. Run the Oracle integration tests yourself before claiming working knowledge. Never publish passwords or real business data. To remove the disposable database including its data, use docker compose down -v.
