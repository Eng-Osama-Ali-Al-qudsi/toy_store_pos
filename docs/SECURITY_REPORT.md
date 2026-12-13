# V8 update
See current FINAL_CLOSURE_MATRIX.md, ONBOARDING_ACCEPTANCE_TESTS.md, SCREEN_BY_SCREEN_REDESIGN_REPORT.md and ANDROID_RELEASE_SIGNING_GUIDE.md. DB V10 and financial/stock engines retained. No V8 Flutter execution on host.

---
# V7 update
Credit creation, account read, limit change, collection, refunds and restore require live manager session; writes include audit. Customer create/update/deactivate inside transaction; cannot deactivate unresolved debt. No full RBAC certification. Backup V10 validates credit before committing; managed file and plaintext migration snapshot limitations remain.

---

## Historical record (V6 and earlier; superseded by V7 where applicable)

# V6.0.0 — current status (commercial acceptance not granted)
Verified baseline: operator log for V5 dated 2026-12-13 02:27; pub get succeeded, strict analyze no issues, 31 tests passed, debug APK built. SDK Flutter 3.47.2/Dart 3.13.2; SDK and Android tooling are absent in this execution environment. Original V5 source archive and all prior tests retained; dependency lock unchanged. V6 has 58 successful Python/SQLite host checks (55 inherited + 3 new). 6 new Dart tests written, not run; 37 declared tests total. No fresh Flutter analyze, test, APK or Android device verification. V6 remains a source release candidate. No database migration in V6; schema version 9 and application identifier remain unchanged.

New work: persisted display-only preferences in store_settings with service-level manager checks; reorder/hide seven summary metrics and ten shortcuts, hide only customers/attendance from manager navigation, select default time period and trend visibility; four-page setup review and step validation; catalog CSV import/export/template/reference/preview with exact decimal validation and atomic zero-stock creation through the existing ProductRepository; period trial-movement report from existing journal pairs. No historical financial transformation or new inventory/accounting database.


---

## Historical record — superseded where applicable

# V5.0.0 current requirement matrix (supersedes prior status)

Status TESTED_PASS means the specific check named, not an entire feature. Source implemented is IMPLEMENTED_UNVERIFIED unless actual Dart/UI run. Earlier records are historical.

| Requirement | Status | UI | Service / domain | Existing tables | Test / limitation |
|---|---|---|---|---|---|
| Fully paid split cash + one wallet | IMPLEMENTED_UNVERIFIED | WorkerPosScreen, SalesScreen, WorkerMySalesScreen | SaleRepository.postSale, JournalRules | sales, payments, cashbox_transactions, wallet_transactions, retail_journals | v5 checkout test pending; SQL report tests pass |
| Fixed/percentage invoice discount and exclusive tax | IMPLEMENTED_UNVERIFIED | checkout confirmation, receipt | InvoiceRules, SaleRepository.postSale | sales, sale_items, retail_money_sales, retail_money_items | new Dart allocation test pending; actual SQL profit test pass |
| Exact partial/full return after discount/tax, split tender | IMPLEMENTED_UNVERIFIED | RefundScreen | RefundRepository.postRefund | returns, retail_refunds, retail_refund_lines, return_items, original payments, inventory | actual service tests pending; SQL pass |
| Prevent duplicate requests and transaction rollback | IMPLEMENTED_UNVERIFIED | POS, refund | postSale, postRefund | uuid/request_id, original journals | actual service tests pending; inherited SQL constraints pass |
| Count difference journal | IMPLEMENTED_UNVERIFIED | count screen | InventoryCountRepository.postCount, JournalRepository | inventory_counts/items/movements, journal pairs | Dart test pending; period SQL pass; no tracked lot count |
| Journal period and tax result | IMPLEMENTED_UNVERIFIED | JournalScreen | JournalRepository.period | existing journal/pairs | exact SQL test PASS; no opening balances |
| Cash/wallet/profit/list report SQL | TESTED_PASS | reports/sales lists | ReportRepository, SaleRepository | sales/items/refunds/payments | 3 new host cases pass; UI not verified |
| Customer contact updates preserve account values | IMPLEMENTED_UNVERIFIED | customer form | CustomerRepository | customers | source changed; no new service test |
| Report read restrictions and discount/adjustment permission | PARTIALLY_IMPLEMENTED | manager reports and POS | StoreProvider.requireManager, RetailRepository.require | users/user_permissions | new checkout authorization test pending; all-services RBAC incomplete |
| Dashboard period/comparison | IMPLEMENTED_UNVERIFIED | HomeScreen | ReportRepository | existing operational tables | SQL totals covered; Widget test pending |
| New store language/theme/font/background | IMPLEMENTED_UNVERIFIED | FirstRunWizardScreen | existing providers and first-manager service | store_settings, prefs, users | on-device setup/locale not run |
| Persist More menu order | IMPLEMENTED_UNVERIFIED | StoreIdentityScreen, MoreScreen | StoreProfile, StoreProvider | store_settings | new Dart test pending; no module toggle |
| All older files/tests/DDL preserved | TESTED_PASS | all | archive comparison | 55 tables V9 | byte comparison, 52 inherited host cases passed; no full functional claim |
| Encrypted backup | IMPLEMENTED_UNVERIFIED | existing backup UI | unchanged BackupCipher/RetailBackupRepository | existing schema/assets | V4.1.1 operator tests pass, V5 pending; Android pending |
| Serial/warranty/lot count/import export | NOT_IMPLEMENTED | — | — | unchanged | remaining |
| Credit/customer payment/paid purchase returns/FX/openings | NOT_IMPLEMENTED | — | — | unchanged | remaining |
| Full accounting, UI, RBAC, all business E2E | PARTIALLY_IMPLEMENTED | existing modules | integrated in slices | unchanged | production blocked |
| Flutter V5 verification | IMPLEMENTED_UNVERIFIED | project | VERIFY_AND_BUILD.ps1 | N/A | SDK unavailable |

