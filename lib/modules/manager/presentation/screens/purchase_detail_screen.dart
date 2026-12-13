import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../features/retail/data/purchase_return_repository.dart';
import '../../../../features/retail/presentation/retail_screens.dart' show retailForm;
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/repositories/purchase_repository.dart';
import '../../data/repositories/supplier_repository.dart';

class PurchaseDetailScreen extends StatefulWidget {
  final UserModel user;
  final int purchaseId;

  const PurchaseDetailScreen({super.key, required this.user, required this.purchaseId});

  @override
  State<PurchaseDetailScreen> createState() => _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends State<PurchaseDetailScreen> {
  final PurchaseRepository _purchaseRepository = PurchaseRepository(DatabaseHelper.instance);
  final SupplierRepository _supplierRepository = SupplierRepository(DatabaseHelper.instance);

  Map<String, dynamic>? _purchase;
  List<Map<String, dynamic>> _items = [];
  SupplierModel? _supplier;
  bool _isLoading = true;
  bool _isProcessing = false;
  String? _loadError;
  List<Map<String, Object?>> _returns = [];
  final _returnRepo = PurchaseReturnRepository();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _loadError = null; });
    try {
      final purchase = await _purchaseRepository.getPurchaseById(widget.purchaseId);
      final items = await _purchaseRepository.getPurchaseItems(widget.purchaseId);
      final returns = await _returnRepo.history(widget.purchaseId);
      SupplierModel? supplier;
      if (purchase != null && purchase['supplier_id'] != null) {
        supplier = await _supplierRepository.getSupplierById(purchase['supplier_id'] as int);
      }
      if (!mounted) return;
      setState(() { _purchase = purchase; _items = items; _supplier = supplier; _returns = returns; });
    } catch (error) {
      if (mounted) setState(() => _loadError = '$error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _returnItem(Map<String, dynamic> item) async {
    final request = const Uuid().v4();
    final saved = await retailForm(context, 'إشعار دائن للمورد', {
      'الكمية':'1', 'السبب':''
    }, (values) => _returnRepo.creditNote(purchaseId:widget.purchaseId,
      itemId:item['id'] as int, quantity:int.parse(values['الكمية']!),
      reason:values['السبب']!, requestId:request));
    if (saved && mounted) await _loadData();
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'draft': return _tr('مسودة', 'Draft');
      case 'sent': return _tr('مرسل للتاجر', 'Sent');
      case 'received': return _tr('تم الاستلام', 'Received');
      case 'canceled': return _tr('ملغى', 'Canceled');
      default: return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'draft': return const Color(0xFF9E9E9E);
      case 'sent': return const Color(0xFFFF9800);
      case 'received': return const Color(0xFF4CAF50);
      case 'canceled': return const Color(0xFFF44336);
      default: return const Color(0xFF9E9E9E);
    }
  }

  Future<void> _changeStatus(String newStatus) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_tr('تغيير الحالة', 'Change Status')),
        content: Text('${_tr('هل تريد تغيير الحالة إلى', 'Change status to')} ${_getStatusLabel(newStatus)}؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(_tr('إلغاء', 'Cancel'))),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(_tr('تأكيد', 'Confirm'))),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    setState(() => _isProcessing = true);

    try {
      if (newStatus == 'received') {
        await _purchaseRepository.receivePurchase(
          purchaseId: widget.purchaseId,
          createdBy: widget.user.id!,
        );
      } else {
        await _purchaseRepository.updatePurchaseStatus(widget.purchaseId, newStatus);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('تم تحديث الحالة', 'Status updated')),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: const Color(0xFFF44336),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_loadError != null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_loadError!), TextButton(onPressed: _loadData, child: const Text('إعادة المحاولة'))])));
    }

    if (_purchase == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_tr('أمر الشراء غير موجود', 'Order not found'))),
      );
    }

    final status = _purchase!['status'] as String? ?? 'draft';
    final statusColor = _getStatusColor(status);
    final purchaseDate = DateTime.tryParse(_purchase!['purchase_date'] as String? ?? '') ?? DateTime.now();
    final expectedDate = _purchase!['expected_delivery_date'] != null
        ? DateTime.tryParse(_purchase!['expected_delivery_date'] as String)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(_purchase!['purchase_number'] as String? ?? '')),
      body: RetailFormScroll(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة الحالة
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [statusColor, statusColor.withValues(alpha: 0.7)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    status == 'received' ? Icons.check_circle : status == 'canceled' ? Icons.cancel : status == 'sent' ? Icons.send : Icons.edit_note,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getStatusLabel(status),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // معلومات
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow(context, _tr('المورد', 'Supplier'), _supplier?.name ?? _tr('غير محدد', 'N/A')),
                    _buildInfoRow(context, _tr('تاريخ الطلب', 'Order Date'), '${purchaseDate.day}/${purchaseDate.month}/${purchaseDate.year}'),
                    if (expectedDate != null)
                      _buildInfoRow(context, _tr('الاستلام المتوقع', 'Expected'), '${expectedDate.day}/${expectedDate.month}/${expectedDate.year}'),
                    _buildInfoRow(context, _tr('نوع الدفع', 'Payment'), _purchase!['payment_type'] == 'credit' ? _tr('آجل', 'Credit') : _tr('نقدي', 'Cash')),
                    _buildInfoRow(context, _tr('الإجمالي الأصلي', 'Original total'), '${_purchase!['total_amount']}', valueColor: colorScheme.primary),
                    _buildInfoRow(context, _tr('المتبقي', 'Outstanding'), '${_purchase!['remaining_amount']}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // المنتجات
            Text(_tr('المنتجات', 'Products'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            const SizedBox(height: 8),
            ..._items.map((item) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                title: Text('${_tr('منتج', 'Product')} #${item['product_id']}', style: TextStyle(color: colorScheme.onSurface)),
                subtitle: Text('${item['quantity']} × ${item['unit_cost']} = ${item['total_cost']}${item['lot_number']==null?'':'\nدفعة ${item['lot_number']} • الصلاحية ${item['expires_on']}'}'),
                trailing: status == 'received' && _purchase!['payment_type'] == 'credit' ? IconButton(tooltip:'مرتجع إلى المورد (خصم من الدين المتبقي)', icon:const Icon(Icons.assignment_return_outlined), onPressed: _isProcessing ? null : () => _returnItem(item)) : null,
              ),
            )),
            if (_returns.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(_tr('الإشعارات الدائنة', 'Credit notes'), style: Theme.of(context).textTheme.titleMedium),
              for (final note in _returns) Card(child: ListTile(
                title: Text('${note['product_name']} × ${note['quantity']}'),
                subtitle: Text('${note['reason']} • ${note['created_at']}'),
                trailing: Text('${((note['amount_minor'] as int)/100).toStringAsFixed(2)} ${note['currency']}'),
              )),
            ],
            const SizedBox(height: 20),
            // أزرار الإجراءات
            if (status != 'received' && status != 'canceled') ...[
              if (status == 'draft')
                ElevatedButton.icon(
                  onPressed: _isProcessing ? null : () => _changeStatus('sent'),
                  icon: const Icon(Icons.send),
                  label: Text(_tr('إرسال للتاجر', 'Send to Supplier')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : () => _changeStatus('received'),
                icon: _isProcessing
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check_circle),
                label: Text(_tr('استلام أمر الشراء', 'Receive Order')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _isProcessing ? null : () => _changeStatus('canceled'),
                icon: const Icon(Icons.cancel),
                label: Text(_tr('إلغاء الأمر', 'Cancel Order')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFF44336),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, {Color? valueColor}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: valueColor ?? colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}