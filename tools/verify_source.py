"""Host-side checks. These are SQLite and source checks, NOT Flutter integration tests."""
import sqlite3, re, unittest, pathlib, tempfile, hashlib
ROOT = pathlib.Path(__file__).resolve().parents[1]
SCHEMA = (ROOT/'docs/schema_v4.sql').read_text(encoding='utf-8')
MIGRATION = re.findall(r'^\s*"(.*)",\s*$', (ROOT/'lib/core/store/store_schema.dart').read_text(encoding='utf-8'), re.M)

def setup():
    db = sqlite3.connect(':memory:')
    db.execute('PRAGMA foreign_keys=ON')
    db.executescript(SCHEMA)
    return db

def migrate(db):
    with db:
        for statement in MIGRATION: db.execute(statement)
        db.execute("INSERT OR IGNORE INTO store_settings(key,value) VALUES('business_type','toys')")

def fixture(db):
    db.executescript('''
    INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(1,'manager-1','test_manager','synthetic-hash','Manager','manager'),(2,'worker-2','test_worker','synthetic-hash','Worker','worker');
    INSERT INTO categories(id,uuid,name) VALUES(1,'category-1','Legacy');
    INSERT INTO store_settings(key,value) VALUES('store_name','Legacy store'),('default_currency','YER');
    INSERT INTO suppliers(id,uuid,name,balance,total_paid) VALUES(1,'supplier-1','Supplier',100,25);
    INSERT INTO products(id,uuid,name,sku,barcode,category_id,supplier_id,purchase_price,sale_price,quantity) VALUES(1,'product-1','Item','SKU1','123',1,1,25,50,8);
    INSERT INTO sales(id,uuid,invoice_number,sale_date,total_amount,subtotal,payment_method,sold_by) VALUES(1,'sale-1','INV-1','2026-01-01',100,100,'cash',2);
    INSERT INTO sale_items(id,uuid,sale_id,product_id,quantity,unit_price,total_price,purchase_price_at_sale,profit_amount) VALUES(1,'item-1',1,1,2,50,100,25,50);
    INSERT INTO payments(uuid,sale_id,payment_method,amount) VALUES('payment-1',1,'cash',100);
    INSERT INTO purchases(id,uuid,purchase_number,purchase_date,created_by,supplier_id,total_amount) VALUES(1,'purchase-1','P-1','2026-01-01',1,1,250);
    INSERT INTO purchase_items(uuid,purchase_id,product_id,quantity,unit_cost,total_cost) VALUES('pi-1',1,1,10,25,250);
    INSERT INTO wallets(id,uuid,name,current_balance,created_by) VALUES(1,'wallet-1','Wallet',75,1);
    INSERT INTO cashbox_transactions(uuid,transaction_type,amount,balance_before,balance_after,created_by) VALUES('cash-1','SALE',100,0,100,2);
    INSERT INTO wallet_transactions(uuid,wallet_id,transaction_type,amount,balance_before,balance_after,created_by) VALUES('wallet-t-1',1,'credit',75,0,75,1);
    INSERT INTO attendance(uuid,user_id,date,check_in_time) VALUES('att-1',2,'2026-01-01','2026-01-01T08:00:00');
    INSERT INTO expenses(uuid,amount,expense_date,created_by) VALUES('expense-1',10,'2026-01-01',1);
    INSERT INTO supplier_payments(uuid,supplier_id,amount,payment_method,created_by) VALUES('sp-1',1,25,'cash',1);
    INSERT INTO business_days(uuid,business_date,opening_cash) VALUES('day-1','2026-01-01',0);
    INSERT INTO inventory_movements(uuid,product_id,movement_type,quantity,quantity_before,quantity_after,created_by) VALUES('move-1',1,'SALE',-2,10,8,2);
    INSERT INTO audit_logs(uuid,user_id,action,entity_type) VALUES('audit-1',1,'create','product');
    ''')

