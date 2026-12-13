"""Run actual report queries with synthetic SQLite data, not the Dart transaction implementation."""
import re
import unittest
from contextlib import closing
from verify_v9 import db9, ROOT


def fixture(db):
    db.executescript("""
    INSERT INTO sales(id,uuid,invoice_number,sale_date,total_amount,subtotal,discount,tax_amount,payment_method,sold_by) VALUES(2,'v5sale','V5-1','2026-01-02',29.7,30,3,2.7,'mixed',1);
    INSERT INTO sale_items(id,uuid,sale_id,product_id,quantity,unit_price,total_price,discount,tax_amount,purchase_price_at_sale,profit_amount) VALUES(2,'v5item',2,1,3,10,29.7,3,2.7,4,15);
    INSERT INTO retail_money_sales VALUES(2,2970,2,'YER');
    INSERT INTO retail_money_items(sale_item_id,price_minor,cost_minor,total_minor,cost_total_minor) VALUES(2,1000,400,2970,1200);
    INSERT INTO payments(uuid,sale_id,payment_method,amount) VALUES('v5cash',2,'cash',10);
    INSERT INTO payments(uuid,sale_id,payment_method,wallet_id,amount) VALUES('v5wallet',2,'wallet',1,19.7);
    INSERT INTO returns(id,uuid,sale_id,return_date,total_refund,created_by) VALUES(2,'v5ret',2,'2026-01-02',9.9,1);
    INSERT INTO retail_refunds(request_id,return_id,amount_minor,currency) VALUES('v5request',2,990,'YER');
    INSERT INTO retail_refund_lines VALUES(2,2,1,990);
    INSERT INTO cashbox_transactions(uuid,transaction_type,amount,balance_before,balance_after,reference_type,reference_id,created_by) VALUES('v5refundcash','WITHDRAWAL',3.33,110,106.67,'return',2,1);
    INSERT INTO wallet_transactions(uuid,wallet_id,transaction_type,amount,balance_before,balance_after,reference_type,reference_id,sale_id,created_by) VALUES('v5refundwallet',1,'debit',6.57,94.7,88.13,'return',2,2,1);
    INSERT INTO retail_journals VALUES(1,'sale',2,'YER',2,1,'2026-01-02','now'),(2,'return',2,'YER',2,1,'2026-01-02','now');
    INSERT INTO retail_journal_pairs VALUES
    (1,1,'1000:CASH','4000:SALES',910),(1,2,'1000:CASH','2100:SALES_TAX',90),
    (1,3,'1010:WALLET:1','4000:SALES',1790),(1,4,'1010:WALLET:1','2100:SALES_TAX',180),
    (1,5,'5000:COGS','1200:INVENTORY',1200),
    (2,1,'4100:SALES_RETURNS','1000:CASH',303),(2,2,'2100:SALES_TAX','1000:CASH',30),
    (2,3,'4100:SALES_RETURNS','1010:WALLET:1',597),(2,4,'2100:SALES_TAX','1010:WALLET:1',60),
    (2,5,'1200:INVENTORY','5000:COGS',400);
    """)


def queries(file):
    text = (ROOT / file).read_text()
    tables = {'tableSales':'sales','tableSaleItems':'sale_items','tableUsers':'users','tablePayments':'payments','tableWallets':'wallets','tableExpenses':'expenses'}
    return [re.sub(r'\$\{DatabaseConstants\.(\w+)\}', lambda m: tables.get(m[1], m[0]), sql) for sql in re.findall(r"_dbHelper\.rawQuery\('''(.*?)'''", text, re.S)]


class V5(unittest.TestCase):
    def test_actual_report_queries_mixed_payment_and_refunded_tax(self):
        with closing(db9()) as db:
            fixture(db)
            sqls = queries('lib/modules/manager/data/repositories/report_repository.dart')
            for label, expected in [('cash_total',6.67),('wallet_total',13.13),('total_profit',10)]:
                query = next(q for q in sqls if 'as '+label in q.lower())
                result = db.execute(query,['2026-01-02','2026-01-03']).fetchone()[0]
                self.assertAlmostEqual(result,expected,places=6)
            query = next(q for q in sqls if 'as total_sales' in q.lower())
            self.assertAlmostEqual(db.execute(query,['2026-01-02','2026-01-03']).fetchone()[0],19.8)
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])

    def test_actual_sales_list_does_not_duplicate_mixed_invoice(self):
        with closing(db9()) as db:
            fixture(db)
            sqls = queries('lib/modules/manager/data/repositories/sale_repository.dart')
            query = next(q for q in sqls if 'AS cash_paid' in q and 'WHERE s.sold_by' not in q)
            cursor = db.execute(query)
            names = [d[0] for d in cursor.description]
            rows = [dict(zip(names,r)) for r in cursor.fetchall()]
            self.assertEqual(len(rows),2)
            mixed = next(r for r in rows if r['id']==2)
            self.assertAlmostEqual(mixed['cash_paid'],10)
            self.assertAlmostEqual(mixed['wallet_paid'],19.7)

    def test_actual_period_report_tax_and_count_adjustments(self):
        with closing(db9()) as db:
            fixture(db)
            db.execute("INSERT INTO retail_journals VALUES(3,'inventory_count',1,'YER',2,1,'2026-01-02','now')")
            db.execute("INSERT INTO retail_journal_pairs VALUES(3,1,'5100:STOCK_LOSS','1200:INVENTORY',400),(3,2,'1200:INVENTORY','4200:STOCK_GAIN',100)")
            source=(ROOT/'lib/features/retail/data/journal_repository.dart').read_text()
            sql=re.search(r'periodSql = """(.*?)"""',source,re.S)[1]
            self.assertEqual(db.execute(sql,['2026-01-02']*4).fetchall(),[('YER',2700,900,800,400,100,180,0)])
            self.assertEqual(db.execute(sql,['2026-01-01']*4).fetchall(),[])
            self.assertEqual(db.execute('PRAGMA user_version').fetchone(),(9,))

if __name__=='__main__': unittest.main(verbosity=2)
