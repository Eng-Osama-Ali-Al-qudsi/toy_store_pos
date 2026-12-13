"""Host SQL tests only: execute literal V10 schema and actual balance/report SQL.
Dart repository execution belongs to flutter test, not these checks."""
import re, unittest, sqlite3
from contextlib import closing
from verify_v9 import db9, ROOT
from verify_v7 import snapshot
from verify_v5 import queries
DDL=re.findall(r'^\s*"(.*)",\s*$',(ROOT/'lib/features/retail/data/credit_schema.dart').read_text(),re.M)
BALANCE=re.search(r"balanceSql = '''(.*?)'''",(ROOT/'lib/features/retail/data/credit_repository.dart').read_text(),re.S)[1]

def upgrade(db):
    for sql in DDL:db.execute(sql)
    db.execute('PRAGMA user_version=10')

def credit_fixture(db):
    db.executescript("""
    INSERT INTO customers(id,uuid,full_name,total_purchases,total_debt) VALUES(91,'credit-c','Customer',100000,70000);
    INSERT INTO sales(id,uuid,invoice_number,sale_date,subtotal,total_amount,payment_method,payment_status,sold_by,customer_id,currency_snapshot) VALUES(91,'credit-s','CREDIT','2026-12-13',100000,100000,'mixed','partial',1,91,'YER');
    INSERT INTO retail_money_sales VALUES(91,10000000,2,'YER');
    INSERT INTO customer_debts(id,uuid,customer_id,sale_id,amount,paid_amount,remaining_amount,due_date) VALUES(91,'credit-d',91,91,70000,0,70000,'2027-01-13');
    INSERT INTO retail_credit_limits VALUES(91,10000000);
    INSERT INTO retail_credit_terms VALUES(91,91,'YER',7000000,3000000,0,NULL,'2027-01-13');
    INSERT INTO payments(id,uuid,sale_id,payment_method,amount) VALUES(91,'credit-p',91,'cash',30000);
    INSERT INTO retail_journals VALUES(91,'sale',91,'YER',2,1,'2026-12-13','now');
    INSERT INTO retail_journal_pairs VALUES(91,1,'1000:CASH','4000:SALES',3000000),(91,2,'1100:CUSTOMER:91','4000:SALES',7000000);
    """)

class ReleaseV700(unittest.TestCase):
    def test_additive_migration_preserves_all_v9_rows(self):
        with closing(db9()) as db:
            old=snapshot(db);upgrade(db)
            new=snapshot(db)
            for table in old:self.assertEqual(old[table],new[table],table)
            self.assertEqual(len(new),59)
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])
            self.assertEqual(db.execute('PRAGMA integrity_check').fetchone(),('ok',))
            self.assertEqual(db.execute('PRAGMA user_version').fetchone(),(10,))
    def test_exact_balance_and_existing_report_query_after_collection(self):
        with closing(db9()) as db:
            upgrade(db);credit_fixture(db)
            db.row_factory=sqlite3.Row
            self.assertEqual(db.execute(BALANCE).fetchone()['remaining_minor'],7000000)
            db.executescript("""
            INSERT INTO payments(id,uuid,sale_id,payment_method,amount) VALUES(92,'credit-p2',91,'cash',20000);
            INSERT INTO retail_credit_receipts VALUES(92,'receipt',91,92,2000000,1,'2026-12-14','now');
            UPDATE customer_debts SET paid_amount=20000,remaining_amount=50000 WHERE id=91;
            UPDATE customers SET total_debt=50000 WHERE id=91;
            INSERT INTO retail_journals VALUES(92,'customer_receipt',92,'YER',2,1,'2026-12-14','now');
            INSERT INTO retail_journal_pairs VALUES(92,1,'1000:CASH','1100:CUSTOMER:91',2000000);
            """)
            self.assertEqual(db.execute(BALANCE).fetchone()['remaining_minor'],5000000)
            query=next(q for q in queries('lib/modules/manager/data/repositories/report_repository.dart') if 'as cash_total' in q.lower())
            self.assertEqual(db.execute(query,['2026-12-13','2026-12-14']).fetchone()[0],50000)
            ledger=db.execute("SELECT SUM(CASE WHEN debit_account='1100:CUSTOMER:91' THEN amount_minor ELSE -amount_minor END) FROM retail_journal_pairs WHERE debit_account='1100:CUSTOMER:91' OR credit_account='1100:CUSTOMER:91'").fetchone()[0]
            self.assertEqual(ledger,5000000)
            with self.assertRaises(sqlite3.IntegrityError):
                db.execute("INSERT INTO retail_credit_receipts VALUES(93,'receipt',91,92,2000000,1,'2026-12-14','now')")
    def test_refund_allocation_guard_and_rollback(self):
        with closing(db9()) as db:
            upgrade(db);credit_fixture(db)
            db.execute("INSERT INTO returns(id,uuid,sale_id,return_date,total_refund,created_by) VALUES(91,'credit-return',91,'2026-12-14',10000,1)")
            db.execute("INSERT INTO retail_refunds(request_id,return_id,amount_minor,currency) VALUES('credit-return',91,1000000,'YER')")
            db.commit()
            with self.assertRaises(sqlite3.IntegrityError):
                with db:
                    db.execute("UPDATE customers SET total_debt=0 WHERE id=91")
                    db.execute("INSERT INTO retail_credit_refund_allocations VALUES(91,91,'1100:CUSTOMER:91',1000001)")
            self.assertEqual(db.execute('SELECT total_debt FROM customers WHERE id=91').fetchone()[0],70000)
            db.execute("INSERT INTO retail_credit_refund_allocations VALUES(91,91,'1100:CUSTOMER:91',1000000)")
            db.row_factory=sqlite3.Row
            self.assertEqual(db.execute(BALANCE).fetchone()['remaining_minor'],6000000)
    def test_actual_credit_report_groups_currency_and_overdue(self):
        source=(ROOT/'lib/features/retail/data/credit_repository.dart').read_text()
        report=re.search(r'reportSql = """(.*?)"""',source,re.S)[1].replace('$balanceSql',BALANCE)
        with closing(db9()) as db:
            upgrade(db);credit_fixture(db)
            self.assertEqual(db.execute(report,['2026-12-14']).fetchall(),[('YER',7000000,0)])
            self.assertEqual(db.execute(report,['2027-01-14']).fetchall(),[('YER',7000000,7000000)])
    def test_source_guard_and_dependencies(self):
        self.assertIn('_applyRetailV10(db)',(ROOT/'lib/core/database/database_helper.dart').read_text())
        self.assertIn('CreditRepository.open(txn',(ROOT/'lib/modules/manager/data/repositories/sale_repository.dart').read_text())
        self.assertIn('CreditRepository.allocateRefund',(ROOT/'lib/features/retail/data/refund_repository.dart').read_text())
        self.assertIn('CreditRepository.verifyBalances(tx)',(ROOT/'lib/features/retail/data/backup_repository.dart').read_text())
        self.assertRegex((ROOT/'pubspec.yaml').read_text(), r'(?m)^version: (?:7\.0\.0\+10|7\.0\.1\+11|8\.0\.0\+12|9\.0\.0\+13|9\.1\.0\+14|9\.1\.1\+15)$')
if __name__=='__main__':unittest.main(verbosity=2)