No new crypto implementation. Service permissions for checkout adjustment and manager report added; full RBAC pending.


---

## Historical record from V4.1.1 and earlier (not current verification)

# V4.1.0 — current update

Added manager guards to purchase/supplier/admin/refund reads and credit notes, supplier contact edit audits, backup version and cleanup checks. RBAC still partial; no independent security assessment. Existing cryptography dependencies unchanged.

---

## Historical baseline — V4 and earlier (not current status)

# تحديث V4.0.0 — الحالة الحالية

V4: حماية إدارة المحافظ وقراءات مبيعات/فاتورة، UUID ثابت في POS، حراسة دفعات ودفتر حركات. لا RBAC شامل؛ راجع SECURITY_VALIDATION.md.

---

## مرجع تاريخي V3 وما قبله — لا يمثل الحالة الحالية

# تحديث V3.0.0 — الحالة الحالية

V7: AES-GCM-256 مع PBKDF2-HMAC-SHA256 600,000 وسalt عشوائي 16 bytes وnonce 12 bytes. صيغة URP7: magic/salt/nonce/tag/ciphertext، AAD=magic، لا مفتاح في المصدر؛ cryptography ^2.7.0 (https://pub.dev/packages/cryptography). قيد محلي 5 محاولات لكل اسم خلال 5 دقائق، انتهاء 24 ساعة. RBAC كتابة جزئي؛ لا اختبار Dart أو جهاز. وصف V6 أدناه تاريخي.

---

## المرجع التاريخي V2 (لا يمثل حالة V3)

# Security report

Implemented at source level, not device-verified:
- PBKDF2-HMAC-SHA256, random 16-byte salt, 210000 iterations, constant-time comparison for equal-length digests; legacy SHA256 verification and successful-login upgrade in both auth services. Async isolate wrappers used by changed flows; no plaintext storage. Manager reset now accepts entered temporary password instead of fixed default. Own-account check in changePassword and worker password verification against fresh session data.
- Existing FlutterSecureStorage session preserved; active user UUID checked for new operations. Manager guards on new writes, user and customer modifications, purchase creation/receipt/cancellation, supplier payments. Sale permission checked from user_permissions inside transaction, explicit grant/deny for worker, manager always allowed. UI exposes sale permission only. No complete RBAC for every legacy method, no persistent failed-login throttling, no session expiry/revocation redesign.
- Audit on retail activity, field, variant, stock, permission, refund operations. Existing audit retained. No tamper-proof audit, encryption-at-rest or full threat-model test.
- Backup is plaintext JSON, SHA256 detects accidental corruption but does not authenticate a maliciously rewritten file; same schema verified, all rows scalar, no path traversal for managed filenames. Protect exported files, only restore known backups. Safety snapshots also sensitive. Secure-storage session excluded from backup.
- Existing direct DB access, user-level financial report restrictions, hardcoded role routing and old routes need full review. No external API or secret added.
