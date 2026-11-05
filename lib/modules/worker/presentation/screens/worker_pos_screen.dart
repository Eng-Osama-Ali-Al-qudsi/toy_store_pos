import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../manager/data/models/user_model.dart';
import '../../../manager/data/models/product_model.dart';
import '../../../manager/data/models/sale_model.dart';
import '../../../manager/data/models/sale_item_model.dart';
import '../../../manager/data/models/wallet_model.dart';
import '../../../manager/data/repositories/product_repository.dart';
import '../../../manager/data/repositories/sale_repository.dart';
import '../../../manager/data/repositories/wallet_repository.dart';
import '../../../manager/data/repositories/settings_repository.dart';

class WorkerPosScreen extends StatefulWidget {
  final UserModel user;

  const WorkerPosScreen({super.key, required this.user});

  @override
  State<WorkerPosScreen> createState() => _WorkerPosScreenState();
}

class _WorkerPosScreenState extends State<WorkerPosScreen> {
  final ProductRepository _productRepository = ProductRepository(DatabaseHelper.instance);
  final SaleRepository _saleRepository = SaleRepository(DatabaseHelper.instance);
  final WalletRepository _walletRepository = WalletRepository(DatabaseHelper.instance);
  final SettingsRepository _settingsRepository = SettingsRepository(DatabaseHelper.instance);

  final List<CartItem> _cartItems = [];
  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<WalletModel> _wallets = [];

