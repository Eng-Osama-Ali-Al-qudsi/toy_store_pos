import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/models/wallet_model.dart';
import '../../data/repositories/wallet_repository.dart';

class WalletDetailScreen extends StatefulWidget {
  final UserModel user;
  final WalletModel wallet;

  const WalletDetailScreen({super.key, required this.user, required this.wallet});

  @override
  State<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends State<WalletDetailScreen> {
  final WalletRepository _walletRepository = WalletRepository(DatabaseHelper.instance);

  WalletModel? _wallet;
  List<Map<String, dynamic>> _transactions = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadWalletData() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      final wallet = await _walletRepository.getWalletById(widget.wallet.id!);
      final transactions = await _walletRepository.getWalletTransactions(widget.wallet.id!);
      final stats = await _walletRepository.getWalletStats(widget.wallet.id!);

      if (mounted) {
        setState(() {
          _wallet = wallet;
          _transactions = transactions;
          _stats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ✅ إيداع في المحفظة
  void _showDepositDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => _WalletTransactionDialog(
        title: _tr('إيداع في المحفظة', 'Deposit to Wallet'),
        isDeposit: true,
        onSave: (amount, reason) async {
          try {
            final result = await _walletRepository.depositToWallet(
              walletId: widget.wallet.id!,
              amount: amount,
              reason: reason,
              createdBy: widget.user.id!,
              referenceType: 'manual',
            );
            await _loadWalletData();
            if (mounted) {
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    result > 0
                        ? _tr('تم الإيداع بنجاح', 'Deposit successful')
                        : _tr('فشل الإيداع', 'Deposit failed'),
                  ),
                  backgroundColor: result > 0 ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
                ),
              );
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
          }
        },
      ),
    );
  }

