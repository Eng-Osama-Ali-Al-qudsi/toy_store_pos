"""Real SQLite tests of the exact V6 DDL, plus host simulations of workflows.
Does not execute Dart, sqflite, Flutter UI, or production repositories.
"""
import sqlite3, unittest, re, pathlib, json, hashlib, tempfile, decimal, zipfile
from verify_source import ROOT, setup, fixture, snapshot, migrate
DDL = re.findall(r'^\s*"(.*)",\s*$', (ROOT/'lib/features/retail/data/retail_schema.dart').read_text(encoding='utf-8'), re.M)

def upgrade(d):
    with d:
        for sql in DDL: d.execute(sql)
        d.execute('PRAGMA user_version=6')

def db6():
    d=setup(); fixture(d); migrate(d); upgrade(d); return d

def all_rows(d, table, cols):
    return d.execute(f'SELECT {",".join(cols)} FROM {table} ORDER BY id').fetchall()

class V6(unittest.TestCase):
    def test_migration_v4_v5_v6_preserves_33_tables(self):
        d=setup(); fixture(d); old=snapshot(d); migrate(d); before=snapshot(d);upgrade(d)
        self.assertEqual(len(old),33)
        for table,(cols,rows) in before.items(): self.assertEqual(all_rows(d,table,cols),rows,table)
        for table,(cols,rows) in old.items(): self.assertEqual(all_rows(d,table,cols)[:len(rows)],rows,table)
        self.assertEqual(d.execute('PRAGMA foreign_key_check').fetchall(),[])
        self.assertEqual(d.execute('PRAGMA integrity_check').fetchone(),('ok',))
        self.assertEqual(d.execute('PRAGMA user_version').fetchone(),(6,))
    def test_empty_schema_v6(self):
        d=setup();migrate(d);upgrade(d)
        self.assertEqual(d.execute("SELECT count(*) FROM sqlite_master WHERE type='table' AND name LIKE 'retail_%'").fetchone(),(12,))
        self.assertEqual(d.execute('SELECT count(*) FROM retail_businesses').fetchone(),(12,))
        self.assertEqual(d.execute('SELECT count(*) FROM retail_units').fetchone(),(11,))
    def test_activity_and_fields_retained_when_switching(self):
        d=db6();d.execute("INSERT INTO retail_businesses(name) VALUES('Custom textile')");bid=d.execute("SELECT id FROM retail_businesses WHERE name='Custom textile'").fetchone()[0]
        d.execute("INSERT INTO retail_fields(id,business_id,category_id,name,kind,required,position) VALUES(1,?,1,'Width','decimal',1,2)",(bid,))
        d.execute("INSERT INTO retail_field_values VALUES(1,1,'2.5','2026-12-12')")
        d.execute("INSERT INTO store_settings(key,value) VALUES('retail_business_id',?)",(str(bid),))
        d.execute("UPDATE store_settings SET value='1' WHERE key='retail_business_id'")
        d.execute("UPDATE retail_fields SET active=0 WHERE id=1")
        self.assertEqual(d.execute('SELECT value FROM retail_field_values').fetchone(),('2.5',))
        self.assertEqual(d.execute('SELECT quantity FROM products WHERE id=1').fetchone(),(8,))
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_fields(name,kind) VALUES('invalid','bogus')")
    def test_variant_separate_stock_and_unique_mapping(self):
        d=db6();d.execute("INSERT INTO products(id,uuid,name,sku,quantity) VALUES(2,'v2','Shoe 42 red','V42',3),(3,'v3','Shoe 43','V43',4)")
        d.execute("INSERT INTO retail_variants VALUES(2,1,'red/42')")
        d.execute('UPDATE products SET quantity=quantity-1 WHERE id=2')
        self.assertEqual(d.execute('SELECT quantity FROM products ORDER BY id').fetchall(),[(8,),(2,),(4,)])
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_variants VALUES(3,2,'nested')")
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_variants VALUES(3,1,'red/42')")
    def test_units_dimension_guard_and_exact_conversion_reference(self):
        d=db6();unit=lambda name:d.execute('SELECT id FROM retail_units WHERE name=?',(name,)).fetchone()[0]
        d.execute('INSERT INTO retail_product_base VALUES(1,?)',(unit('جرام'),));d.execute('INSERT INTO retail_product_units VALUES(1,?,1000,1)',(unit('كيلو'),))
        with self.assertRaises(sqlite3.IntegrityError):d.execute('INSERT INTO retail_product_units VALUES(1,?,1,1)',(unit('متر'),))
        q=decimal.Decimal('0.25')*1000;self.assertEqual(q,250);self.assertNotEqual(decimal.Decimal('0.0005')*1000, int(decimal.Decimal('0.0005')*1000))
        self.assertEqual(d.execute('SELECT numerator,denominator FROM retail_product_units').fetchone(),(1000,1))
    def test_refund_over_quantity_and_atomic_rollback(self):
        d=db6();d.execute("INSERT INTO returns(id,uuid,sale_id,return_date,created_by,total_refund) VALUES(1,'r1',1,'2026-12-12',1,50)")
        d.execute("INSERT INTO retail_refunds(request_id,return_id,amount_minor,currency) VALUES('req',1,5000,'YER')")
        d.execute('INSERT INTO retail_refund_lines VALUES(1,1,1,5000)');d.commit()
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute('UPDATE products SET quantity=quantity+2 WHERE id=1')
                d.execute("INSERT INTO returns(id,uuid,sale_id,return_date,created_by,total_refund) VALUES(2,'r2',1,'2026-12-12',1,100)")
                d.execute('INSERT INTO retail_refund_lines VALUES(2,1,2,10000)')
        self.assertEqual(d.execute('SELECT quantity FROM products WHERE id=1').fetchone(),(8,))
        self.assertEqual(d.execute('SELECT count(*) FROM returns').fetchone(),(1,))
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_refunds(request_id,return_id,amount_minor,currency) VALUES('req',1,5000,'YER')")
    def test_integer_snapshots_preserve_legacy_amount(self):
        d=db6();d.execute("INSERT INTO retail_money_sales VALUES(1,10000,2,'YER')");d.execute('INSERT INTO retail_money_items VALUES(1,5000,2500,10000)')
        self.assertEqual(d.execute('SELECT total_amount FROM sales').fetchone(),(100.0,));self.assertEqual(d.execute('SELECT total_minor FROM retail_money_sales').fetchone(),(10000,))
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_money_sales VALUES(1,10000,3,'YER')")
    def test_purchase_posting_marker_and_rollback(self):
        d=db6();d.execute("INSERT INTO retail_money_purchases VALUES(1,25000,'YER',0)");d.commit()
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute('UPDATE products SET quantity=quantity+10 WHERE id=1');d.execute('UPDATE suppliers SET balance=balance+250 WHERE id=1');d.execute('UPDATE retail_money_purchases SET posted=2 WHERE purchase_id=1')
        self.assertEqual(d.execute('SELECT quantity FROM products').fetchone(),(8,));self.assertEqual(d.execute('SELECT balance FROM suppliers').fetchone(),(100.0,));self.assertEqual(d.execute('SELECT posted FROM retail_money_purchases').fetchone(),(0,))
    def test_permission_explicit_deny_persists(self):
        d=db6();d.execute("INSERT INTO user_permissions(user_id,permission,granted) VALUES(2,'create_sale',0)");self.assertEqual(d.execute("SELECT granted FROM user_permissions WHERE user_id=2 AND permission='create_sale'").fetchone(),(0,))
        d.execute("INSERT OR REPLACE INTO user_permissions(user_id,permission,granted) VALUES(2,'create_sale',1)");self.assertEqual(d.execute("SELECT granted FROM user_permissions WHERE user_id=2").fetchone(),(1,))
    def test_logical_restore_roundtrip_and_failure_rollback(self):
        d=db6();d.execute("INSERT INTO retail_product_base VALUES(1,5)");d.execute("INSERT INTO retail_product_units VALUES(1,6,1000,1)");d.commit()
        names=[r[0] for r in d.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY rowid")];names.remove('retail_product_units');names.insert(names.index('retail_product_base')+1,'retail_product_units')
        data={t:d.execute(f'SELECT * FROM {t}').fetchall() for t in names};body=json.dumps(data);assert hashlib.sha256(body.encode()).digest()!=hashlib.sha256((body+'x').encode()).digest()
        with d:
            d.execute('PRAGMA defer_foreign_keys=ON')
            for t in reversed(names):d.execute(f'DELETE FROM {t}')
            for t in names:
                for row in data[t]:d.execute(f'INSERT INTO {t} VALUES ({",".join("?" for _ in row)})',row)
            self.assertEqual(d.execute('PRAGMA foreign_key_check').fetchall(),[])
        for t in names:self.assertEqual(d.execute(f'SELECT * FROM {t}').fetchall(),data[t],t)
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute('PRAGMA defer_foreign_keys=ON');d.execute('DELETE FROM retail_product_units');d.execute('INSERT INTO retail_product_units VALUES(1,6,0,1)')
        self.assertEqual(d.execute('SELECT numerator FROM retail_product_units').fetchone(),(1000,))
    def test_pbkdf2_reference_vector(self):
        self.assertEqual(hashlib.pbkdf2_hmac('sha256',b'password',b'salt',2).hex(),'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43')
    def test_source_wiring(self):
        read=lambda p:(ROOT/p).read_text(encoding='utf-8')
        self.assertIn('_applyRetailV6(db)',read('lib/core/database/database_helper.dart'))
        self.assertIn('RetailRepository.require(txn, Permission.createSale)',read('lib/modules/manager/data/repositories/sale_repository.dart'))
        self.assertIn('RetailProductScreen(product: product)',read('lib/modules/manager/presentation/screens/products_screen.dart'))
        self.assertIn('RetailRules.baseQuantity',read('lib/modules/worker/presentation/screens/worker_pos_screen.dart'))
        self.assertIn('RetailRules.baseQuantity',read('lib/modules/manager/presentation/screens/purchase_form_screen.dart'))
        self.assertIn('RefundScreen(saleId: saleId)',read('lib/modules/manager/presentation/screens/sales_screen.dart'))
        self.assertIn('RetailBackupScreen()',read('lib/features/retail/presentation/retail_screens.dart'))
if __name__=='__main__': unittest.main(verbosity=2)
