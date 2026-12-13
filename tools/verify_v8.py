"""Executes exact V8 SQLite DDL and report SQL; not Dart or UI execution."""
import re, sqlite3, unittest
from verify_v7 import db7, snapshot, ROOT
DDL=re.findall(r'^\s*"(.*)",\s*$',(ROOT/'lib/features/retail/data/accounting_schema.dart').read_text(),re.M)

def upgrade8(d):
    with d:
        for sql in DDL:d.execute(sql)
        d.execute('PRAGMA user_version=8')

def journal(d, source='sale', source_id=1):
    d.execute("INSERT INTO retail_journals(id,source_type,source_id,currency,scale,actor_id,business_date,created_at) VALUES(1,?,?,'YER',2,1,'2026-01-01','now')",(source,source_id))
    d.execute("INSERT INTO retail_journal_pairs VALUES(1,1,'1000:CASH','4000:SALES',10000),(1,2,'5000:COGS','1200:INVENTORY',5000)")

class V8(unittest.TestCase):
    def test_migration_all_old_rows_and_columns(self):
        d=db7();d.execute("INSERT INTO retail_money_items VALUES(1,5000,2500,10000)");d.commit();old=snapshot(d);upgrade8(d)
        for t,(cols,rows) in old.items():
            self.assertEqual(d.execute(f'SELECT {",".join(cols)} FROM "{t}" ORDER BY rowid').fetchall(),rows,t)
        self.assertEqual(len(snapshot(d)),54)
        self.assertIsNone(d.execute('SELECT cost_total_minor FROM retail_money_items').fetchone()[0])
        self.assertEqual(d.execute('PRAGMA foreign_key_check').fetchall(),[])
        self.assertEqual(d.execute('PRAGMA integrity_check').fetchone(),('ok',))
    def test_fresh_schema(self):
        d=db7(False);upgrade8(d)
        self.assertEqual(d.execute('PRAGMA user_version').fetchone(),(8,))
        self.assertEqual(len(snapshot(d)),54)
    def test_actual_journal_report_balanced(self):
        d=db7();upgrade8(d);journal(d)
        sql=re.search(r"movementsSql = '''(.*?)'''",(ROOT/'lib/features/retail/data/journal_repository.dart').read_text(),re.S)[1]
        rows=d.execute(sql).fetchall()
        self.assertEqual(sum(r[2] for r in rows),15000);self.assertEqual(sum(r[3] for r in rows),15000)
        self.assertEqual(dict((r[1],r[2]-r[3]) for r in rows),{'1000:CASH':10000,'1200:INVENTORY':-5000,'4000:SALES':-10000,'5000:COGS':5000})
    def test_journal_reject_duplicate_rolls_back(self):
        d=db7();upgrade8(d);journal(d);d.commit()
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute('UPDATE products SET quantity=3 WHERE id=1')
                d.execute("INSERT INTO retail_journals(source_type,source_id,currency,scale,actor_id,business_date,created_at) VALUES('sale',1,'YER',2,1,'now','now')")
        self.assertEqual(d.execute('SELECT quantity FROM products WHERE id=1').fetchone(),(8,))
    def test_journal_invalid_amount_account_fk(self):
        d=db7();upgrade8(d);journal(d)
        for row in [(1,3,'A','B',0),(1,3,'A','A',1),(1,3,'A','B',0.5),(999,1,'A','B',10)]:
            with self.assertRaises(sqlite3.IntegrityError):d.execute('INSERT INTO retail_journal_pairs VALUES(?,?,?,?,?)',row)
    def test_batch_constraints_and_actual_fefo_sql(self):
        d=db7();upgrade8(d)
        d.execute("INSERT INTO retail_batch_products VALUES(1,'now')")
        d.execute("INSERT INTO retail_purchase_batch_info VALUES(1,'L1',NULL,'2099-02-01')")
        d.execute("INSERT INTO retail_batches VALUES(1,1,1,'L1',NULL,'2099-02-01',10,8,2500)")
        sql=re.search(r"where:'(product_id=\? AND remaining_quantity>0 AND expires_on>=\?)'",(ROOT/'lib/features/retail/data/batch_repository.dart').read_text())[1]
        self.assertEqual(d.execute(f'SELECT id FROM retail_batches WHERE {sql} ORDER BY expires_on,id',(1,'2099-01-01')).fetchall(),[(1,)])
        self.assertEqual(d.execute(f'SELECT id FROM retail_batches WHERE {sql} ORDER BY expires_on,id',(1,'2099-03-01')).fetchall(),[])
        with self.assertRaises(sqlite3.IntegrityError):d.execute('UPDATE retail_batches SET remaining_quantity=-1')
        d.execute('INSERT INTO retail_batch_sales VALUES(1,1,2,0)')
        with self.assertRaises(sqlite3.IntegrityError):d.execute('UPDATE retail_batch_sales SET returned_quantity=3')
    def test_v8_backup_schema_roundtrip(self):
        d=db7();upgrade8(d);journal(d);d.commit();old=snapshot(d);names=list(old)
        names.remove('retail_product_units');names.insert(names.index('retail_product_base')+1,'retail_product_units')
        with d:
            d.execute('PRAGMA defer_foreign_keys=ON')
            for t in reversed(names):d.execute(f'DELETE FROM "{t}"')
            for t in names:
                cols,rows=old[t]
                for row in rows:d.execute(f'INSERT INTO "{t}" VALUES ({",".join("?" for _ in cols)})',row)
        self.assertEqual(snapshot(d),old)
    def test_actual_profit_sql_preexisting_rows(self):
        d=db7();upgrade8(d)
        source=(ROOT/'lib/modules/manager/data/repositories/sale_repository.dart').read_text()
        sql=re.search(r"'''\s*(SELECT COALESCE\(SUM\(si.profit_amount .*?)'''",source,re.S)[1]
        sql=sql.replace('${DatabaseConstants.tableSaleItems}','sale_items').replace('${DatabaseConstants.tableSales}','sales')
        self.assertEqual(d.execute(sql,('2026-01-01','2026-01-02')).fetchone(),(50,))
    def test_actual_profit_sql_batch_return(self):
        d=db7();upgrade8(d)
        d.execute("INSERT INTO retail_batch_products VALUES(1,'now')")
        d.execute("INSERT INTO retail_batches VALUES(1,1,1,'A',NULL,'2099-02-01',10,8,2500)")
        d.execute("INSERT INTO retail_batch_sales VALUES(1,1,2,1)")
        d.execute("INSERT INTO returns(id,uuid,sale_id,return_date,created_by,total_refund) VALUES(1,'r1',1,'2026-01-01',1,50)")
        d.execute("INSERT INTO retail_refunds(request_id,return_id,amount_minor,currency) VALUES('r',1,5000,'YER')")
        d.execute("INSERT INTO retail_refund_lines VALUES(1,1,1,5000)")
        d.execute("INSERT INTO retail_batch_returns VALUES(1,1,1,1)")
        d.execute("UPDATE sale_items SET purchase_price_at_sale=30,profit_amount=40 WHERE id=1")
        sql=re.search(r"'''\s*(SELECT COALESCE\(SUM\(si.profit_amount .*?)'''",(ROOT/'lib/modules/manager/data/repositories/sale_repository.dart').read_text(),re.S)[1]
        sql=sql.replace('${DatabaseConstants.tableSaleItems}','sale_items').replace('${DatabaseConstants.tableSales}','sales')
        self.assertEqual(d.execute(sql,('2026-01-01','2026-01-02')).fetchone(),(15,))
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_batch_returns VALUES(1,1,1,2)")
    def test_actual_sellable_query(self):
        d=db7();upgrade8(d)
        d.execute("INSERT INTO retail_batch_products VALUES(1,'now')")
        d.execute("INSERT INTO retail_batches VALUES(1,1,1,'A',NULL,'2099-02-01',10,8,2500)")
        source=(ROOT/'lib/modules/manager/data/repositories/product_repository.dart').read_text()
        sql=re.search(r'rawQuery\("(SELECT p\.\*, CASE WHEN t\.product_id IS NULL .*?)"',source)[1]
        self.assertEqual(d.execute(sql,('2099-01-01',)).fetchone()[-1],8)
        self.assertEqual(d.execute(sql,('2099-03-01',)).fetchone()[-1],0)
        self.assertEqual(d.execute('SELECT quantity FROM products').fetchone(),(8,))
    def test_integration_wiring(self):
        read=lambda path:(ROOT/path).read_text()
        for f in ['sale','purchase','expense','supplier_payment','cashbox','wallet']:
            self.assertIn('JournalRepository.post',read(f'lib/modules/manager/data/repositories/{f}_repository.dart'))
        self.assertIn('BatchRepository.sell',read('lib/modules/manager/data/repositories/sale_repository.dart'))
        self.assertIn('BatchRepository.restore',read('lib/features/retail/data/refund_repository.dart'))
        self.assertIn('BatchRepository.receive',read('lib/modules/manager/data/repositories/purchase_repository.dart'))
        self.assertIn('JournalScreen()',read('lib/features/retail/presentation/retail_screens.dart'))
        self.assertIn('BatchScreen(productId:id)',read('lib/features/retail/presentation/retail_screens.dart'))
if __name__=='__main__':unittest.main(verbosity=2)
