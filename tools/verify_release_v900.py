"""V9 host: run literal migration SQL and inspect source contracts, not Flutter."""
import re, unittest
from contextlib import closing
from verify_v9 import ROOT, db9
from verify_release_v700 import upgrade, credit_fixture

DDL = re.findall(r'^\s*"(ALTER TABLE sales ADD COLUMN .*?)",\s*$', (ROOT/'lib/core/store/receipt_schema.dart').read_text(), re.M)
COLS = [sql.split()[-2] for sql in DDL]

class ReleaseV900(unittest.TestCase):
    def test_actual_additive_receipt_schema_preserves_financial_rows(self):
        with closing(db9()) as db:
            upgrade(db);credit_fixture(db)
            tables=[r[0] for r in db.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name")]
            before={t:db.execute(f'SELECT * FROM "{t}"').fetchall() for t in tables}
            self.assertEqual(len(DDL),4)
            for sql in DDL:db.execute(sql)
            self.assertEqual([r[1] for r in db.execute('PRAGMA table_info(sales)')][-4:],COLS)
            for t,rows in before.items():
                actual=db.execute(f'SELECT * FROM "{t}"').fetchall()
                self.assertEqual([r[:-4] for r in actual] if t=='sales' else actual,rows,t)
            self.assertTrue(all(all(v is None for v in r) for r in db.execute('SELECT '+','.join(COLS)+' FROM sales')))
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])
    def test_snapshot_storage_survives_identity_edit_and_rollback(self):
        with closing(db9()) as db:
            upgrade(db);credit_fixture(db)
            for sql in DDL:db.execute(sql)
            db.execute("UPDATE sales SET receipt_footer_snapshot='Original',receipt_template_snapshot='compact',receipt_terms_snapshot='Terms' WHERE id=91")
            db.execute("INSERT OR REPLACE INTO store_settings(key,value) VALUES('receipt_footer','New')")
            db.commit()
            db.execute('BEGIN')
            db.execute("UPDATE sales SET receipt_footer_snapshot='Wrong' WHERE id=91")
            db.rollback()
            self.assertEqual(db.execute('SELECT receipt_footer_snapshot,receipt_template_snapshot,total_amount FROM sales WHERE id=91').fetchone(),('Original','compact',100000.0))
            self.assertEqual(db.execute('PRAGMA integrity_check').fetchone(),('ok',))
    def test_snapshot_and_backup_wiring(self):
        self.assertIn('...await ReceiptPresentation.capture(txn, settings)',(ROOT/'lib/modules/manager/data/repositories/sale_repository.dart').read_text())
        b=(ROOT/'lib/features/retail/data/backup_repository.dart').read_text()
        self.assertIn('payload[\'version\']==10 && hasReceipt',b)
        self.assertIn('row[column]=null',b)
        self.assertIn('universal-retail-v11',b)
        self.assertIn("table=='sales'&&row['receipt_logo_snapshot']!=null",b)
        self.assertIn('v9_presentation_test.dart',(ROOT/'VERIFY_AND_BUILD.ps1').read_text())
if __name__=='__main__':unittest.main(verbosity=2)
