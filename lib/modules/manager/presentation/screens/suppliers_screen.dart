import '../../../../core/theme/retail_design.dart';
import 'package:flutter/material.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/repositories/supplier_repository.dart';
import 'supplier_form_screen.dart';
import 'supplier_detail_screen.dart';

class SuppliersScreen extends StatefulWidget {
  final UserModel user;

  const SuppliersScreen({super.key, required this.user});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final SupplierRepository _supplierRepository = SupplierRepository(DatabaseHelper.instance);
  final TextEditingController _searchController = TextEditingController();

  List<SupplierModel> _suppliers = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final suppliers = await _supplierRepository.getAllSuppliers();
    final stats = await _supplierRepository.getSuppliersStats();
    if (mounted) {
      setState(() {
        _suppliers = suppliers;
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  void _openAddSupplier() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SupplierFormScreen(user: widget.user),
      ),
    );
    if (result == true) _loadData();
  }

  void _openDetail(SupplierModel supplier) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SupplierDetailScreen(user: widget.user, supplier: supplier),
      ),
    );
    if (result == true) _loadData();
  }

  List<SupplierModel> get _filteredSuppliers {
    if (_searchQuery.isEmpty) return _suppliers;
    return _suppliers.where((s) {
      return s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (s.phone?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (s.companyName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr('الموردين', 'Suppliers')),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _openAddSupplier,
          ),
        ],
      ),
      body: _isLoading
          ? const RetailStatus.loading()
          : Column(
        children: [
          // بحث
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: _tr('بحث عن مورد...', 'Search supplier...'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: colorScheme.surface,
                isDense: true,
              ),
            ),
          ),
          // إحصائيات
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    _tr('عدد الموردين', 'Suppliers'),
                    (_stats['total_suppliers'] ?? 0).toDouble(),
                    Icons.people,
                    const Color(0xFF2196F3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    context,
                    _tr('إجمالي الديون', 'Total Debt'),
                    _stats['total_debt'] ?? 0,
                    Icons.warning,
                    const Color(0xFFF44336),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // قائمة الموردين
          Expanded(
            child: _filteredSuppliers.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store, size: 64, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(
                    _tr('لا يوجد موردين', 'No suppliers'),
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  12 + MediaQuery.of(context).padding.bottom,
                ),
                itemCount: _filteredSuppliers.length,
                itemBuilder: (context, index) {
                  final supplier = _filteredSuppliers[index];
                  return _buildSupplierCard(context, supplier);
                },
              ),
            ),
          ),
        ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value.toStringAsFixed(0),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierCard(BuildContext context, SupplierModel supplier) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasDebt = supplier.balance > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: (supplier.isActive ? const Color(0xFF2196F3) : Colors.grey).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.store,
            color: supplier.isActive ? const Color(0xFF2196F3) : Colors.grey,
          ),
        ),
        title: Text(
          supplier.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: supplier.isActive ? colorScheme.onSurface : Colors.grey,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (supplier.phone != null && supplier.phone!.isNotEmpty)
              Text('${_tr('هاتف', 'Phone')}: ${supplier.phone}', style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
            if (supplier.companyName != null && supplier.companyName!.isNotEmpty)
              Text('${_tr('شركة', 'Company')}: ${supplier.companyName}', style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: hasDebt ? const Color(0xFFF44336).withValues(alpha: 0.1) : const Color(0xFF4CAF50).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    hasDebt
                        ? '${_tr('دين', 'Debt')}: ${supplier.balance}'
                        : _tr('لا يوجد دين', 'No Debt'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: hasDebt ? const Color(0xFFF44336) : const Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward, color: colorScheme.onSurfaceVariant),
        onTap: () => _openDetail(supplier),
      ),
    );
  }
}