def snapshot(db):
    result = {}
    for (t,) in db.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"):
        cols = [r[1] for r in db.execute(f'PRAGMA table_info({t})')]
        result[t] = (cols, db.execute(f'SELECT * FROM {t} ORDER BY id').fetchall())
    return result

class Verify(unittest.TestCase):
    def test_legacy_migration_preserves_every_original_column(self):
        db=setup(); fixture(db); before=snapshot(db); migrate(db)
        self.assertEqual(len(before),33)
        for t,(cols,rows) in before.items():
            actual=db.execute(f'SELECT {",".join(cols)} FROM {t} ORDER BY id').fetchall()
            if t=='store_settings': actual=actual[:len(rows)]
            self.assertEqual(rows,actual,t)
        self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])
        self.assertEqual(db.execute('PRAGMA integrity_check').fetchone(),('ok',))
    def test_fresh_schema_additions(self):
        db=setup(); migrate(db)
        self.assertIn('currency_snapshot',[r[1] for r in db.execute('PRAGMA table_info(sales)')]); self.assertEqual(len(MIGRATION),10)
        self.assertEqual(db.execute("SELECT count(*) FROM sqlite_master WHERE type='index' AND name LIKE 'idx_retail_%'").fetchone()[0],4)
    def test_duplicate_invoice_rolls_back(self):
        db=setup(); fixture(db); migrate(db)
        with self.assertRaises(sqlite3.IntegrityError):
            with db:
                db.execute('UPDATE products SET quantity=1 WHERE id=1')
                db.execute("INSERT INTO sales(uuid,invoice_number,sale_date,payment_method,sold_by) VALUES('new','INV-1','2026-01-01','cash',2)")
        self.assertEqual(db.execute('SELECT quantity FROM products WHERE id=1').fetchone(),(8,))
    def test_historical_name_snapshot(self):
        db=setup(); fixture(db); migrate(db)
        db.execute("UPDATE sales SET store_name_snapshot='Recorded name',currency_snapshot='YER' WHERE id=1")
        db.execute("UPDATE sale_items SET product_name_snapshot='Recorded item' WHERE id=1")
        db.execute("UPDATE store_settings SET value='Renamed' WHERE key='store_name'")
        db.execute("UPDATE products SET name='Renamed item' WHERE id=1")
        self.assertEqual(db.execute('SELECT store_name_snapshot,currency_snapshot FROM sales').fetchone(),('Recorded name','YER'))
        self.assertEqual(db.execute('SELECT product_name_snapshot FROM sale_items').fetchone(),('Recorded item',))
    def test_category_suggestion_is_non_destructive(self):
        db=setup(); fixture(db); migrate(db)
        db.execute("INSERT OR IGNORE INTO categories(uuid,name) VALUES('new-1','Legacy')")
        db.execute("INSERT OR IGNORE INTO categories(uuid,name) VALUES('new-2','Shoes')")
        self.assertEqual(db.execute('SELECT category_id FROM products').fetchone(),(1,))
        self.assertEqual(db.execute('SELECT count(*) FROM categories').fetchone(),(2,))
    def test_relative_dart_imports_resolve(self):
        for f in (ROOT/'lib').rglob('*.dart'):
            for uri in re.findall(r"(?:import|export)\s+['\"]([^'\"]+)['\"]",f.read_text(encoding='utf-8')):
                if uri.startswith('package:toy_store_pos/'):
                    self.assertTrue((ROOT/'lib'/uri.split('/',1)[1]).exists(),(f,uri))
                elif not uri.startswith(('package:','dart:')):
                    self.assertTrue((f.parent/uri).exists(),(f,uri))
    def test_package_and_database_identifiers_preserved(self):
        self.assertIn('applicationId = "com.toystore.toy_store_pos"',(ROOT/'android/app/build.gradle').read_text())
        self.assertIn("dbName = 'toy_store.db'",(ROOT/'lib/core/constants/app_constants.dart').read_text())
        self.assertIn('name: toy_store_pos',(ROOT/'pubspec.yaml').read_text())

if __name__=='__main__': unittest.main(verbosity=2)
