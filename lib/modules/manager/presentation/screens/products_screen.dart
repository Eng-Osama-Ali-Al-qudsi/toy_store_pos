import '../../../../core/theme/retail_design.dart';
import '../../../../features/retail/presentation/catalog_transfer_screen.dart';
import '../../../../features/retail/presentation/retail_screens.dart';
import '../../../../features/retail/data/retail_repository.dart';
import 'package:flutter/material.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/product_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/product_repository.dart';

class ProductsScreen extends StatefulWidget {
  final UserModel user;

  const ProductsScreen({super.key, required this.user});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductRepository _productRepository =
  ProductRepository(DatabaseHelper.instance);

  final TextEditingController _searchController = TextEditingController();

  List<ProductModel> _products = [];
  Map<int,String> _dynamicValues = {};
  List<Map<String, dynamic>> _categories = [];

  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadProducts({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() => _isLoading = true);
    }

    final products = await _productRepository.getAllProducts();
    final categories = await _productRepository.getAllCategories();
    final dynamicValues = await RetailRepository().searchValues();

    if (!mounted) return;

    setState(() {
      _products = products;
      _categories = categories;
      _dynamicValues = dynamicValues;
      _isLoading = false;
    });
  }

  void _searchProducts(String query) {
    setState(() {
      _searchQuery = query.trim();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
    FocusScope.of(context).unfocus();
  }

  int get _lowStockCount =>
      _products.where((product) => product.isLowStock).length;

  int get _totalQuantity => _products.fold<int>(
    0,
        (total, product) => total + product.quantity,
  );

  String _formatNumber(num value) {
    final number = value.toDouble();
    return number.toStringAsFixed(
      number.truncateToDouble() == number ? 0 : 2,
    );
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => _ProductDialog(
        categories: _categories,
        onSave: (product, fields) async {
          await _productRepository.addProduct(product,fields:fields);
          await _loadProducts(showLoader: false);

          if (!mounted) return;
          if (!context.mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          Navigator.pop(context);
          messenger.showSnackBar(
            SnackBar(
              content: Text(_tr('تم إضافة المنتج', 'Product added')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _showEditProductDialog(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => _ProductDialog(
        categories: _categories,
        product: product,
        onSave: (updatedProduct, fields) async {
          await _productRepository.updateProduct(updatedProduct,fields:fields);
          await _loadProducts(showLoader: false);

          if (!mounted) return;
          if (!context.mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          Navigator.pop(context);
          messenger.showSnackBar(
            SnackBar(
              content: Text(_tr('تم تحديث المنتج', 'Product updated')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final colorScheme = Theme.of(context).colorScheme;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.delete_outline_rounded,
          color: colorScheme.error,
          size: 32,
        ),
        title: Text(_tr('حذف المنتج', 'Delete Product')),
        content: Text(
          '${_tr('هل تريد حذف', 'Do you want to delete')} '
              '${product.name}؟',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_tr('إلغاء', 'Cancel')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(_tr('حذف', 'Delete')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _productRepository.deleteProduct(product.id!);
      await _loadProducts(showLoader: false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_tr('تم حذف المنتج', 'Product deleted')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _getCategoryName(int? categoryId) {
    for (final category in _categories) {
      if (category['id'] == categoryId) {
        return category['name'] as String? ??
            _tr('غير محدد', 'Uncategorized');
      }
    }

    return _tr('غير محدد', 'Uncategorized');
  }

  List<ProductModel> get _filteredProducts {
    if (_searchQuery.isEmpty) return _products;

    final query = _searchQuery.toLowerCase();

    return _products.where((product) {
      final category = _getCategoryName(product.categoryId).toLowerCase();

      return product.name.toLowerCase().contains(query) ||
          (product.sku?.toLowerCase().contains(query) ?? false) ||
          (product.barcode?.toLowerCase().contains(query) ?? false) ||
          (_dynamicValues[product.id]?.toLowerCase().contains(query) ?? false) || category.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final products = _filteredProducts;

    return Scaffold(
      backgroundColor:
      colorScheme.surfaceContainerHighest.withValues(alpha: 0.22),
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tr('المنتجات', 'Products'),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 19,
              ),
            ),
            Text(
              _tr(
                '${_products.length} منتج مسجل',
                '${_products.length} registered products',
              ),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(tooltip:_tr('استيراد وتصدير','Import/export'),icon:const Icon(Icons.import_export),onPressed:() async {
            await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const CatalogTransferScreen()));
            if(!mounted)return;
            await _loadProducts();
          }),
          IconButton(
            tooltip: _tr('تحديث', 'Refresh'),
            onPressed:
            _isLoading ? null : () => _loadProducts(showLoader: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProductDialog,
        icon: const Icon(Icons.add_rounded),
        label: Text(_tr('منتج جديد', 'New Product')),
      ),
      body: _isLoading
          ? _buildLoadingState(context)
          : RefreshIndicator(
        onRefresh: () => _loadProducts(showLoader: false),
        child: RetailList(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            14,
            14,
            14,
            94 + MediaQuery.of(context).padding.bottom,
          ),
          children: [
            _buildSummaryCard(context),
            const SizedBox(height: 12),
            _buildSearchField(context),
            const SizedBox(height: 12),
            _buildResultsHeader(context, products.length),
            const SizedBox(height: 8),
            if (products.isEmpty)
              _buildEmptyState(context)
            else
              ...products.map(
                    (product) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildProductCard(context, product),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          Text(
            _tr('جاري تحميل المنتجات...', 'Loading products...'),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.78),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('نظرة سريعة على المخزون', 'Inventory overview'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _tr(
                        'متابعة المنتجات والكميات بسهولة',
                        'Track products and quantities easily',
                      ),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryStat(
                  icon: Icons.category_outlined,
                  label: _tr('المنتجات', 'Products'),
                  value: '${_products.length}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryStat(
                  icon: Icons.layers_outlined,
                  label: _tr('إجمالي الكمية', 'Total qty'),
                  value: '$_totalQuantity',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryStat(
                  icon: Icons.warning_amber_rounded,
                  label: _tr('مخزون منخفض', 'Low stock'),
                  value: '$_lowStockCount',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: _searchController,
      onChanged: _searchProducts,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: _tr(
          'ابحث بالاسم أو SKU أو التصنيف...',
          'Search by name, SKU, or category...',
        ),
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          tooltip: _tr('مسح البحث', 'Clear search'),
          onPressed: _clearSearch,
          icon: const Icon(Icons.close_rounded),
        )
            : null,
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.08),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.65),
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsHeader(BuildContext context, int count) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Text(
          _searchQuery.isEmpty
              ? _tr('قائمة المنتجات', 'Product list')
              : _tr('نتائج البحث', 'Search results'),
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasSearch = _searchQuery.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasSearch
                  ? Icons.search_off_rounded
                  : Icons.inventory_2_outlined,
              color: colorScheme.primary,
              size: 34,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            hasSearch
                ? _tr('لا توجد نتائج مطابقة', 'No matching results')
                : _tr('لا توجد منتجات بعد', 'No products yet'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            hasSearch
                ? _tr(
              'جرّب اسمًا أو رمز SKU أو تصنيفًا مختلفًا.',
              'Try another name, SKU, or category.',
            )
                : _tr(
              'ابدأ بإضافة أول منتج إلى المخزون.',
              'Start by adding your first product.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          if (hasSearch)
            OutlinedButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.close_rounded),
              label: Text(_tr('مسح البحث', 'Clear search')),
            )
          else
            FilledButton.icon(
              onPressed: _showAddProductDialog,
              icon: const Icon(Icons.add_rounded),
              label: Text(_tr('إضافة منتج', 'Add Product')),
            ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product) {
    final colorScheme = Theme.of(context).colorScheme;
    final categoryName = _getCategoryName(product.categoryId);
    final isLowStock = product.isLowStock;

    final tone = isLowStock ? colorScheme.error : colorScheme.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showEditProductDialog(product),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isLowStock
                  ? colorScheme.error.withValues(alpha: 0.20)
                  : colorScheme.outline.withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: tone,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: _tr('خيارات', 'Options'),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showEditProductDialog(product);
                                } else if (value == 'retail') {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => RetailProductScreen(product: product))).then((_) => _loadProducts(showLoader: false));
                                } else if (value == 'delete') {
                                  _deleteProduct(product);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(value: 'retail', child: Text('الخصائص والمتغيرات والوحدات والمخزون')),
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.edit_outlined,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(_tr('تعديل', 'Edit')),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline_rounded,
                                        size: 19,
                                        color: colorScheme.error,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _tr('حذف', 'Delete'),
                                        style: TextStyle(
                                          color: colorScheme.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildInfoChip(
                              context,
                              icon: Icons.category_outlined,
                              label: categoryName,
                            ),
                            _buildInfoChip(
                              context,
                              icon: Icons.inventory_outlined,
                              label:
                              '${_tr('الكمية', 'Qty')}: ${product.quantity}',
                              tone: tone,
                            ),
                            if (product.sku != null &&
                                product.sku!.trim().isNotEmpty)
                              _buildInfoChip(
                                context,
                                icon: Icons.qr_code_2_rounded,
                                label: 'SKU: ${product.sku}',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: colorScheme.outline.withValues(alpha: 0.08),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: _buildPriceBox(
                      context,
                      label: _tr('سعر الشراء', 'Purchase'),
                      value: _formatNumber(product.purchasePrice),
                      icon: Icons.south_west_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPriceBox(
                      context,
                      label: _tr('سعر البيع', 'Sale'),
                      value: _formatNumber(product.salePrice),
                      icon: Icons.north_east_rounded,
                      emphasize: true,
                    ),
                  ),
                ],
              ),
              if (isLowStock) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.error.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: colorScheme.error,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          _tr(
                            'المخزون منخفض ويحتاج إلى متابعة',
                            'Low stock — restocking may be needed',
                          ),
                          style: TextStyle(
                            color: colorScheme.error,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(
      BuildContext context, {
        required IconData icon,
        required String label,
        Color? tone,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = tone ?? colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 13,
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBox(
      BuildContext context, {
        required String label,
        required String value,
        required IconData icon,
        bool emphasize = false,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    final tone =
    emphasize ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: emphasize ? 0.07 : 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: tone,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$value ${_tr('ر.ي', 'YER')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tone,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductDialog extends StatefulWidget {
  final List<Map<String, dynamic>> categories;
  final ProductModel? product;
  final Future<void> Function(ProductModel,Map<int,String>) onSave;

  const _ProductDialog({
    required this.categories,
    this.product,
    required this.onSave,
  });

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _reorderController = TextEditingController(text: '5');
  bool _saving = false;
  final _quantityController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _salePriceController = TextEditingController();

  int? _selectedCategoryId;

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  @override
  void initState() {
    super.initState();

    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _skuController.text = widget.product!.sku ?? '';
      _barcodeController.text = widget.product!.barcode ?? '';
      _descriptionController.text = widget.product!.description ?? '';
      _reorderController.text = widget.product!.minQuantityAlert.toString();
      _quantityController.text = widget.product!.quantity.toString();
      _purchasePriceController.text =
          widget.product!.purchasePrice.toString();
      _salePriceController.text = widget.product!.salePrice.toString();
      _selectedCategoryId = widget.product!.categoryId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _descriptionController.dispose();
    _reorderController.dispose();
    _quantityController.dispose();
    _purchasePriceController.dispose();
    _salePriceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_formKey.currentState!.validate() && _selectedCategoryId != null) {
      final quantity = int.tryParse(_quantityController.text);
      final cost = double.tryParse(_purchasePriceController.text);
      final price = double.tryParse(_salePriceController.text);
      if (quantity == null || quantity < 0 || cost == null || !cost.isFinite || cost < 0 || price == null || !price.isFinite || price < 0) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الكمية والأسعار يجب أن تكون أرقامًا صحيحة وغير سالبة'))); return;
      }
      final product = ProductModel(
        id: widget.product?.id,
        uuid: widget.product?.uuid ?? '',
        name: _nameController.text.trim(),
        sku: _skuController.text.trim().isEmpty
            ? null
            : _skuController.text.trim(),
        categoryId: _selectedCategoryId,
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        minQuantityAlert: int.parse(_reorderController.text),
        supplierId: widget.product?.supplierId,
        imageUrl: widget.product?.imageUrl,
        branchId: widget.product?.branchId,
        createdAt: widget.product?.createdAt,
        updatedAt: widget.product?.updatedAt,
        isActive: widget.product?.isActive ?? true,
        syncStatus: widget.product?.syncStatus ?? 'pending',
        quantity: int.tryParse(_quantityController.text) ?? 0,
        purchasePrice:
        double.tryParse(_purchasePriceController.text) ?? 0,
        salePrice: double.tryParse(_salePriceController.text) ?? 0,
        createdBy: widget.product?.createdBy,
      );

      setState(() => _saving = true);
      try {
        final fields=await RetailRepository().draftFields(product.categoryId,product.id);
        if(!mounted)return;
        if(fields.isEmpty){await widget.onSave(product,{});}else{
          Map<int,String>? chosen;
          final confirmed=await editRetailFields(context,fields,(values) async { chosen=values; });
          if(confirmed&&chosen!=null&&mounted)await widget.onSave(product,chosen!);
        }
      }
      catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر حفظ المنتج: $e'))); }
      finally { if (mounted) setState(() => _saving = false); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isEditing = widget.product != null;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isEditing
                  ? Icons.edit_outlined
                  : Icons.add_box_outlined,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isEditing
                  ? _tr('تعديل المنتج', 'Edit Product')
                  : _tr('إضافة منتج', 'Add Product'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: _tr('اسم المنتج', 'Product Name'),
                    prefixIcon: const Icon(Icons.inventory_2_outlined),
                  ),
                  validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? _tr('مطلوب', 'Required')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _skuController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText:
                    'SKU (${_tr('اختياري', 'optional')})',
                    prefixIcon: const Icon(Icons.qr_code_2_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _barcodeController, decoration: const InputDecoration(labelText: 'الباركود (اختياري)')),
                const SizedBox(height: 12),
                TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'الوصف (اختياري)')),
                const SizedBox(height: 12),
                TextFormField(controller: _reorderController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'حد إعادة الطلب'), validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0 ? 'أدخل عددًا صحيحًا غير سالب' : null),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedCategoryId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: _tr('التصنيف', 'Category'),
                    prefixIcon: const Icon(Icons.category_outlined),
                  ),
                  items: widget.categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category['id'] as int?,
                      child: Text(
                        category['name'] as String? ?? '',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  validator: (value) => value == null
                      ? _tr('اختر التصنيف', 'Select a category')
                      : null,
                  onChanged: (value) {
                    setState(() => _selectedCategoryId = value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: _tr('الكمية', 'Quantity'),
                          prefixIcon:
                          const Icon(Icons.numbers_rounded),
                        ),
                        validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? _tr('مطلوب', 'Required')
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _purchasePriceController,
                  textInputAction: TextInputAction.next,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: _tr('سعر الشراء', 'Purchase Price'),
                    prefixIcon: const Icon(Icons.south_west_rounded),
                  ),
                  validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? _tr('مطلوب', 'Required')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _salePriceController,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: _tr('سعر البيع', 'Sale Price'),
                    prefixIcon: const Icon(Icons.north_east_rounded),
                  ),
                  validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? _tr('مطلوب', 'Required')
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_tr('إلغاء', 'Cancel')),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save_outlined),
          label: Text(_tr('حفظ', 'Save')),
        ),
      ],
    );
  }
}