  // ✅ سحب من المحفظة - مع فحص الرصيد
  void _showWithdrawDialog() {
    final currentBalance = _wallet?.currentBalance ?? widget.wallet.currentBalance;

    showDialog(
      context: context,
      builder: (dialogContext) => _WalletTransactionDialog(
        title: _tr('سحب من المحفظة', 'Withdraw from Wallet'),
        isDeposit: false,
        maxAmount: currentBalance,
        onSave: (amount, reason) async {
          // ✅ فحص إضافي في الواجهة
          if (amount > currentBalance) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${_tr('الرصيد غير كافٍ. المتوفر', 'Insufficient balance. Available')}: ${currentBalance.toStringAsFixed(0)}',
                  ),
                  backgroundColor: const Color(0xFFF44336),
                ),
              );
            }
            return;
          }

          try {
            final result = await _walletRepository.withdrawFromWallet(
              walletId: widget.wallet.id!,
              amount: amount,
              reason: reason,
              createdBy: widget.user.id!,
              referenceType: 'manual',
            );
            await _loadWalletData();
            if (mounted) {
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    result > 0
                        ? _tr('تم السحب بنجاح', 'Withdrawal successful')
                        : result == -2
                        ? _tr('الرصيد غير كافٍ', 'Insufficient balance')
                        : _tr('فشل السحب', 'Withdrawal failed'),
                  ),
                  backgroundColor: result > 0 ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
                ),
              );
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
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final wallet = _wallet ?? widget.wallet;
    // ✅ قراءة المساحة السفلية الآمنة من النظام
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      appBar: AppBar(title: Text(wallet.name)),
      body: _isLoading
          ? const RetailStatus.loading()
          : SingleChildScrollView(
        // ✅ Padding سفلي ديناميكي = 16 + ارتفاع شريط النظام + 16 إضافي
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== بطاقة الرصيد =====
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: wallet.currentBalance >= 0
                      ? (wallet.isActive
                      ? [const Color(0xFF2196F3), const Color(0xFF1976D2)]
                      : [Colors.grey, Colors.grey.shade700])
                      : [const Color(0xFFF44336), const Color(0xFFC62828)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    _tr('الرصيد الحالي', 'Current Balance'),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    wallet.currentBalance.toStringAsFixed(0),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    wallet.isActive ? _tr('نشطة', 'Active') : _tr('معطلة', 'Inactive'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== إحصائيات =====
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    _tr('إجمالي الداخل', 'Total In'),
                    (_stats['total_credits'] ?? 0).toDouble(),
                    Icons.arrow_downward,
                    const Color(0xFF4CAF50),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    context,
                    _tr('إجمالي السحوبات', 'Total Out'),
                    (_stats['total_debits'] ?? 0).toDouble(),
                    Icons.arrow_upward,
                    const Color(0xFFF44336),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    context,
                    _tr('عدد العمليات', 'Transactions'),
                    (_stats['total_transactions'] ?? 0).toDouble(),
                    Icons.receipt,
                    const Color(0xFFFF9800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ===== أزرار الإيداع والسحب =====
            if (wallet.isActive) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showDepositDialog,
                      icon: const Icon(Icons.add),
                      label: Text(_tr('إيداع', 'Deposit')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showWithdrawDialog,
                      icon: const Icon(Icons.remove),
                      label: Text(_tr('سحب', 'Withdraw')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF44336),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // ===== سجل العمليات =====
            Text(
              _tr('سجل العمليات', 'Transaction Log'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            if (_transactions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    _tr('لا توجد عمليات', 'No transactions'),
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ),
              )
            else
              ..._transactions.map((transaction) => _buildTransactionCard(context, transaction)),

            // ✅ مسافة إضافية في النهاية لضمان ظهور آخر كارت بالكامل
            SizedBox(height: bottomInset + 8),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, double value, IconData icon, Color color) {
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
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value.toStringAsFixed(0),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colorScheme.onSurface),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context, Map<String, dynamic> transaction) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCredit = transaction['transaction_type'] == 'credit';
    final date = DateTime.tryParse(transaction['created_at'] as String? ?? '') ?? DateTime.now();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: (isCredit ? const Color(0xFF4CAF50) : const Color(0xFFF44336)).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isCredit ? Icons.arrow_downward : Icons.arrow_upward,
            color: isCredit ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
            size: 20,
          ),
        ),
        title: Text(
          transaction['description'] as String? ?? (isCredit ? _tr('إيداع', 'Deposit') : _tr('سحب', 'Withdrawal')),
          style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}',
          style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isCredit ? '+' : '-'}${transaction['amount']}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isCredit ? const Color(0xFF4CAF50) : const Color(0xFFF44336),
              ),
            ),
            Text(
              '${_tr('الرصيد', 'Bal')}: ${transaction['balance_after']}',
              style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== نافذة الإيداع / السحب =====
class _WalletTransactionDialog extends StatefulWidget {
  final String title;
  final bool isDeposit;
  final double? maxAmount;
  final Function(double amount, String reason) onSave;

  const _WalletTransactionDialog({
    required this.title,
    required this.isDeposit,
    this.maxAmount,
    required this.onSave,
  });

  @override
  State<_WalletTransactionDialog> createState() => _WalletTransactionDialogState();
}

class _WalletTransactionDialogState extends State<_WalletTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      widget.onSave(
        double.tryParse(_amountController.text) ?? 0,
        _reasonController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ عرض الرصيد المتاح عند السحب
              if (!widget.isDeposit && widget.maxAmount != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_tr('المتاح', 'Available')}: ${widget.maxAmount!.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              // المبلغ
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: _tr('المبلغ', 'Amount'),
                  prefixIcon: const Icon(Icons.money),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return _tr('المبلغ مطلوب', 'Amount required');
                  }
                  final amount = double.tryParse(v);
                  if (amount == null || amount <= 0) {
                    return _tr('مبلغ غير صحيح', 'Invalid amount');
                  }
                  // ✅ فحص الرصيد عند السحب
                  if (!widget.isDeposit && widget.maxAmount != null) {
                    if (amount > widget.maxAmount!) {
                      return '${_tr('الرصيد غير كافٍ. المتاح', 'Insufficient. Available')}: ${widget.maxAmount!.toStringAsFixed(0)}';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              // السبب
              TextFormField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText: _tr('السبب / الوصف', 'Reason / Description'),
                  prefixIcon: const Icon(Icons.description),
                ),
                validator: (v) => v!.isEmpty ? _tr('السبب مطلوب', 'Reason required') : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_tr('إلغاء', 'Cancel')),
        ),
        ElevatedButton(
          onPressed: _save,
          child: Text(_tr('حفظ', 'Save')),
        ),
      ],
    );
  }
}