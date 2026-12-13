"""SQLite execution of actual V7 DDL and reference simulations. Does NOT run Flutter/Dart repositories."""
import unittest, sqlite3, pathlib, re, json, hashlib, zipfile
from verify_source import ROOT,setup,fixture,migrate
from verify_v6 import upgrade as upgrade6
DDL=re.findall(r'^\s*"(.*)",\s*$',(ROOT/'lib/features/retail/data/closure_schema.dart').read_text(),re.M)
def upgrade7(d):
    with d:
        for sql in DDL:d.execute(sql)
        d.execute('PRAGMA user_version=7')
def db7(with_fixture=True):
    d=setup()
    if with_fixture:fixture(d)
    migrate(d);upgrade6(d);upgrade7(d);return d
def snapshot(d):
    return {name:([x[1] for x in d.execute(f'PRAGMA table_info("{name}")')],d.execute(f'SELECT * FROM "{name}" ORDER BY rowid').fetchall()) for name, in d.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")}
def fixture_count(d):
    d.execute("INSERT INTO inventory_counts(id,uuid,count_date,created_by) VALUES(1,'count1','2026-12-12',1)")
    d.execute("INSERT INTO inventory_count_items(id,uuid,inventory_count_id,product_id,system_quantity,counted_quantity,difference,counted,movement_checkpoint) VALUES(1,'count-item',1,1,8,6,-2,1,1)")
    d.commit()
def post_count_reference(d):
    # Mirrors count predicates, not actual Dart execution.
    with d:
        for i,p,q,actual,done,checkpoint in d.execute('SELECT id,product_id,system_quantity,counted_quantity,counted,movement_checkpoint FROM inventory_count_items WHERE inventory_count_id=1'):
            if not done or checkpoint is None:raise ValueError('incomplete')
            if d.execute('SELECT quantity FROM products WHERE id=?',(p,)).fetchone()[0]!=q or d.execute('SELECT COALESCE(MAX(id),0) FROM inventory_movements WHERE product_id=?',(p,)).fetchone()[0]!=checkpoint:raise ValueError('stale')
            d.execute('UPDATE products SET quantity=? WHERE id=?',(actual,p))
            d.execute("INSERT INTO inventory_movements(uuid,product_id,movement_type,quantity,quantity_before,quantity_after,reference_type,reference_id,created_by) VALUES('count-post',?,'ADJUSTMENT',?,?,?,'inventory_count',1,1)",(p,actual-q,q,actual))
        d.execute("UPDATE inventory_counts SET status='completed' WHERE id=1")
class V7(unittest.TestCase):
    def test_v6_to_v7_preserves_all_columns_and_rows(self):
        d=setup();fixture(d);migrate(d);upgrade6(d)
        d.execute("INSERT INTO retail_fields(id,name,kind) VALUES(1,'Size','text')")
        d.execute("INSERT INTO retail_field_values VALUES(1,1,'42','2026-12-12')")
        d.execute("INSERT INTO inventory_counts(id,uuid,count_date,created_by) VALUES(1,'old-count','2026-12-12',1)")
        d.execute("INSERT INTO inventory_count_items(uuid,inventory_count_id,product_id,system_quantity,counted_quantity,difference) VALUES('old-line',1,1,8,7,-1)");d.commit()
        old=snapshot(d);upgrade7(d)
        self.assertEqual(len(old),45)
        self.assertEqual(len(snapshot(d)),47)
        for t,(cols,rows) in old.items(): self.assertEqual(d.execute(f'SELECT {",".join(cols)} FROM "{t}" ORDER BY rowid').fetchall(),rows,t)
        self.assertEqual(d.execute('SELECT counted,movement_checkpoint FROM inventory_count_items').fetchone(),(1,None))
        self.assertEqual(d.execute('PRAGMA foreign_key_check').fetchall(),[])
        self.assertEqual(d.execute('PRAGMA integrity_check').fetchone(),('ok',))
    def test_fresh_v7_schema(self):
        d=db7(False);self.assertEqual(len(snapshot(d)),47);self.assertEqual(d.execute('PRAGMA user_version').fetchone(),(7,));self.assertEqual(d.execute('PRAGMA integrity_check').fetchone(),('ok',))
    def test_field_history_reference_and_rollback(self):
        d=db7();d.execute("INSERT INTO retail_fields(id,name,kind,required) VALUES(1,'Size','text',1)");d.commit()
        with d:
            d.execute("INSERT INTO retail_field_values VALUES(1,1,'42','now')")
            d.execute("INSERT INTO retail_field_history(field_id,product_id,event,after_value,actor_id,created_at) VALUES(1,1,'value','42',1,'now')")
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute("UPDATE retail_field_values SET value='43'")
                d.execute("INSERT INTO retail_field_history(field_id,product_id,event,after_value,actor_id,created_at) VALUES(1,1,'value','43',999,'now')")
        self.assertEqual(d.execute('SELECT value FROM retail_field_values').fetchone(),('42',));self.assertEqual(d.execute('SELECT COUNT(*) FROM retail_field_history').fetchone(),(1,))
    def test_held_cart_has_no_stock_or_cash_effect(self):
        d=db7();before=snapshot(d)
        d.execute("INSERT INTO retail_held_carts VALUES('cart',2,'draft','[]','now')")
        after=snapshot(d)
        for t in before:
            if t!='retail_held_carts':self.assertEqual(before[t],after[t],t)
        self.assertEqual(d.execute("SELECT COUNT(*) FROM retail_held_carts WHERE id='cart' AND user_id=1").fetchone(),(0,))
        with self.assertRaises(sqlite3.IntegrityError):d.execute("INSERT INTO retail_held_carts VALUES('cart',2,'dup','[]','now')")
    def test_held_cart_atomic_removal_reference(self):
        d=db7();d.execute("INSERT INTO retail_held_carts VALUES('cart',2,'draft','[]','now')");d.commit()
        with self.assertRaises(sqlite3.IntegrityError):
            with d:
                d.execute("DELETE FROM retail_held_carts WHERE id='cart' AND user_id=2")
                d.execute("UPDATE products SET quantity=7 WHERE id=1")
                d.execute("INSERT INTO sales(uuid,invoice_number,sale_date,payment_method,sold_by) VALUES('dup','INV-1','now','cash',2)")
        self.assertEqual(d.execute('SELECT COUNT(*) FROM retail_held_carts').fetchone(),(1,));self.assertEqual(d.execute('SELECT quantity FROM products').fetchone(),(8,))
    def test_inventory_count_post_reference(self):
        d=db7();fixture_count(d);post_count_reference(d);self.assertEqual(d.execute('SELECT quantity FROM products').fetchone(),(6,));self.assertEqual(d.execute('SELECT status FROM inventory_counts').fetchone(),('completed',));self.assertEqual(d.execute("SELECT quantity FROM inventory_movements WHERE reference_type='inventory_count'").fetchone(),(-2,))
    def test_inventory_count_rejects_stale_net_zero_reference(self):
        d=db7();fixture_count(d)
        with d:d.execute("INSERT INTO inventory_movements(uuid,product_id,movement_type,quantity,quantity_before,quantity_after,created_by) VALUES('other',1,'ADJUSTMENT',0,8,8,1)")
        with self.assertRaises(ValueError):post_count_reference(d)
        self.assertEqual(d.execute('SELECT quantity FROM products').fetchone(),(8,));self.assertEqual(d.execute('SELECT status FROM inventory_counts').fetchone(),('in_progress',))
    def test_inventory_count_rejects_incomplete_reference(self):
        d=db7();fixture_count(d);d.execute('UPDATE inventory_count_items SET counted=0');d.commit()
        with self.assertRaises(ValueError):post_count_reference(d)
        self.assertEqual(d.execute('SELECT quantity FROM products').fetchone(),(8,))
        with self.assertRaises(sqlite3.IntegrityError):d.execute('UPDATE inventory_count_items SET counted=2')
    def test_reconciliation_actual_queries(self):
        from verify_release_v700 import upgrade
        from verify_v9 import db9
        d=db9();upgrade(d);source=(ROOT/'lib/features/retail/data/reconciliation_repository.dart').read_text();queries=re.findall(r"^\s*'[^']+':(?:'([^']*)'|\"([^\"]*)\"),$",source,re.M)
        # Keep the original twelve diagnostic assertions against the current additive schema.
        queries=[(a,b) for a,b in queries if "retail_purchase_returns" not in (a or b)]
        self.assertEqual(len(queries),12)
        results=[d.execute(a or b).fetchone()[0] for a,b in queries];self.assertEqual(results[:10],[1,0,0,0,1,0,0,0,0,0])
        d.execute("INSERT INTO retail_money_sales VALUES(1,9900,2,'YER')");self.assertEqual(d.execute(queries[1][0] or queries[1][1]).fetchone(),(1,))
    def test_v7_backup_roundtrip_sql_reference(self):
        d=db7();fixture_count(d);d.execute("INSERT INTO retail_held_carts VALUES('cart',2,'draft','[]','now')");d.commit();before=snapshot(d);names=list(before)
        names.remove('retail_product_units');names.insert(names.index('retail_product_base')+1,'retail_product_units')
        with d:
            d.execute('PRAGMA defer_foreign_keys=ON')
            for t in reversed(names):d.execute(f'DELETE FROM "{t}"')
            for t in names:
                cols,rows=before[t]
                for row in rows:d.execute(f'INSERT INTO "{t}" VALUES ({",".join("?" for _ in cols)})',row)
            self.assertEqual(d.execute('PRAGMA foreign_key_check').fetchall(),[])
        self.assertEqual(snapshot(d),before)
    def test_crypto_reference_envelope_tamper(self):
        # Python cryptography, not the Dart package: independent format reference.
        from cryptography.hazmat.primitives.ciphers.aead import AESGCM
        from cryptography.exceptions import InvalidTag
        import os
        salt=os.urandom(16);nonce=os.urandom(12);key=hashlib.pbkdf2_hmac('sha256',b'test passphrase only',salt,600000,32);data=b'private fixture';enc=AESGCM(key).encrypt(nonce,data,b'URP7');env=b'URP7'+salt+nonce+enc[-16:]+enc[:-16]
        self.assertEqual(AESGCM(key).decrypt(env[20:32],env[48:]+env[32:48],env[:4]),data)
        damaged=bytearray(env);damaged[-1]^=1
        with self.assertRaises(InvalidTag):AESGCM(key).decrypt(damaged[20:32],damaged[48:]+damaged[32:48],damaged[:4])
    def test_new_source_wiring(self):
        read=lambda p:(ROOT/p).read_text()
        self.assertIn('_applyRetailV7(db)',read('lib/core/database/database_helper.dart'))
        self.assertIn('saveValuesInTransaction(tx,actor,id,fields)',read('lib/modules/manager/data/repositories/product_repository.dart'))
        self.assertIn('heldCartId: _heldCartId',read('lib/modules/worker/presentation/screens/worker_pos_screen.dart'))
        self.assertIn("txn.delete('retail_held_carts'",read('lib/modules/manager/data/repositories/sale_repository.dart'))
        self.assertIn('InventoryCountScreen()',read('lib/features/retail/presentation/retail_screens.dart'))
        self.assertIn('BackupCipher.encrypt',read('lib/features/retail/data/backup_repository.dart'))
if __name__=='__main__':unittest.main(verbosity=2)
