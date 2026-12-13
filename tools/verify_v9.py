"""Exact DDL/report SQL on SQLite; not execution of Dart repositories."""
import re, sqlite3, unittest
from verify_v7 import db7, snapshot, ROOT
from verify_v8 import upgrade8, journal
DDL=re.findall(r'^\s*"(.*)",\s*$', (ROOT/'lib/features/retail/data/purchase_return_schema.dart').read_text(), re.M)

def db9():
    d=db7();upgrade8(d)
    with d:
        for statement in DDL:d.execute(statement)
        d.execute('PRAGMA user_version=9')
    return d

class V9(unittest.TestCase):
    def test_preserve_v8_and_new_schema(self):
        with db7() as d:
            upgrade8(d);journal(d);old=snapshot(d)
            for statement in DDL:d.execute(statement)
            for t,values in old.items():self.assertEqual(snapshot(d)[t],values,t)
            self.assertEqual(len(snapshot(d)),55)
            self.assertEqual(d.execute('PRAGMA foreign_key_check').fetchall(),[])
            self.assertEqual(d.execute('PRAGMA integrity_check').fetchone(),('ok',))
        d.close()
    def test_credit_note_unique_and_quantity_limits(self):
        d=db9()
        d.execute("INSERT INTO retail_purchase_returns VALUES(1,'r1',1,6,15000,'YER',1,'note','now')")
        d.commit()
        for row in [(2,'r1',1,1,2500,'YER',1,'note','now'),(2,'r2',1,5,12500,'YER',1,'note','now'),(2,'r2',1,0,0,'YER',1,'note','now'),(2,'r2',999,1,2500,'YER',1,'note','now')]:
            with self.assertRaises(sqlite3.IntegrityError):
                with d:d.execute('INSERT INTO retail_purchase_returns VALUES (?,?,?,?,?,?,?,?,?)',row)
        self.assertEqual(d.execute('SELECT SUM(quantity) FROM retail_purchase_returns').fetchone(),(6,))
        d.close()
    def test_credit_note_constraint_rollback(self):
        d=db9()
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute('UPDATE products SET quantity=0')
                d.execute("INSERT INTO retail_purchase_returns VALUES(1,'r1',1,11,27500,'YER',1,'note','now')")
        self.assertEqual(d.execute('SELECT quantity FROM products WHERE id=1').fetchone(),(8,))
        d.close()
    def test_activity_and_account_exact_sql(self):
        d=db9();journal(d)
        d.execute("INSERT INTO retail_journals VALUES(2,'refund',1,'YER',2,1,'2026-01-02','now')")
        d.execute("INSERT INTO retail_journal_pairs VALUES(2,1,'4100:SALES_RETURNS','1000:CASH',2500),(2,2,'1200:INVENTORY','5000:COGS',1000)")
        s=(ROOT/'lib/features/retail/data/journal_repository.dart').read_text()
        activity=re.search(r'activitySql = """(.*?)"""',s,re.S)[1]
        self.assertEqual(d.execute(activity).fetchall(),[('YER',10000,2500,4000,0,0)])
        account=re.search(r'accountEntriesSql = """(.*?)"""',s,re.S)[1]
        code='1000:CASH';rows=d.execute(account,[code,code,code,'YER',code,code,100,0]).fetchall()
        self.assertEqual([(r[6],r[7]) for r in rows],[(0,2500),(10000,0)])
        self.assertEqual(len(d.execute(account,[code,code,code,'USD',code,code,100,0]).fetchall()),0)
        d.close()
    def test_credit_note_reconciliation_actual_sql(self):
        d=db9();d.execute("UPDATE purchases SET status='received',remaining_amount=200,payment_type='credit'")
        d.execute("INSERT INTO retail_money_purchases VALUES(1,25000,'YER',1)")
        d.execute("INSERT INTO retail_purchase_returns VALUES(1,'r1',1,2,5000,'YER',1,'note','now')")
        source=(ROOT/'lib/features/retail/data/reconciliation_repository.dart').read_text()
        queries=[sql for sql in re.findall(r'^\s*\'[^\']+\':"([^\"]*)",$',source,re.M) if 'retail_purchase_returns' in sql]
        self.assertEqual(len(queries),2)
        self.assertEqual([d.execute(sql).fetchone()[0] for sql in queries],[0,1])
        d.execute("INSERT INTO retail_journals VALUES(1,'purchase_return',1,'YER',2,1,'2026-01-01','now')")
        d.execute("INSERT INTO retail_journal_pairs VALUES(1,1,'2000:SUPPLIER:1','1200:INVENTORY',5000)")
        self.assertEqual([d.execute(sql).fetchone()[0] for sql in queries],[0,0])
        d.close()
    def test_backup_table_roundtrip(self):
        d=db9();d.execute("INSERT INTO retail_purchase_returns VALUES(1,'r1',1,2,5000,'YER',1,'note','now')");d.commit()
        old=snapshot(d);names=list(old);names.remove('retail_product_units');names.insert(names.index('retail_product_base')+1,'retail_product_units')
        with d:
            d.execute('PRAGMA defer_foreign_keys=ON')
            for t in reversed(names):d.execute(f'DELETE FROM "{t}"')
            for t in names:
                cols,rows=old[t]
                for row in rows:d.execute(f'INSERT INTO "{t}" VALUES ({",".join("?" for _ in cols)})',row)
        self.assertEqual(snapshot(d),old);d.close()
    def test_integration_source_and_analyzer_gate(self):
        read=lambda f:(ROOT/f).read_text()
        self.assertIn('_applyRetailV9(db)',read('lib/core/database/database_helper.dart'))
        self.assertIn('PurchaseReturnRepository',read('lib/modules/manager/presentation/screens/purchase_detail_screen.dart'))
        self.assertIn('repo.bulkVariantPrices',read('lib/features/retail/presentation/retail_screens.dart'))
        self.assertIn('repo.fillVariantBarcodes',read('lib/features/retail/presentation/retail_screens.dart'))
        self.assertIn('ensureBarcodeAvailable',read('lib/modules/manager/data/repositories/product_repository.dart'))
        self.assertNotIn('--no-fatal-infos',read('VERIFY_AND_BUILD.ps1'))
        self.assertIn('--fatal-infos',read('VERIFY_AND_BUILD.ps1'))
if __name__=='__main__':unittest.main(verbosity=2)
