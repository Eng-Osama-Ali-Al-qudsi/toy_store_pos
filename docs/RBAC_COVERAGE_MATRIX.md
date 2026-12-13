# V9.1.0 — نطاق الصلاحيات

See WORKER_PERMISSIONS_MATRIX.md. New delegation is enforced by service, not merely UI; manager-only user analytics and attendance review. Historical RBAC gaps in older modules remain. No blanket completion or remote revoke claim.

---

## Historical documentation (V9 and earlier; not current acceptance evidence)

# V9 current status — source release candidate; NOT production approved
New identity options use existing StoreProvider.save manager guard. Display uses existing manager guard. Committed invoice output reads existing protected sale detail path (viewInvoices + ownership). No exhaustive service coverage or new runtime proof.

---
## Historical record (superseded where applicable)

# V8 RBAC scope
New setup changes are restricted to first-manager transaction (existing manager rejected) and identity font changes use existing StoreProvider manager gate. Initial setup unit and zero wallet are private operations inside bootstrap; no worker API added. Existing broad RBAC gaps remain. New actual transaction acceptance test not run.

---
## Historical record (superseded where applicable)

# RBAC V7 source coverage (not a complete authorization certification)
| Surface | Transaction/service gate | Status |
|---|---|---|
| ordinary POS | existing RetailRepository.require(createSale), live session, actor and discount/price checks | IMPLEMENTED_UNVERIFIED |
| credit POS / customer limit / collection | StoreProvider.requireManager inside same transaction | IMPLEMENTED_UNVERIFIED |
| customer directory and ledger | manager read check, transactional writes, no manually seeded amounts, deactivation guard | IMPLEMENTED_UNVERIFIED |
| refunds | inherited manager check, V10 allocation inside refund transaction | IMPLEMENTED_UNVERIFIED |
| new report and backup | manager, restore reconciliation check | IMPLEMENTED_UNVERIFIED |
| receipt footer | StoreProvider.save live manager check | IMPLEMENTED_UNVERIFIED |
| supplier, purchase, stock, cash/wallet, expenses, user/attendance | prior V6 checks; not re-audited operation-by-operation | PARTIALLY_IMPLEMENTED |
| granular worker permission delegation across every API | not closed | PARTIALLY_IMPLEMENTED |
| test | V7 role/limit/overpayment/duplicate and deactivation tests written, Flutter not run | IMPLEMENTED_UNVERIFIED |
The helper static methods `open`, `moveMoney`, `allocateRefund` are internal transaction helpers by convention; production callers must go through manager/authorized repository operations. Local SQLite access is not a security boundary against a rooted device. No full RBAC or penetration-test claim.
