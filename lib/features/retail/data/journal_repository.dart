import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/store/store_provider.dart';
import '../domain/journal_rules.dart';

/// Writes in the caller's existing business transaction. No separate commit.
/// Only movements after activation are included; never a full opening balance.
class JournalRepository {
  static Future<String> currency(DatabaseExecutor tx) async {
    final rows = await tx.query('store_settings', where: 'key=?', whereArgs: ['default_currency']);
    final value = rows.isEmpty ? 'YER' : rows.single['value'] as String? ?? 'YER';
    if (value.trim().isEmpty) throw StateError('العملة غير محددة');
    return value;
  }

  static Future<void> post(DatabaseExecutor tx, {
    required String source, required int sourceId, required int actor,
    required String date, required String currency, required List<JournalPair> pairs,
  }) async {
    for (final pair in pairs) { pair.validate(); }
    if (source.isEmpty || sourceId <= 0 || actor <= 0 || currency.trim().isEmpty) {
      throw ArgumentError('مرجع القيد غير صالح');
    }
    final id = await tx.insert('retail_journals', {
      'source_type': source, 'source_id': sourceId, 'actor_id': actor,
      'business_date': date, 'currency': currency, 'scale': 2,
      'created_at': DateTime.now().toIso8601String(),
    });
    for (var i = 0; i < pairs.length; i++) {
      final pair = pairs[i];
      await tx.insert('retail_journal_pairs', {
        'journal_id': id, 'line_no': i + 1, 'debit_account': pair.debit,
        'credit_account': pair.credit, 'amount_minor': pair.amount,
      });
    }
  }

