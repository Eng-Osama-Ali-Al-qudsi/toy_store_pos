"""V6 host checks: literal SQL and source retention; never a substitute for Dart tests."""
import re
import unittest
from contextlib import closing
from verify_v9 import db9, ROOT
from verify_v5 import fixture

class ReleaseV600(unittest.TestCase):
    def test_actual_trial_movement_sql(self):
        with closing(db9()) as db:
            fixture(db)
            db.execute("INSERT INTO retail_journals VALUES(3,'manual',1,'USD',2,1,'2026-01-02','now')")
            db.execute("INSERT INTO retail_journal_pairs VALUES(3,1,'1000:CASH','2990:UNCLASSIFIED',200)")
            source=(ROOT/'lib/features/retail/data/journal_repository.dart').read_text()
            sql=re.search(r'trialMovementSql = """(.*?)"""',source,re.S)[1]
            rows=db.execute(sql,['2026-01-02']*4).fetchall()
            for currency in ('YER','USD'):
                group=[r for r in rows if r[0]==currency]
                self.assertTrue(group)
                self.assertEqual(sum(r[2] for r in group),sum(r[3] for r in group))
                self.assertEqual(sum(r[4] for r in group),sum(r[5] for r in group))
                self.assertTrue(all(r[4]==0 or r[5]==0 for r in group))
            self.assertEqual(db.execute(sql,['2026-01-03']*4).fetchall(),[])

    def test_display_setting_keys_compatible_with_schema(self):
        with closing(db9()) as db:
            before=db.execute('SELECT * FROM products').fetchall()
            source=(ROOT/'lib/core/store/store_provider.dart').read_text()
            keys=re.search(r"for\(final key in \[(.*?)\]\) \{",source,re.S)[1]
            keys=re.findall(r"'([^']+)'",keys)
            self.assertEqual(len(keys),8)
            self.assertNotIn('default_currency',keys)
            self.assertNotIn('retail_business_id',keys)
            for key in keys:
                db.execute("INSERT OR REPLACE INTO store_settings(key,value) VALUES(?,?)",(key,'synthetic'))
            self.assertEqual(db.execute('SELECT * FROM products').fetchall(),before)
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])

    def test_new_sources_have_local_import_targets_and_strict_gates(self):
        for p in (ROOT/'lib').rglob('*.dart'):
            for ref in re.findall(r"^import '([^']+)';",p.read_text(),re.M):
                if not ref.startswith(('dart:','package:')):
                    self.assertTrue((p.parent/ref).is_file(),str(p)+': '+ref)
        self.assertIn('--fatal-infos', (ROOT/'VERIFY_AND_BUILD.ps1').read_text())
        self.assertRegex((ROOT/'pubspec.yaml').read_text(), r'(?m)^version: (?:6\.0\.0\+9|7\.0\.0\+10|7\.0\.1\+11|8\.0\.0\+12|9\.0\.0\+13|9\.1\.0\+14|9\.1\.1\+15)$')
        self.assertIn('await _insertProduct(tx,actor,draft.product,draft.fields)',(ROOT/'lib/modules/manager/data/repositories/product_repository.dart').read_text())

if __name__=='__main__': unittest.main(verbosity=2)
