# V9.1.0 — صلاحيات العامل

| Action | Required actual DB permissions | Service | Status |
|---|---|---|---|
| Customer list/search/ledger | viewCustomers | CustomerRepository / CreditRepository | IMPLEMENTED_UNVERIFIED |
| Credit sale | viewCustomers + createCreditSale + createSale | SaleRepository / CreditRepository | IMPLEMENTED_UNVERIFIED |
| Collection | viewCustomers + collectCustomerDebt | CreditRepository | IMPLEMENTED_UNVERIFIED |
| Credit limit / contact edits | manager | CreditRepository / CustomerRepository | existing guarded |
| Attendance | checkIn/checkOut/viewAttendance + actor identity | AttendanceRepository | IMPLEMENTED_UNVERIFIED |
| Review uncertain hours or policy | manager | AttendanceRepository | IMPLEMENTED_UNVERIFIED |
| Grant permissions and user history | manager | RetailRepository / UserRepository | IMPLEMENTED_UNVERIFIED |
Explicit grants use existing user_permissions and are off by default. Broader legacy RBAC gaps remain; no blanket permission bypass.