  static const movementsSql = '''
SELECT currency, account, SUM(debit_minor) AS debit_minor, SUM(credit_minor) AS credit_minor
FROM (
 SELECT j.currency, p.debit_account AS account, p.amount_minor AS debit_minor, 0 AS credit_minor
 FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id
 UNION ALL
 SELECT j.currency, p.credit_account AS account, 0 AS debit_minor, p.amount_minor AS credit_minor
 FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id
) GROUP BY currency, account ORDER BY currency, account
''';
  // A read-only prospective ledger. No opening balance is fabricated.
  static const accountEntriesSql = """
SELECT j.id,j.source_type,j.source_id,j.business_date,j.currency,p.line_no,
  CASE WHEN p.debit_account=? THEN p.amount_minor ELSE 0 END AS debit_minor,
  CASE WHEN p.credit_account=? THEN p.amount_minor ELSE 0 END AS credit_minor,
  CASE WHEN p.debit_account=? THEN p.credit_account ELSE p.debit_account END AS counter_account
FROM retail_journals j JOIN retail_journal_pairs p ON p.journal_id=j.id
WHERE j.currency=? AND (p.debit_account=? OR p.credit_account=?)
ORDER BY j.business_date DESC,j.id DESC,p.line_no DESC LIMIT ? OFFSET ?
""";
  Future<List<Map<String,Object?>>> accountEntries(String currency,String account,{int offset=0}) async {
    final db=await DatabaseHelper.instance.database;
    await StoreProvider.requireManager(db);
    if (offset<0) throw ArgumentError('صفحة غير صالحة');
    return db.rawQuery(accountEntriesSql,[account,account,account,currency,account,account,100,offset]);
  }
  static const activitySql = """
WITH entries AS (
 SELECT j.currency,p.debit_account AS account,p.amount_minor AS net FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id
 UNION ALL
 SELECT j.currency,p.credit_account,-p.amount_minor FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id
)
SELECT currency,
 -SUM(CASE WHEN account='4000:SALES' THEN net ELSE 0 END) AS sales_minor,
 SUM(CASE WHEN account='4100:SALES_RETURNS' THEN net ELSE 0 END) AS returns_minor,
 SUM(CASE WHEN account='5000:COGS' THEN net ELSE 0 END) AS cost_minor,
 SUM(CASE WHEN account IN ('6000:EXPENSE','5100:STOCK_LOSS') THEN net ELSE 0 END) AS expense_minor,
 SUM(CASE WHEN account='2990:UNCLASSIFIED' THEN net ELSE 0 END) AS unclassified_minor
FROM entries GROUP BY currency ORDER BY currency
""";
  static const periodSql = """
WITH entries AS (
 SELECT j.currency,p.debit_account AS account,p.amount_minor AS net FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id WHERE j.business_date BETWEEN ? AND ?
 UNION ALL
 SELECT j.currency,p.credit_account,-p.amount_minor FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id WHERE j.business_date BETWEEN ? AND ?
)
SELECT currency,
 -SUM(CASE WHEN account='4000:SALES' THEN net ELSE 0 END) AS sales_minor,
 SUM(CASE WHEN account='4100:SALES_RETURNS' THEN net ELSE 0 END) AS returns_minor,
 SUM(CASE WHEN account='5000:COGS' THEN net ELSE 0 END) AS cost_minor,
 SUM(CASE WHEN account IN ('6000:EXPENSE','5100:STOCK_LOSS') THEN net ELSE 0 END) AS expense_minor,
 -SUM(CASE WHEN account='4200:STOCK_GAIN' THEN net ELSE 0 END) AS gain_minor,
 -SUM(CASE WHEN account='2100:SALES_TAX' THEN net ELSE 0 END) AS tax_minor,
 SUM(CASE WHEN account='2990:UNCLASSIFIED' THEN net ELSE 0 END) AS unclassified_minor
FROM entries GROUP BY currency ORDER BY currency
""";
  Future<List<Map<String,Object?>>> period(String start,String end) async {
    final db=await DatabaseHelper.instance.database;
    await StoreProvider.requireManager(db);
    if(start.compareTo(end)>0) throw ArgumentError('فترة غير صالحة');
    return db.rawQuery(periodSql,[start,end,start,end]);
  }
  Future<List<Map<String,Object?>>> activity() async {
    final db=await DatabaseHelper.instance.database;
    await StoreProvider.requireManager(db);
    return db.rawQuery(activitySql);
  }
  static const trialMovementSql = """
WITH legs AS (
 SELECT j.currency,p.debit_account AS account,p.amount_minor AS debit,0 AS credit
 FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id WHERE j.business_date BETWEEN ? AND ?
 UNION ALL
 SELECT j.currency,p.credit_account,0,p.amount_minor
 FROM retail_journal_pairs p JOIN retail_journals j ON j.id=p.journal_id WHERE j.business_date BETWEEN ? AND ?
)
SELECT currency,account,SUM(debit) AS debit_minor,SUM(credit) AS credit_minor,
 MAX(SUM(debit)-SUM(credit),0) AS net_debit_minor,MAX(SUM(credit)-SUM(debit),0) AS net_credit_minor
FROM legs GROUP BY currency,account ORDER BY currency,account
""";
  Future<List<Map<String,Object?>>> trialMovements(String start,String end) async {
    final db=await DatabaseHelper.instance.database;
    await StoreProvider.requireManager(db);
    if(start.compareTo(end)>0)throw ArgumentError('فترة غير صالحة');
    return db.rawQuery(trialMovementSql,[start,end,start,end]);
  }
  Future<List<Map<String,Object?>>> movements() async {
    final db = await DatabaseHelper.instance.database;
    await StoreProvider.requireManager(db);
    return db.rawQuery(movementsSql);
  }
  Future<List<Map<String,Object?>>> recent() async {
    final db = await DatabaseHelper.instance.database;
    await StoreProvider.requireManager(db);
    return db.rawQuery('''SELECT j.*, (SELECT COALESCE(SUM(amount_minor),0) FROM retail_journal_pairs p WHERE p.journal_id=j.id) AS amount_minor FROM retail_journals j ORDER BY j.id DESC LIMIT 200''');
  }
}
