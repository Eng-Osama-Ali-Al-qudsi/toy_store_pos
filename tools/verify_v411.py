"""Host validation of the literal SQL in the formerly blocked Dart fixtures.
No Flutter execution or substitution of the production business rules.
"""
import re
import unittest
from contextlib import closing
from verify_source import ROOT, setup, MIGRATION
from verify_v6 import DDL as V6
from verify_v7 import DDL as V7
from verify_v8 import DDL as V8
from verify_v9 import DDL as V9


class Stabilization(unittest.TestCase):
    def check_fixture(self, file, ddl, expected_tables):
        text = (ROOT / 'test' / file).read_text(encoding='utf-8')
        section = text.split('setUp(() async {', 1)[1].split('tearDown(', 1)[0]
        statements = re.findall(r'await db\.execute\("([^"\n]+)"\)', section)
        self.assertGreaterEqual(len(statements), 6)
        with closing(setup()) as db:
            for sql in ddl:
                db.execute(sql)
            for sql in statements:
                db.execute(sql)
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(), [])
            self.assertEqual(db.execute('PRAGMA integrity_check').fetchone(), ('ok',))
            self.assertEqual(db.execute("SELECT count(*) FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'").fetchone()[0], expected_tables)

    def test_v8_literal_fixture_sql(self):
        self.check_fixture('v8_integration_test.dart', [*MIGRATION, *V6, *V7, *V8], 54)

    def test_v9_literal_fixture_sql(self):
        self.check_fixture('v9_integration_test.dart', [*MIGRATION, *V6, *V7, *V8, *V9], 55)

    def test_stabilization_dependency_and_strict_analysis_gate(self):
        spec = (ROOT / 'pubspec.yaml').read_text(encoding='utf-8')
        dev = spec.split('dev_dependencies:', 1)[1].split('\nflutter:', 1)[0]
        self.assertRegex(dev, r'(?m)^  sqflite_common_ffi: 2\.3\.5$')
        self.assertRegex(dev, r'(?m)^  sqlite3: 2\.9\.4$')
        script = (ROOT / 'VERIFY_AND_BUILD.ps1').read_text(encoding='utf-8')
        self.assertIn('--fatal-infos', script)
        self.assertIn('--fatal-warnings', script)
        self.assertNotIn('--no-fatal-infos', script)
        self.assertNotIn('--android-skip-build-dependency-validation', script)
