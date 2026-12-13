import '../../../../core/theme/retail_design.dart';
import '../../../../features/retail/data/batch_repository.dart';
import '../../../../features/retail/data/retail_repository.dart';
import '../../../../features/retail/domain/retail_rules.dart';
import '../../../../features/retail/presentation/retail_screens.dart';
import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/supplier_repository.dart';
import '../../data/repositories/purchase_repository.dart';

class PurchaseFormScreen extends StatefulWidget {
  final UserModel user;

  const PurchaseFormScreen({super.key, required this.user});

  @override
  State<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProductRepository _productRepository = ProductRepository(DatabaseHelper.instance);
  final SupplierRepository _supplierRepository = SupplierRepository(DatabaseHelper.instance);
  final PurchaseRepository _purchaseRepository = PurchaseRepository(DatabaseHelper.instance);

  List<SupplierModel> _suppliers = [];
  List<ProductModel> _products = [];
  final List<PurchaseItem> _items = [];

  SupplierModel? _selectedSupplier;
  DateTime _purchaseDate = DateTime.now();
  DateTime _expectedDeliveryDate = DateTime.now().add(const Duration(days: 7));
  String _status = 'draft';
  String _paymentType = 'credit';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadData() async {
    final suppliers = await _supplierRepository.getActiveSuppliers();
    final products = await _productRepository.getAllProducts();
    if (mounted) {
      setState(() {
        _suppliers = suppliers;
        _products = products;
      });
    }
  }

  double get _totalAmount {
    return _items.fold(0, (sum, item) => sum + item.totalCost);
  }

