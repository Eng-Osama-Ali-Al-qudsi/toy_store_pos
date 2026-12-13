"""Host-only V9.1 checks: exact source SQL, fixture integrity, Android resources.
Not a Dart execution, Android build, or screenshot test."""
import re, unittest, sqlite3, struct, xml.etree.ElementTree as ET
from contextlib import closing
from verify_v9 import ROOT, db9
from verify_release_v700 import upgrade, credit_fixture
from verify_release_v900 import DDL

class ReleaseV910(unittest.TestCase):
    def test_actual_user_activity_sql_without_cross_user_attribution(self):
        source=(ROOT/'lib/modules/manager/data/repositories/user_repository.dart').read_text()
        sql=re.search(r'activitySql = """(.*?)"""',source,re.S)[1]
        with closing(db9()) as db:
            upgrade(db);credit_fixture(db)
            for statement in DDL:db.execute(statement)
            db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(81,'s81','s81','hash','A','worker'),(82,'s82','s82','hash','B','worker')")
            db.execute("INSERT INTO sales(uuid,invoice_number,sale_date,subtotal,total_amount,payment_method,payment_status,sold_by) VALUES('s1','s1','2026-12-13',50000,50000,'cash','paid',81),('s2','s2','2026-12-13',30000,30000,'cash','paid',82)")
            db.execute("INSERT INTO attendance(uuid,user_id,date,check_in_time,check_out_time,work_hours) VALUES('a1',81,'2026-12-13','2026-12-13T08:00:00','2026-12-13T12:00:00',4),('a2',81,'2026-12-13','2026-12-13T16:00:00','2026-12-13T21:00:00',5)")
            db.row_factory=sqlite3.Row
            rows={row['id']:dict(row) for row in db.execute(sql)}
            self.assertEqual((rows[81]['invoices'],rows[81]['sales'],rows[81]['hours']),(1,50000,9))
            self.assertEqual((rows[82]['invoices'],rows[82]['sales'],rows[82]['hours']),(1,30000,0))
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])
    def test_existing_permission_and_session_audit_storage_without_schema_change(self):
        with closing(db9()) as db:
            upgrade(db)
            db.execute("INSERT INTO users(id,uuid,username,password_hash,full_name,role) VALUES(81,'worker','worker','hash','Worker','worker')")
            for perm in ('view_customers','create_credit_sale','collect_customer_debt'):
                db.execute('INSERT INTO user_permissions(user_id,permission,granted) VALUES(81,?,1)',(perm,))
            db.execute("INSERT INTO audit_logs(uuid,user_id,entity_type,action,device_info) VALUES('a',81,'user_session','login','session:one'),('b',81,'sales','create','session:one'),('c',81,'user_session','logout','session:one')")
            db.execute("INSERT INTO store_settings(key,value) VALUES('attendance_policy','login_logout')")
            self.assertEqual(db.execute("SELECT count(*) FROM audit_logs WHERE device_info='session:one' AND user_id=81").fetchone()[0],3)
            self.assertEqual(db.execute('PRAGMA foreign_key_check').fetchall(),[])
            self.assertEqual(db.execute("SELECT value FROM store_settings WHERE key='attendance_policy'").fetchone()[0],'login_logout')
    def test_native_icon_resources_exist_and_parse(self):
        base=ROOT/'android/app/src/main/res'
        for den,size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
            data=(base/f'mipmap-{den}/ic_launcher.png').read_bytes()
            self.assertEqual(data[:8],b'\x89PNG\r\n\x1a\n')
            self.assertEqual(struct.unpack('>II',data[16:24]),(size,size))
        data=(ROOT/'assets/branding/retail_icon_master.png').read_bytes()
        self.assertEqual(struct.unpack('>II',data[16:24]),(1024,1024))
        for name in ['drawable/retail_launcher_foreground.xml','drawable/retail_launcher_monochrome.xml','drawable/launch_background.xml','drawable-v21/launch_background.xml','mipmap-anydpi-v26/ic_launcher.xml','mipmap-anydpi-v33/ic_launcher.xml','values/retail_icon_colors.xml']:
            ET.parse(base/name)
    def test_actual_source_wiring(self):
        p=(ROOT/'lib/core/theme/retail_design.dart').read_text()
        self.assertIn('size == null ? null : size * factor',p)
        self.assertIn('WidgetState.selected',p)
        sale=(ROOT/'lib/modules/manager/data/repositories/sale_repository.dart').read_text()
        self.assertIn('Permission.createCreditSale',sale)
        self.assertIn('actor != sale.soldBy',sale)
        credit=(ROOT/'lib/features/retail/data/credit_repository.dart').read_text()
        self.assertIn('Permission.collectCustomerDebt',credit)
        session=(ROOT/'lib/core/auth/session_manager.dart').read_text()
        self.assertIn("open.single['id']==_autoAttendanceId",session)
        self.assertIn('v91_experience_test.dart',(ROOT/'VERIFY_AND_BUILD.ps1').read_text())
if __name__=='__main__': unittest.main(verbosity=2)
