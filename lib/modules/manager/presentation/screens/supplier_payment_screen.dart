import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/models/supplier_payment_model.dart';
import '../../data/models/wallet_model.dart';
import '../../data/repositories/supplier_payment_repository.dart';
import '../../data/repositories/wallet_repository.dart';

class SupplierPaymentScreen extends StatefulWidget {
  final UserModel user;
  final SupplierModel supplier;

  const SupplierPaymentScreen({
    super.key,
    required this.user,
    required this.supplier,
  });

  @override
  State<SupplierPaymentScreen> createState() => _SupplierPaymentScreenState();
}

class _SupplierPaymentScreenState extends State<SupplierPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  final SupplierPaymentRepository _paymentRepository = SupplierPaymentRepository(DatabaseHelper.instance);
  final WalletRepository _walletRepository = WalletRepository(DatabaseHelper.instance);

  List<WalletModel> _wallets = [];
  String _paymentMethod = 'cash';
  int? _selectedWalletId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadWallets() async {
    final wallets = await _walletRepository.getActiveWallets();
    if (mounted) setState(() => _wallets = wallets);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_paymentMethod == 'wallet' && _selectedWalletId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_tr('اختر المحفظة', 'Select wallet')),
          backgroundColor: const Color(0xFFF44336),
        ),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_tr('أدخل مبلغ صحيح', 'Enter valid amount')),
          backgroundColor: const Color(0xFFF44336),
        ),
      );
      return;
    }

    if (amount > widget.supplier.balance) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_tr('تحذير', 'Warning')),
          content: Text(_tr(
            'المبلغ أكبر من الدين المتبقي. هل تريد المتابعة؟',
            'Amount is greater than debt. Continue?',
          )),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_tr('إلغاء', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(_tr('متابعة', 'Continue')),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    setState(() => _isSaving = true);

    try {
      final payment = SupplierPaymentModel(
        uuid: '',
        supplierId: widget.supplier.id!,
        amount: amount,
        paymentMethod: _paymentMethod,
        walletId: _paymentMethod == 'wallet' ? _selectedWalletId : null,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdBy: widget.user.id!,
      );

      await _paymentRepository.addPayment(payment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('تم تسجيل الدفعة بنجاح', 'Payment recorded successfully')),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('فشل تسجيل الدفعة', 'Failed to record payment')),
            backgroundColor: const Color(0xFFF44336),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr('سداد للمورد', 'Supplier Payment')),
      ),
      body: RetailFormScroll(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).padding.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // معلومات المورد
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.store, color: colorScheme.primary, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.supplier.name,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface),
                          ),
                          Text(
                            '${_tr('الدين المتبقي', 'Remaining Debt')}: ${widget.supplier.balance}',
                            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // المبلغ
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: _tr('المبلغ', 'Amount'),
                  prefixIcon: const Icon(Icons.money),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return _tr('مطلوب', 'Required');
                  if (double.tryParse(v) == null) return _tr('رقم غير صحيح', 'Invalid number');
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // طريقة الدفع
              Text(
                _tr('طريقة الدفع', 'Payment Method'),
                style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'cash',
                    label: Text(_tr('الصندوق', 'Cashbox')),
                    icon: const Icon(Icons.money, size: 16),
                  ),
                  ButtonSegment(
                    value: 'wallet',
                    label: Text(_tr('محفظة', 'Wallet')),
                    icon: const Icon(Icons.wallet, size: 16),
                  ),
                ],
                selected: {_paymentMethod},
                onSelectionChanged: (value) {
                  setState(() => _paymentMethod = value.first);
                },
              ),
              // اختيار المحفظة
              if (_paymentMethod == 'wallet') ...[
                const SizedBox(height: 12),
                if (_wallets.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF44336).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _tr('لا توجد محافظ نشطة', 'No active wallets'),
                      style: const TextStyle(color: Color(0xFFF44336), fontSize: 13),
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue: _selectedWalletId,
                    decoration: InputDecoration(
                      labelText: _tr('اختر المحفظة', 'Select Wallet'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _wallets.map((wallet) {
                      return DropdownMenuItem(
                        value: wallet.id,
                        child: Text('${wallet.name} (${wallet.currentBalance})'),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedWalletId = value),
                  ),
              ],
              const SizedBox(height: 16),
              // ملاحظات
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: _tr('ملاحظات (اختياري)', 'Notes (optional)'),
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check),
                label: Text(_isSaving ? _tr('جاري الحفظ...', 'Saving...') : _tr('تسجيل الدفعة', 'Record Payment')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}