  void _addProduct() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return _ProductPickerSheet(
          products: _products,
          onSelect: (product) {
            Navigator.pop(sheetContext);
            _showAddItemDialog(product);
          },
        );
      },
    );
  }

  Future<void> _showAddItemDialog(ProductModel product) async {
    try {
      final units=await RetailRepository().productUnits(product.id!);
      final tracked=await BatchRepository().enabled(product.id!);
      if(!mounted)return;
      final options=[if(units.isEmpty)'الوحدة الأساسية',for(final u in units)'${u['id']} | ${u['name']}'];
      await retailForm(context,product.name,{'الوحدة':options.first,'الكمية':'1','سعر الشراء لكل وحدة مخزون':'${product.purchasePrice}',if(tracked)'رقم الدفعة':'',if(tracked)'تاريخ الإنتاج (اختياري)':'',if(tracked)'انتهاء الصلاحية YYYY-MM-DD':''},(v)async{
        var numerator=1,denominator=1;
        if(units.isNotEmpty){final id=int.parse(v['الوحدة']!.split(' | ').first);final u=units.firstWhere((r)=>r['id']==id);numerator=u['numerator'] as int;denominator=u['denominator'] as int;}
        final quantity=RetailRules.baseQuantity(v['الكمية']!,numerator,denominator);
        final cost=RetailRules.scaled(v['سعر الشراء لكل وحدة مخزون']!,2)/100;
        if(cost<=0)throw ArgumentError('التكلفة يجب أن تكون موجبة');
        if(tracked){BatchRepository.validDate(v['انتهاء الصلاحية YYYY-MM-DD']!);if(v['رقم الدفعة']!.trim().isEmpty)throw ArgumentError('رقم الدفعة مطلوب');}
        setState(()=>_items.add(PurchaseItem(product:product,quantity:quantity,unitCost:cost,lotNumber:v['رقم الدفعة'],producedOn:v['تاريخ الإنتاج (اختياري)'],expiresOn:v['انتهاء الصلاحية YYYY-MM-DD'])));
      },choices:{'الوحدة':options});
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  Future<void> _pickDate(bool isPurchaseDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isPurchaseDate ? _purchaseDate : _expectedDeliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isPurchaseDate) {
          _purchaseDate = picked;
        } else {
          _expectedDeliveryDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (_selectedSupplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tr('اختر المورد', 'Select supplier')), backgroundColor: const Color(0xFFF44336)),
      );
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tr('أضف منتجات', 'Add products')), backgroundColor: const Color(0xFFF44336)),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final purchaseNumber = 'PO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      final purchaseData = {
        'purchase_number': purchaseNumber,
        'purchase_date': _purchaseDate.toIso8601String(),
        'expected_delivery_date': _expectedDeliveryDate.toIso8601String(),
        'supplier_id': _selectedSupplier!.id,
        'total_amount': _totalAmount,
        'paid_amount': 0.0,
        'remaining_amount': _paymentType == 'credit' ? _totalAmount : 0.0,
        'payment_method': 'cash',
        'payment_type': _paymentType,
        'payment_status': 'pending',
        'status': _status,
        'notes': null,
        'branch_id': 1,
        'created_by': widget.user.id!,
      };

      final itemsData = _items.map((item) => {
        'product_id': item.product.id!,
        'quantity': item.quantity,
        'unit_cost': item.unitCost,
        'total_cost': item.totalCost,
        if(item.lotNumber!=null)'lot_number':item.lotNumber,
        if(item.producedOn!=null)'produced_on':item.producedOn,
        if(item.expiresOn!=null)'expires_on':item.expiresOn,
      }).toList();

      await _purchaseRepository.createPurchase(
        purchase: purchaseData,
        purchaseItems: itemsData,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('تم إنشاء أمر الشراء', 'Purchase order created')),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('فشل إنشاء أمر الشراء', 'Failed to create order')),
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
      appBar: AppBar(title: Text(_tr('أمر شراء جديد', 'New Purchase Order'))),
      body: RetailFormScroll(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // اختيار المورد
              DropdownButtonFormField<int>(
                initialValue: _selectedSupplier?.id,
                decoration: InputDecoration(
                  labelText: _tr('المورد', 'Supplier'),
                  prefixIcon: const Icon(Icons.store),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _suppliers.map((s) => DropdownMenuItem(
                  value: s.id,
                  child: Text(s.name),
                )).toList(),
                onChanged: (id) {
                  setState(() {
                    _selectedSupplier = _suppliers.firstWhere((s) => s.id == id);
                  });
                },
              ),
              const SizedBox(height: 12),
              // تواريخ
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        '${_tr('تاريخ الطلب', 'Order')}: ${_purchaseDate.day}/${_purchaseDate.month}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.local_shipping, size: 16),
                      label: Text(
                        '${_tr('الاستلام', 'Delivery')}: ${_expectedDeliveryDate.day}/${_expectedDeliveryDate.month}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // نوع الدفع
              Text(_tr('نوع الدفع', 'Payment Type'), style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'credit', label: Text(_tr('آجل', 'Credit')), icon: const Icon(Icons.schedule, size: 16)),
                  ButtonSegment(value: 'cash', label: Text(_tr('نقدي', 'Cash')), icon: const Icon(Icons.money, size: 16)),
                ],
                selected: {_paymentType},
                onSelectionChanged: (v) => setState(() => _paymentType = v.first),
              ),
              const SizedBox(height: 12),
              // الحالة
              Text(_tr('الحالة', 'Status'), style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(label: Text(_tr('مسودة', 'Draft')), selected: _status == 'draft', onSelected: (_) => setState(() => _status = 'draft')),
                  ChoiceChip(label: Text(_tr('مرسل', 'Sent')), selected: _status == 'sent', onSelected: (_) => setState(() => _status = 'sent')),
                  ChoiceChip(label: Text(_tr('مستلم', 'Received')), selected: _status == 'received', onSelected: (_) => setState(() => _status = 'received')),
                ],
              ),
              const SizedBox(height: 20),
              // قائمة المنتجات
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tr('المنتجات', 'Products'),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: colorScheme.onSurface),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _addProduct,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(_tr('إضافة', 'Add')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
                  ),
                  child: Center(
                    child: Text(
                      _tr('لم تتم إضافة منتجات', 'No products added'),
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ..._items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(item.product.name, style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
                      subtitle: Text(
                        '${item.quantity} × ${item.unitCost} = ${item.totalCost}',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Color(0xFFF44336)),
                        onPressed: () => _removeItem(index),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 16),
              // الإجمالي
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_tr('الإجمالي', 'Total'), style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
                    Text(
                      _totalAmount.toStringAsFixed(0),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // زر الحفظ
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_isSaving ? _tr('جاري الحفظ...', 'Saving...') : _tr('حفظ أمر الشراء', 'Save Order')),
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

class PurchaseItem {
  final ProductModel product;
  final int quantity;
  final double unitCost;

  final String? lotNumber,producedOn,expiresOn;
  PurchaseItem({required this.product, required this.quantity, required this.unitCost,this.lotNumber,this.producedOn,this.expiresOn});

  double get totalCost => quantity * unitCost;
}

class _ProductPickerSheet extends StatefulWidget {
  final List<ProductModel> products;
  final Function(ProductModel) onSelect;

  const _ProductPickerSheet({required this.products, required this.onSelect});

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  String _query = '';

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final filtered = _query.isEmpty
        ? widget.products
        : widget.products.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: colorScheme.outline, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: _tr('بحث عن منتج...', 'Search product...'),
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final p = filtered[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    title: Text(p.name, style: TextStyle(color: colorScheme.onSurface)),
                    subtitle: Text('${_tr('المخزون', 'Stock')}: ${p.quantity}', style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
                    onTap: () => widget.onSelect(p),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}