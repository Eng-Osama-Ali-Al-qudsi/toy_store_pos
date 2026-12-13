"""V8 host checks: source invariants and literal SQLite schema only, not Flutter."""
import hashlib
import re
import unittest
from contextlib import closing
from verify_release_v700 import upgrade
from verify_v9 import db9, ROOT


class ReleaseV800(unittest.TestCase):
    def test_operator_fixed_test_is_exact(self):
        data = (ROOT / 'test/v7_receipt_widget_test.dart').read_bytes()
        self.assertEqual(hashlib.sha256(data).hexdigest(),
                         '5dbf400d4df174cf3cb939477424a941d98cb912a48916c935dea618fdf3d829')
        self.assertIn(b'ChangeNotifierProvider<StoreProvider>.value(', data)

    def test_bootstrap_tables_accept_zero_wallet_and_rollback(self):
        # Fixture only; Dart transaction is exercised by v8_experience_test.dart.
        with closing(db9()) as db:
            upgrade(db)
            db.commit()
            before = db.execute('SELECT count(*) FROM wallets').fetchone()[0]
            db.execute('BEGIN')
            db.execute("INSERT INTO wallets(uuid,name,initial_balance,current_balance,created_by) VALUES('v8-test','Bootstrap wallet',0,0,1)")
            db.execute("INSERT INTO retail_units(name,dimension) VALUES('V8 bundle','count')")
            db.execute("INSERT OR REPLACE INTO store_settings(key,value) VALUES('brand_font_percent','115')")
            self.assertEqual(db.execute("SELECT current_balance FROM wallets WHERE uuid='v8-test'").fetchone()[0], 0)
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(), [])
            db.rollback()
            self.assertEqual(db.execute('SELECT count(*) FROM wallets').fetchone()[0], before)
            self.assertIsNone(db.execute("SELECT id FROM retail_units WHERE name='V8 bundle'").fetchone())

    def test_signing_draft_and_version_source_guards(self):
        gradle = (ROOT / 'android/app/build.gradle').read_text()
        self.assertNotIn('signingConfig = signingConfigs.debug', gradle)
        for key in ('RETAIL_KEYSTORE_PATH','RETAIL_KEYSTORE_PASSWORD','RETAIL_KEY_ALIAS','RETAIL_KEY_PASSWORD'):
            self.assertIn("System.getenv('%s')" % key, gradle)
        self.assertIn('throw new GradleException', gradle)
        draft = (ROOT / 'lib/core/store/setup_draft.dart').read_text()
        keys = re.search(r'allowed = <String>\{(.*?)\};', draft, re.S)[1]
        self.assertNotIn('password', keys.lower())
        self.assertIn('sanitize(fields)', draft)
        self.assertIn('postFirstManager(txn, user, storeProfile, initialOptions)',
                      (ROOT / 'lib/core/rbac/auth/auth_service.dart').read_text())
        self.assertRegex((ROOT / 'VERIFY_AND_BUILD.ps1').read_text(), r'(?:8\.0\.0\+12|9\.0\.0\+13|9\.1\.0\+14|9\.1\.1\+15)')
        self.assertIn('--fatal-infos', (ROOT / 'VERIFY_AND_BUILD.ps1').read_text())


if __name__ == '__main__':
    unittest.main(verbosity=2)
