import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/models/supplier_payment_model.dart';
import '../../data/repositories/supplier_repository.dart';
import '../../data/repositories/supplier_payment_repository.dart';
import 'supplier_payment_screen.dart';
import 'supplier_form_screen.dart';

class SupplierDetailScreen extends StatefulWidget {
  final UserModel user;
  final SupplierModel supplier;

  const SupplierDetailScreen({super.key, required this.user, required this.supplier});

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  final SupplierRepository _supplierRepository = SupplierRepository(DatabaseHelper.instance);
  final SupplierPaymentRepository _paymentRepository = SupplierPaymentRepository(DatabaseHelper.instance);

  SupplierModel? _supplier;
  List<SupplierPaymentModel> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final supplier = await _supplierRepository.getSupplierById(widget.supplier.id!);
    final payments = await _paymentRepository.getPaymentsBySupplier(widget.supplier.id!);
    if (mounted) {
      setState(() {
        _supplier = supplier ?? widget.supplier;
        _payments = payments;
        _isLoading = false;
      });
    }
  }

  void _openPayment() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SupplierPaymentScreen(
          user: widget.user,
          supplier: _supplier ?? widget.supplier,
        ),
      ),
    );
    if (result == true) _loadData();
  }

  void _openEdit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SupplierFormScreen(user: widget.user, supplier: _supplier ?? widget.supplier),
      ),
    );
    if (result == true) _loadData();
  }

  Future<void> _toggleActive() async {
    final supplier = _supplier ?? widget.supplier;
    if (supplier.isActive) {
      await _supplierRepository.deactivateSupplier(supplier.id!);
    } else {
      await _supplierRepository.activateSupplier(supplier.id!);
    }
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final supplier = _supplier ?? widget.supplier;

    return Scaffold(
      appBar: AppBar(
        title: Text(supplier.name),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _openEdit),
          IconButton(
            icon: Icon(supplier.isActive ? Icons.block : Icons.check_circle),
            onPressed: _toggleActive,
          ),
        ],
      ),
      body: _isLoading
          ? const RetailStatus.loading()
          : SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة الرصيد
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: supplier.balance > 0
                      ? [const Color(0xFFF44336), const Color(0xFFC62828)]
                      : [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    _tr('الرصيد المتبقي', 'Remaining Balance'),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${supplier.balance}',
                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // إحصائيات
            Row(
              children: [
                Expanded(
                  child: _buildStatBox(
                    context,
                    _tr('المشتريات', 'Purchases'),
                    supplier.totalPurchases,
                    Icons.shopping_cart,
                    const Color(0xFF2196F3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatBox(
                    context,
                    _tr('المسدد', 'Paid'),
                    supplier.totalPaid,
                    Icons.check_circle,
                    const Color(0xFF4CAF50),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // زر سداد
            if (supplier.balance > 0)
              ElevatedButton.icon(
                onPressed: _openPayment,
                icon: const Icon(Icons.payment),
                label: Text(_tr('سداد دفعة', 'Add Payment')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            const SizedBox(height: 16),
            // معلومات المورد
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('معلومات المورد', 'Supplier Information'),
                      style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(context, _tr('الهاتف', 'Phone'), supplier.phone ?? _tr('غير محدد', 'N/A')),
                    _buildInfoRow(context, _tr('الشركة', 'Company'), supplier.companyName ?? _tr('غير محدد', 'N/A')),
                    _buildInfoRow(context, _tr('البريد', 'Email'), supplier.email ?? _tr('غير محدد', 'N/A')),
                    _buildInfoRow(context, _tr('العنوان', 'Address'), supplier.address ?? _tr('غير محدد', 'N/A')),
                    _buildInfoRow(
                      context,
                      _tr('الحالة', 'Status'),
                      supplier.isActive ? _tr('نشط', 'Active') : _tr('معطل', 'Inactive'),
                      color: supplier.isActive ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // سجل المدفوعات
            Text(
              _tr('سجل المدفوعات', 'Payment History'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
            ),
            const SizedBox(height: 8),
            if (_payments.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      _tr('لا توجد مدفوعات', 'No payments'),
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
              )
            else
              ..._payments.map((p) => _buildPaymentCard(context, p)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(BuildContext context, String label, double value, IconData icon, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(
            value.toStringAsFixed(0),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, {Color? color}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color ?? colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, SupplierPaymentModel payment) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCash = payment.paymentMethod == 'cash';
    final date = payment.createdAt ?? DateTime.now();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: (isCash ? const Color(0xFF4CAF50) : const Color(0xFF2196F3)).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isCash ? Icons.money : Icons.wallet,
            color: isCash ? const Color(0xFF4CAF50) : const Color(0xFF2196F3),
            size: 20,
          ),
        ),
        title: Text(
          isCash ? _tr('دفعة نقدية', 'Cash Payment') : _tr('دفعة من محفظة', 'Wallet Payment'),
          style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface, fontSize: 13),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
              style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant),
            ),
            if (payment.notes != null && payment.notes!.isNotEmpty)
              Text(payment.notes!, style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant)),
          ],
        ),
        trailing: Text(
          '-${payment.amount}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFF44336), fontSize: 14),
        ),
      ),
    );
  }
}