  String _currentInvoiceNumber = '';
  String _paymentMethod = 'cash';
  int? _selectedWalletId;
  bool _isLoading = true;
  bool _allowPriceOverride = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  String _money(double value) {
    final formatted = value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);
    return '$formatted ${_tr('ر.ي', 'YER')}';
  }

  Future<void> _loadInitialData() async {
    try {
      final products = await _productRepository.getAllProducts();
      final wallets = await _walletRepository.getActiveWallets();
      final invoiceNumber = await _saleRepository.generateInvoiceNumber();
      final settings = await _settingsRepository.getAllSettings();
      final allowPriceOverride = settings['allow_price_override'] == 'true';

      if (mounted) {
        setState(() {
          _allProducts = products;
          _filteredProducts = products;
          _wallets = wallets;
          _currentInvoiceNumber = invoiceNumber;
          _allowPriceOverride = allowPriceOverride;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _newSale() async {
    final invoiceNumber = await _saleRepository.generateInvoiceNumber();
    if (mounted) {
      setState(() {
        _cartItems.clear();
        _paymentMethod = 'cash';
        _selectedWalletId = null;
        _currentInvoiceNumber = invoiceNumber;
      });
    }
  }

  void _searchProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProducts = _allProducts;
      } else {
        _filteredProducts = _allProducts.where((p) {
          return p.name.toLowerCase().contains(query.toLowerCase()) ||
              (p.sku?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
              (p.barcode?.toLowerCase().contains(query.toLowerCase()) ?? false);
        }).toList();
      }
    });
  }

  void _addToCart(ProductModel product) {
    if (product.quantity <= 0) {
      _showMessage(_tr('المنتج غير متوفر', 'Product out of stock'));
      return;
    }

    final index = _cartItems.indexWhere((item) => item.product.id == product.id);

    if (index != -1) {
      final cartItem = _cartItems[index];
      final availableQty = product.quantity;

      if (cartItem.quantity < availableQty) {
        setState(() => _cartItems[index].quantity++);
      } else {
        _showMessage(
          '${_tr('لا يمكن تجاوز الكمية المتوفرة', 'Cannot exceed available stock')}: $availableQty',
        );
      }
    } else {
      setState(() => _cartItems.add(CartItem(product: product, salePrice: product.salePrice)));
    }
  }

  void _removeFromCart(int productId) {
    setState(() => _cartItems.removeWhere((item) => item.product.id == productId));
  }

  void _incrementQuantity(int productId) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index == -1) return;

    final freshProduct = _allProducts.firstWhere(
          (p) => p.id == productId,
      orElse: () => _cartItems[index].product,
    );

    if (_cartItems[index].quantity < freshProduct.quantity) {
      setState(() => _cartItems[index].quantity++);
    } else {
      _showMessage(
        '${_tr('لا يمكن تجاوز الكمية المتوفرة', 'Cannot exceed stock')}: ${freshProduct.quantity}',
      );
    }
  }

  void _decrementQuantity(int productId) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (_cartItems[index].quantity > 1) {
        setState(() => _cartItems[index].quantity--);
      } else {
        setState(() => _cartItems.removeAt(index));
      }
    }
  }

  void _updateSalePrice(int productId, double newPrice) {
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1 && newPrice > 0) {
      setState(() => _cartItems[index].salePrice = newPrice);
    }
  }

  double get _totalAmount {
    double total = 0;
    for (var item in _cartItems) {
      total += item.totalPrice;
    }
    return total;
  }

  int get _totalItems {
    int count = 0;
    for (var item in _cartItems) {
      count += item.quantity;
    }
    return count;
  }

  String get _paymentLabel {
    if (_paymentMethod == 'cash') return _tr('نقداً', 'Cash');
    final wallet = _wallets.firstWhere(
          (w) => w.id == _selectedWalletId,
      orElse: () => WalletModel(uuid: '', name: '?', createdBy: 0),
    );
    return '${_tr('محفظة', 'Wallet')} (${wallet.name})';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Theme.of(context).colorScheme.error),
    );
  }

  // ===== فتح السلة =====
  void _openCartSheet() {
    if (_cartItems.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final colorScheme = Theme.of(sheetContext).colorScheme;
            final viewInsets = MediaQuery.of(sheetContext).viewInsets.bottom;
            final safeBottom = MediaQuery.of(sheetContext).padding.bottom;

            return Padding(
              padding: EdgeInsets.only(bottom: viewInsets),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetContext).size.height * 0.92,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                // ✅ SingleChildScrollView يلف كل المحتوى - يحل مشكلة الكيبورد
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(bottom: safeBottom + 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Drag Handle
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colorScheme.outline.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      // Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        child: Row(
                          children: [
                            Icon(Icons.shopping_bag, color: colorScheme.primary, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _tr('سلة البيع', 'Sales Cart'),
                                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                                  ),
                                  Text(
                                    '${_cartItems.length} ${_tr('منتجات', 'items')} • $_totalItems ${_tr('قطعة', 'pcs')}',
                                    style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                FocusScope.of(sheetContext).unfocus();
                                Navigator.pop(sheetContext);
                              },
                              icon: Icon(Icons.close, color: colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: colorScheme.outline.withValues(alpha: 0.15)),
                      // Items List (استخدام Column بدل ListView)
                      ..._cartItems.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: _buildCartItem(sheetContext, item, setSheetState),
                      )),
                      Divider(height: 1, color: colorScheme.outline.withValues(alpha: 0.15)),
                      // Payment Section
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tr('طريقة الدفع', 'Payment Method'),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildPaymentTab(
                                      sheetContext,
                                      label: _tr('نقداً', 'Cash'),
                                      icon: Icons.money,
                                      isActive: _paymentMethod == 'cash',
                                      onTap: () {
                                        setState(() => _paymentMethod = 'cash');
                                        setSheetState(() {});
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildPaymentTab(
                                      sheetContext,
                                      label: _tr('محفظة', 'Wallet'),
                                      icon: Icons.wallet,
                                      isActive: _paymentMethod == 'wallet',
                                      onTap: () {
                                        setState(() => _paymentMethod = 'wallet');
                                        setSheetState(() {});
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_paymentMethod == 'wallet') ...[
                              const SizedBox(height: 10),
                              if (_wallets.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: colorScheme.errorContainer.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.warning_amber, size: 18, color: colorScheme.error),
                                      const SizedBox(width: 6),
                                      Text(
                                        _tr('لا توجد محافظ نشطة', 'No active wallets'),
                                        style: TextStyle(fontSize: 12, color: colorScheme.error),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: _wallets.map((wallet) {
                                    final isSelected = _selectedWalletId == wallet.id;
                                    return InkWell(
                                      onTap: () {
                                        setState(() => _selectedWalletId = wallet.id);
                                        setSheetState(() {});
                                      },
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: isSelected ? colorScheme.primary.withValues(alpha: 0.1) : colorScheme.surface,
                                          border: Border.all(
                                            color: isSelected ? colorScheme.primary : colorScheme.outline.withValues(alpha: 0.3),
                                            width: isSelected ? 1.5 : 1,
                                          ),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.account_balance_wallet,
                                              size: 14,
                                              color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              wallet.name,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${wallet.currentBalance.toStringAsFixed(0)}',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: colorScheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                            ],
                          ],
                        ),
                      ),
                      Divider(height: 1, color: colorScheme.outline.withValues(alpha: 0.15)),
                      // Checkout Section
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _tr('الإجمالي الكلي', 'Grand Total'),
                                  style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
                                ),
                                Text(
                                  _money(_totalAmount),
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorScheme.primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: _cartItems.isEmpty
                                    ? null
                                    : () {
                                  FocusScope.of(sheetContext).unfocus();
                                  if (_paymentMethod == 'wallet' && _selectedWalletId == null) {
                                    _showMessage(_tr('اختر المحفظة', 'Select wallet'));
                                    return;
                                  }
                                  Navigator.pop(sheetContext);
                                  _showConfirmDialog();
                                },
                                icon: const Icon(Icons.check_circle, size: 20),
                                label: Text(
                                  _tr('متابعة تأكيد البيع', 'Continue to Confirm'),
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) => setState(() {}));
  }

  Widget _buildPaymentTab(
      BuildContext context, {
        required String label,
        required IconData icon,
        required bool isActive,
        required VoidCallback onTap,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: isActive ? colorScheme.primary : colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? colorScheme.primary : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem item, StateSetter setSheetState) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          // Row 1: الاسم + الإجمالي
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: colorScheme.onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${_tr('السعر الأساسي', 'Base')}: ${item.product.salePrice.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 10, color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(
                _money(item.totalPrice),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colorScheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Row 2: الكمية + تعديل السعر + حذف
          Row(
            children: [
              // Quantity Controls
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _qtyButton(
                      Icons.remove,
                      colorScheme.onSurface,
                          () {
                        _decrementQuantity(item.product.id!);
                        setSheetState(() {});
                      },
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                      ),
                    ),
                    _qtyButton(
                      Icons.add,
                      colorScheme.primary,
                          () {
                        _incrementQuantity(item.product.id!);
                        setSheetState(() {});
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // ✅ حقل تعديل السعر - أكبر وأوضح
              if (_allowPriceOverride)
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: TextFormField(
                      initialValue: item.salePrice.toStringAsFixed(0),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      textInputAction: TextInputAction.done,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        labelText: _tr('السعر', 'Price'),
                        labelStyle: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
                        prefixIcon: Icon(Icons.edit, size: 14, color: colorScheme.primary),
                        prefixIconConstraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.5)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.5)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: colorScheme.primary, width: 2),
                        ),
                        filled: true,
                        fillColor: colorScheme.surface,
                      ),
                      onFieldSubmitted: (v) {
                        final price = double.tryParse(v);
                        if (price != null && price > 0) {
                          _updateSalePrice(item.product.id!, price);
                          setSheetState(() {});
                        }
                      },
                    ),
                  ),
                )
              else
                Expanded(
                  child: Container(
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      _tr('السعر ثابت', 'Fixed Price'),
                      style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              // Delete Button
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colorScheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  onPressed: () {
                    _removeFromCart(item.product.id!);
                    setSheetState(() {});
                  },
                  icon: Icon(Icons.delete_outline, color: colorScheme.error, size: 20),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  // ===== Confirm Dialog =====
  Future<void> _showConfirmDialog() async {
    final colorScheme = Theme.of(context).colorScheme;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.help_outline, color: Color(0xFFF59E0B), size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _tr('تأكيد عملية البيع؟', 'Confirm Sale?'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _tr(
                'يرجى مراجعة التفاصيل قبل التنفيذ. سيتم تسجيل العملية وإصدار الفاتورة.',
                'Please review before confirming. The sale will be recorded and an invoice issued.',
              ),
              style: const TextStyle(fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _confirmRow(_tr('عدد المنتجات', 'Items'), '$_totalItems'),
                  const SizedBox(height: 6),
                  _confirmRow(_tr('طريقة الدفع', 'Payment'), _paymentLabel),
                  const SizedBox(height: 6),
                  _confirmRow(_tr('الإجمالي', 'Total'), _money(_totalAmount), isHighlight: true),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_tr('مراجعة السلة', 'Review Cart')),
          ),
          ElevatedButton(
            onPressed: _isProcessing ? null : () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(_tr('تأكيد البيع', 'Confirm Sale')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _completeSale();
    }
  }

  Widget _confirmRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 13,
            fontWeight: FontWeight.bold,
            color: isHighlight ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    );
  }

  // ===== Complete Sale =====
  Future<void> _completeSale() async {
    if (_isProcessing || _cartItems.isEmpty) return;

    if (_paymentMethod == 'wallet' && _selectedWalletId == null) {
      _showMessage(_tr('اختر المحفظة', 'Select wallet'));
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final sale = SaleModel(
        uuid: '',
        invoiceNumber: _currentInvoiceNumber,
        saleDate: DateTime.now(),
        subtotal: _totalAmount,
        totalAmount: _totalAmount,
        paymentMethod: _paymentMethod,
        soldBy: widget.user.id!,
      );

      final saleItems = _cartItems.map((item) => SaleItemModel(
        uuid: '',
        saleId: 0,
        productId: item.product.id!,
        quantity: item.quantity,
        unitPrice: item.salePrice,
        purchasePriceAtSale: item.product.purchasePrice,
        totalPrice: item.totalPrice,
        profitAmount: item.profit,
      )).toList();

      final completedItems = List<CartItem>.from(_cartItems);
      final completedTotal = _totalAmount;
      final completedPayment = _paymentLabel;
      final completedInvoice = _currentInvoiceNumber;

      final saleId = await _saleRepository.createSale(
        sale: sale,
        saleItems: saleItems,
        walletId: _paymentMethod == 'wallet' ? _selectedWalletId : null,
      );

      if (saleId <= 0) {
        _showMessage(_tr('فشل إتمام البيع', 'Sale failed'));
        return;
      }

      if (!mounted) return;

      setState(() => _cartItems.clear());

      // قاعدة البيانات أصبحت المصدر الحقيقي بعد البيع؛ نعيد تحميل المخزون والمحافظ.
      await _reloadData();

      // توليد فاتورة جديدة بعد نجاح البيع. فشل هذه الخطوة لا يلغي البيع السابق.
      try {
        await _newSale();
      } catch (_) {
        if (mounted) {
          setState(() {
            _currentInvoiceNumber = '';
            _paymentMethod = 'cash';
            _selectedWalletId = null;
          });
        }
      }

      if (mounted) {
        _showSuccessDialog(
          completedInvoice,
          completedTotal,
          completedPayment,
          completedItems,
        );
      }
    } catch (e) {
      if (mounted) {
        _showMessage(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _reloadData() async {
    try {
      final products = await _productRepository.getAllProducts();
      final wallets = await _walletRepository.getActiveWallets();

      if (!mounted) return;

      setState(() {
        _allProducts = products;
        _filteredProducts = products;
        _wallets = wallets;

        if (_selectedWalletId != null) {
          final exists = wallets.any((w) => w.id == _selectedWalletId);
          if (!exists) _selectedWalletId = null;
        }
      });
    } catch (_) {
      // البيع تم بالفعل داخل transaction؛ لا نعرضه كعملية فاشلة
      // إذا تعذر تحديث بيانات الواجهة فقط.
    }
  }

  void _showSuccessDialog(String invoice, double total, String payment, List<CartItem> items) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: colorScheme.primary, size: 30),
            ),
            const SizedBox(height: 10),
            Text(
              _tr('تمت عملية البيع بنجاح', 'Sale Completed'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _confirmRow(_tr('رقم الفاتورة', 'Invoice'), invoice),
              const SizedBox(height: 6),
              _confirmRow(_tr('طريقة الدفع', 'Payment'), payment),
              const SizedBox(height: 6),
              _confirmRow(_tr('المبلغ', 'Total'), _money(total), isHighlight: true),
            ],
          ),
        ),
        actions: [
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _printInvoice(invoice, total, payment, items),
                      icon: const Icon(Icons.print, size: 16),
                      label: Text(_tr('طباعة', 'Print'), style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _shareInvoicePdf(invoice, total, payment, items),
                      icon: const Icon(Icons.picture_as_pdf, size: 16),
                      label: Text(_tr('PDF', 'PDF'), style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(_tr('عملية جديدة', 'New Sale')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===== Print =====
  Future<void> _printInvoice(String invoice, double total, String payment, List<CartItem> items) async {
    final pdf = await _buildReceiptPdf(invoice, total, payment, items);

    // الفاتورة مصممة بعرض 80mm، لذلك نطلب من نافذة الطباعة
    // استخدام نفس المقاس بدل فتحها افتراضياً على A4.
    await Printing.layoutPdf(
      format: PdfPageFormat.roll80,
      dynamicLayout: false,
      onLayout: (_) async => pdf.save(),
    );
  }

  Future<void> _shareInvoicePdf(String invoice, double total, String payment, List<CartItem> items) async {
    final pdf = await _buildReceiptPdf(invoice, total, payment, items);

    // نفس مقاس الفاتورة عند الحفظ كـ PDF حتى لا تظهر مزاحة داخل صفحة A4.
    await Printing.layoutPdf(
      format: PdfPageFormat.roll80,
      dynamicLayout: false,
      onLayout: (_) async => pdf.save(),
    );
  }

  // ✅ فاتورة احترافية بتصميم احترافي 80mm
  Future<pw.Document> _buildReceiptPdf(
      String invoice,
      double total,
      String payment,
      List<CartItem> items,
      ) async {
    final fontData = await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
    final fontDataBold = await rootBundle.load('assets/fonts/NotoNaskhArabic-SemiBold.ttf');
    final regularFont = pw.Font.ttf(fontData);
    final boldFont = pw.Font.ttf(fontDataBold);

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        margin: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        build: (context) {
          final now = DateTime.now();
          final dateStr = '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
          final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // ===== Header =====
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'بيت الطفل للألعاب',
                      style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'فرع صنعاء - المركز الرئيسي',
                      style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'هاتف: 770000000 | الرقم الضريبي: 30012345',
                      style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(height: 1, thickness: 0.5, color: PdfColors.grey500, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 4),
              // ===== Invoice Info =====
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'رقم الفاتورة: $invoice',
                    style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    'الكاشير: ${widget.user.fullName}',
                    style: pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
              pw.SizedBox(height: 3),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('التاريخ: $dateStr', style: pw.TextStyle(fontSize: 8)),
                  pw.Text('الوقت: $timeStr', style: pw.TextStyle(fontSize: 8)),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Divider(height: 1, thickness: 0.5, color: PdfColors.grey500, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 3),
              // ===== Table Header =====
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey200,
                  border: pw.Border(
                    top: pw.BorderSide(color: PdfColors.grey600, width: 0.5),
                    bottom: pw.BorderSide(color: PdfColors.grey600, width: 0.5),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                        child: pw.Text(
                          'الصنف',
                          style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'الكمية',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'السعر',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'الإجمالي',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              // ===== Table Rows =====
              ...items.map((item) => pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.3),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                        child: pw.Text(
                          item.product.name,
                          style: pw.TextStyle(fontSize: 8),
                          maxLines: 1,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        '${item.quantity}',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        '${item.salePrice.toStringAsFixed(0)}',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        '${item.totalPrice.toStringAsFixed(0)}',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              )),
              pw.SizedBox(height: 5),
              pw.Divider(height: 1, thickness: 0.5, color: PdfColors.grey500, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 4),
              // ===== Summary =====
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('عدد الأصناف:', style: pw.TextStyle(fontSize: 8)),
                  pw.Text('${items.length} ${_tr('مواد', 'items')}', style: pw.TextStyle(fontSize: 8)),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('المجموع الفرعي:', style: pw.TextStyle(fontSize: 8)),
                  pw.Text('${total.toStringAsFixed(0)} ر.ي', style: pw.TextStyle(fontSize: 8)),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('الخصم:', style: pw.TextStyle(fontSize: 8)),
                  pw.Text('0 ر.ي', style: pw.TextStyle(fontSize: 8)),
                ],
              ),
              pw.SizedBox(height: 5),
              // ===== Total Box =====
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey300,
                  border: pw.Border.all(color: PdfColors.black, width: 1),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'الإجمالي النهائي:',
                      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      '${total.toStringAsFixed(0)} ر.ي',
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 5),
              // ===== Payment Method =====
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('طريقة الدفع:', style: pw.TextStyle(fontSize: 8)),
                  pw.Text(payment, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('المبلغ المدفوع:', style: pw.TextStyle(fontSize: 8)),
                  pw.Text('${total.toStringAsFixed(0)} ر.ي', style: pw.TextStyle(fontSize: 8)),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Divider(height: 1, thickness: 0.5, color: PdfColors.grey500, borderStyle: pw.BorderStyle.dashed),
              pw.SizedBox(height: 5),
              // ===== Footer =====
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'شكراً لزيارتكم! نتمنى لكم يوماً سعيداً',
                      style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'البضاعة المباعة تُرجع وتُستبدل خلال 3 أيام مع إحضار الفاتورة',
                      style: pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 6),
              // ===== Barcode =====
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.code128(),
                      data: invoice,
                      width: 160,
                      height: 35,
                      drawText: false,
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      invoice,
                      style: pw.TextStyle(fontSize: 7, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 4),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      appBar: AppBar(
        title: Text(_tr('نقطة البيع', 'Point of Sale')),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _currentInvoiceNumber,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: colorScheme.primary))
          : Stack(
        children: [
          Column(
            children: [
              // Search
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outline.withValues(alpha: 0.15)),
                  ),
                  child: TextField(
                    onChanged: _searchProducts,
                    decoration: InputDecoration(
                      hintText: _tr('ابحث عن منتج...', 'Search products...'),
                      hintStyle: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
                      prefixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant, size: 20),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _tr('المنتجات', 'Products'),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                    ),
                    Text(
                      '${_filteredProducts.length} ${_tr('منتج', 'products')}',
                      style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _filteredProducts.isEmpty
                    ? Center(
                  child: Text(
                    _tr('لا توجد منتجات', 'No products'),
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                )
                    : GridView.builder(
                  padding: EdgeInsets.fromLTRB(12, 4, 12, 90 + bottomInset),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _filteredProducts.length,
                  itemBuilder: (_, i) => _buildProductCard(_filteredProducts[i]),
                ),
              ),
            ],
          ),
          if (_cartItems.isNotEmpty)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12 + bottomInset,
              child: _buildFloatingCartBar(),
            ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    final colorScheme = Theme.of(context).colorScheme;
    final isOutOfStock = product.quantity <= 0;

    return InkWell(
      onTap: () => _addToCart(product),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outline.withValues(alpha: 0.15)),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: (isOutOfStock ? colorScheme.error : colorScheme.primary).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.toys,
                    size: 26,
                    color: isOutOfStock ? colorScheme.error : colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.name,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${_tr('المتوفر', 'Stock')}: ${product.quantity}',
              style: TextStyle(
                fontSize: 9,
                color: product.isLowStock ? colorScheme.error : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${product.salePrice.toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colorScheme.primary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isOutOfStock ? colorScheme.outline : colorScheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingCartBar() {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(15),
      color: Colors.transparent,
      child: InkWell(
        onTap: _openCartSheet,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF17201A),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    '$_totalItems',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('إجمالي السلة', 'Cart Total'),
                      style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.6)),
                    ),
                    Text(
                      _money(_totalAmount),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text(
                      _tr('عرض السلة', 'View Cart'),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, color: Colors.white, size: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartItem {
  final ProductModel product;
  int quantity;
  double salePrice;

  CartItem({required this.product, this.quantity = 1, required this.salePrice});

  double get totalPrice => salePrice * quantity;
  double get profit => (salePrice - product.purchasePrice) * quantity;
}