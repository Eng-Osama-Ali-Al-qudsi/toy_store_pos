import '../../../../core/theme/retail_design.dart';
import '../../../../core/store/receipt_presentation.dart';
import '../../../../shared/screens/receipt_preview_screen.dart';
import '../../../worker/presentation/screens/worker_pos_screen.dart';
import '../../../../features/retail/presentation/refund_screen.dart';
import '../../../../core/store/store_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/database/database_helper.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/sale_repository.dart';

class SalesScreen extends StatefulWidget {
  final UserModel user;

  const SalesScreen({super.key, required this.user});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen>
    with SingleTickerProviderStateMixin {
  final SaleRepository _saleRepository =
  SaleRepository(DatabaseHelper.instance);

  List<Map<String, dynamic>> _sales = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String _filter = 'all';
  int? _openingSaleId;

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.025),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _loadSales();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  String _money(dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    final formatted =
    amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2);
    return '$formatted ${_tr('ر.ي', 'YER')}';
  }

  String _date(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year}';
  }

  String _time(DateTime value) {
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _loadSales({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final sales = await _saleRepository.getAllSalesWithDetails();

      if (!mounted) return;

      setState(() {
        _sales = sales;
        _isLoading = false;
      });

      _animationController.value = 1.0;
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _tr(
          'تعذر تحميل المبيعات. حاول مرة أخرى.',
          'Could not load sales. Please try again.',
        );
      });
    }
  }

  List<Map<String, dynamic>> get _visibleSales {
    final query = _searchQuery.trim().toLowerCase();

    return _sales.where((sale) {
      final invoice =
      (sale['invoice_number'] as String? ?? '').toLowerCase();
      final worker =
      (sale['worker_name'] as String? ?? '').toLowerCase();
      final username =
      (sale['worker_username'] as String? ?? '').toLowerCase();
      final wallet =
      (sale['wallet_name'] as String? ?? '').toLowerCase();
      final payment =
      (sale['payment_method'] as String? ?? 'cash').toLowerCase();
      final status =
      (sale['status'] as String? ?? 'completed').toLowerCase();

      final matchesSearch = query.isEmpty ||
          invoice.contains(query) ||
          worker.contains(query) ||
          username.contains(query) ||
          wallet.contains(query) || (sale['customer_name'] as String? ?? '').toLowerCase().contains(query);

      if (!matchesSearch) return false;

      switch (_filter) {
        case 'cash':
          return payment == 'cash' || (payment == 'mixed' && (sale['cash_paid'] as num? ?? 0)>0);
        case 'wallet':
          return payment == 'wallet' || (payment == 'mixed' && (sale['wallet_paid'] as num? ?? 0)>0);
        case 'credit':
          return sale['credit_terms']!=null;
        case 'completed':
          return status == 'completed';
        case 'cancelled':
          return status == 'cancelled';
        case 'all':
        default:
          return true;
      }
    }).toList();
  }

  double get _completedSalesTotal {
    double total = 0;

    for (final sale in _sales) {
      final status = sale['status'] as String? ?? 'completed';
      if (status == 'completed') {
        total += (sale['total_amount'] as num?)?.toDouble() ?? 0;
      }
    }

    return total;
  }

  int get _completedCount {
    return _sales.where((sale) {
      return (sale['status'] as String? ?? 'completed') == 'completed';
    }).length;
  }

  int get _cancelledCount {
    return _sales.where((sale) {
      return (sale['status'] as String? ?? 'completed') == 'cancelled';
    }).length;
  }

  Future<List<Map<String, dynamic>>> _getSaleItemsWithProductDetails(
      int saleId,
      ) async {
    return _saleRepository.getSaleItemsWithProductDetails(saleId);
  }

  Future<void> _showSaleDetails(Map<String, dynamic> sale) async {
    final saleId = sale['id'] as int? ?? 0;
    if (saleId <= 0 || _openingSaleId != null) return;

    setState(() => _openingSaleId = saleId);

    try {
      final items = await _getSaleItemsWithProductDetails(saleId);

      if (!mounted) return;

      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.48),
        builder: (sheetContext) {
          return _ManagerSaleDetailsSheet(
            sale: sale,
            saleItems: items,
            onPrint: () => _printInvoice(sale, items),
            onRefund: sale['status']=='completed' ? () async {
              Navigator.pop(sheetContext);
              if (await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => RefundScreen(saleId: saleId))) == true && mounted) await _loadSales();
            } : null,
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              'تعذر تحميل تفاصيل الفاتورة',
              'Could not load invoice details',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _openingSaleId = null);
      }
    }
  }

  Future<void> _printInvoice(
      Map<String, dynamic> sale,
      List<Map<String, dynamic>> items,
      ) async {
    try {
      final pdf = await _buildReceiptPdf(sale, items);

      final bytes = await pdf.save();
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptPreviewScreen(bytes: bytes, invoice: sale['invoice_number'] as String? ?? '')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              'تعذرت طباعة الفاتورة',
              'Could not print invoice',
            ),
          ),
        ),
      );
    }
  }

  Future<pw.Document> _buildReceiptPdf(
      Map<String, dynamic> sale,
      List<Map<String, dynamic>> items,
      ) async {
    final fontData =
    await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
    final fontDataBold =
    await rootBundle.load('assets/fonts/NotoNaskhArabic-SemiBold.ttf');

    final regularFont = pw.Font.ttf(fontData);
    final boldFont = pw.Font.ttf(fontDataBold);

    final pdf = pw.Document();
    final appearance = ReceiptPresentation.fromSale(sale);
    final logo = await appearance.logoBytes();

    final invoice = sale['invoice_number'] as String? ?? '';
    final saleDate =
        DateTime.tryParse(sale['sale_date'] as String? ?? '') ?? DateTime.now();
    final workerName =
        sale['worker_name'] as String? ?? _tr('غير محدد', 'Unknown');
    final paymentMethod = sale['payment_method'] as String? ?? 'cash';
    final walletName = sale['wallet_name'] as String?;
    final isCash = paymentMethod == 'cash';
    final total = (sale['total_amount'] as num?)?.toDouble() ?? 0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        margin: const pw.EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 8,
        ),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    if (logo != null) pw.Image(pw.MemoryImage(logo), width: 45, height: 45, fit: pw.BoxFit.contain) else if (appearance.logoPath.isNotEmpty) pw.Text('الشعار المحفوظ غير متاح', style: const pw.TextStyle(fontSize: 7)),
                    pw.Text(
                      sale['store_name_snapshot'] as String? ?? '${StoreProvider.current.name} (هوية حالية)',
                      style: pw.TextStyle(
                        fontSize: appearance.headingSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(sale['store_address_snapshot'] as String? ?? '', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text([sale['store_phone_snapshot'], sale['store_tax_snapshot']].where((v) => v != null && v.toString().isNotEmpty).join(' | '), style: const pw.TextStyle(fontSize: 8)),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      invoice,
                      style: const pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(
                height: 1,
                thickness: 0.5,
                color: PdfColors.grey500,
                borderStyle: pw.BorderStyle.dashed,
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'العامل: $workerName',
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'التاريخ: ${_date(saleDate)}   الوقت: ${_time(saleDate)}',
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                sale['credit_terms']!=null ? 'آجل: ${sale['customer_name']??''} • نقد ${((sale['credit_terms'] as Map)['cash_minor'] as int)/100} • محفظة ${((sale['credit_terms'] as Map)['wallet_minor'] as int)/100} • الدين الأصلي ${((sale['credit_terms'] as Map)['initial_minor'] as int)/100} • الاستحقاق ${(sale['credit_terms'] as Map)['due_date']}' : paymentMethod=='mixed' ? 'مختلط: نقد ${sale['cash_paid']} + محفظة ${sale['wallet_paid']}' : isCash
                    ? 'طريقة الدفع: نقداً'
                    : 'طريقة الدفع: محفظة${walletName != null ? ' ($walletName)' : ''}',
                style: const pw.TextStyle(fontSize: 8),
              ),
              pw.SizedBox(height: 5),
              pw.Divider(
                height: 1,
                thickness: 0.5,
                color: PdfColors.grey500,
                borderStyle: pw.BorderStyle.dashed,
              ),
              pw.SizedBox(height: 3),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 4),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey200,
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Padding(
                        padding:
                        const pw.EdgeInsets.symmetric(horizontal: 3),
                        child: pw.Text(
                          'الصنف',
                          style: const pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'الكمية',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'السعر',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'الإجمالي',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...items.map((item) {
                final productName =
                (item['product_name'] as String?)?.trim().isNotEmpty == true
                    ? item['product_name'] as String
                    : 'منتج #${item['product_id']}';

                final qty = (item['quantity'] as num?)?.toInt() ?? 0;
                final unitPrice =
                    (item['unit_price'] as num?)?.toDouble() ?? 0;
                final itemTotal =
                    (item['total_price'] as num?)?.toDouble() ?? 0;

                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                        color: PdfColors.grey400,
                        width: 0.3,
                      ),
                    ),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 4,
                        child: pw.Padding(
                          padding:
                          const pw.EdgeInsets.symmetric(horizontal: 3),
                          child: pw.Text(
                            productName,
                            maxLines: 2,
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          '$qty',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          unitPrice.toStringAsFixed(2),
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(
                          itemTotal.toStringAsFixed(2),
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              pw.SizedBox(height: 6),
              pw.Text('خصم: ${((sale['discount'] as num?) ?? 0).toStringAsFixed(2)} ر.ي', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('ضريبة: ${((sale['tax_amount'] as num?) ?? 0).toStringAsFixed(2)} ر.ي', style: const pw.TextStyle(fontSize: 8)),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey300,
                  border: pw.Border.all(
                    color: PdfColors.black,
                    width: 1,
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'الإجمالي النهائي:',
                      style: const pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '${total.toStringAsFixed(2)} ر.ي',
                      style: const pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 7),
              if (appearance.historicalUnknown) pw.Text('لم تحفظ إعدادات تصميم هذه الفاتورة تاريخيًا',style:const pw.TextStyle(fontSize:7)),
              if (appearance.footer.isNotEmpty) pw.Center(child:pw.Text(appearance.footer,style:const pw.TextStyle(fontSize:8),textAlign:pw.TextAlign.center)),
              if (appearance.terms.isNotEmpty) pw.Center(child:pw.Text(appearance.terms,style:const pw.TextStyle(fontSize:7),textAlign:pw.TextAlign.center)),
              pw.SizedBox(height: 7),
              pw.Center(
                child: pw.BarcodeWidget(
                  barcode: pw.Barcode.code128(),
                  data: invoice,
                  width: 160,
                  height: 35,
                  drawText: false,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Center(
                child: pw.Text(
                  invoice,
                  style: const pw.TextStyle(
                    fontSize: 7,
                    letterSpacing: 1,
                  ),
                ),
              ),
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
    final l10n = AppLocalizations.of(context);
    final sales = _visibleSales;

    return Scaffold(
      backgroundColor:
      colorScheme.surfaceContainerHighest.withValues(alpha: 0.22),
      appBar: AppBar(
        title: Text(
          l10n.sales,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        actions: [
          IconButton(tooltip:_tr('بيع جديد','New sale'),icon:const Icon(Icons.point_of_sale),onPressed:()async{
            await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>WorkerPosScreen(user:widget.user)));
            if(mounted)await _loadSales();
          }),
          IconButton(
            tooltip: _tr('تحديث', 'Refresh'),
            onPressed: _isLoading
                ? null
                : () => _loadSales(showLoader: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RetailWorkspace(child: _buildBody(context, sales)),
    );
  }

  Widget _buildBody(
      BuildContext context,
      List<Map<String, dynamic>> sales,
      ) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState(context);
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: RefreshIndicator(
          onRefresh: () => _loadSales(showLoader: false),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  child: _buildSummaryCard(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _buildSearchField(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _buildFilters(context),
                ),
              ),
              if (sales.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    0,
                    14,
                    18 + MediaQuery.of(context).padding.bottom,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        return _AnimatedSaleCard(
                          index: index,
                          child: _buildSaleCard(
                            context,
                            sales[index],
                          ),
                        );
                      },
                      childCount: sales.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.78),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.point_of_sale_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _tr('ملخص المبيعات', 'Sales Summary'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _tr(
              'إجمالي المبيعات المكتملة',
              'Completed Sales Total',
            ),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.80),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: _completedSalesTotal,
            ),
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                _money(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMiniSummary(
                  context,
                  icon: Icons.receipt_long_outlined,
                  label: _tr('مكتملة', 'Completed'),
                  value: '$_completedCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniSummary(
                  context,
                  icon: Icons.cancel_outlined,
                  label: _tr('ملغاة', 'Cancelled'),
                  value: '$_cancelledCount',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniSummary(
                  context,
                  icon: Icons.list_alt_rounded,
                  label: _tr('المعروضة', 'Loaded'),
                  value: '${_sales.length}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniSummary(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
      }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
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

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.10),
        ),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.primary,
          ),
          hintText: _tr(
            'ابحث برقم الفاتورة أو العامل أو المحفظة...',
            'Search invoice, worker or wallet...',
          ),
          hintStyle: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            context,
            value: 'all',
            label: _tr('الكل', 'All'),
            icon: Icons.list_alt_rounded,
          ),
          _buildFilterChip(
            context,
            value: 'cash',
            label: _tr('نقداً', 'Cash'),
            icon: Icons.payments_outlined,
          ),
          _buildFilterChip(
            context,
            value: 'wallet',
            label: _tr('محفظة', 'Wallet'),
            icon: Icons.account_balance_wallet_outlined,
          ),
          _buildFilterChip(
            context,
            value: 'credit',
            label: _tr('آجل', 'Credit'),
            icon: Icons.pending_actions,
          ),
          _buildFilterChip(
            context,
            value: 'completed',
            label: _tr('مكتمل', 'Completed'),
            icon: Icons.check_circle_outline_rounded,
          ),
          _buildFilterChip(
            context,
            value: 'cancelled',
            label: _tr('ملغي', 'Cancelled'),
            icon: Icons.cancel_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
      BuildContext context, {
        required String value,
        required String label,
        required IconData icon,
      }) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = _filter == value;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: () => setState(() => _filter = value),
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: selected
                ? colorScheme.primary
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontSize: 11,
                  fontWeight:
                  selected ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSaleCard(
      BuildContext context,
      Map<String, dynamic> sale,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    final saleDate =
        DateTime.tryParse(sale['sale_date'] as String? ?? '') ?? DateTime.now();
    final paymentMethod = sale['payment_method'] as String? ?? 'cash';
    final status = sale['status'] as String? ?? 'completed';
    final walletName = sale['wallet_name'] as String?;
    final workerName = sale['worker_name'] as String?;
    final saleId = sale['id'] as int? ?? 0;
    final isOpening = _openingSaleId == saleId;

    final isCash = paymentMethod == 'cash';

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.09),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isOpening ? null : () => _showSaleDetails(sale),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: colorScheme.primary,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sale['invoice_number'] as String? ?? '',
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colorScheme.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${_date(saleDate)} • ${_time(saleDate)}',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _money(sale['total_amount']),
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: colorScheme.outline.withValues(alpha: 0.09),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    _statusChip(context, status),
                    const SizedBox(width: 7),
                    _paymentChip(
                      context,
                      isCash: isCash,
                      isMixed: paymentMethod == 'mixed',
                    ),
                    if (!isCash &&
                        walletName != null &&
                        walletName.trim().isNotEmpty) ...[
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          walletName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (workerName != null &&
                        workerName.trim().isNotEmpty)
                      Flexible(
                        child: Text(
                          workerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const SizedBox(width: 7),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: isOpening
                          ? SizedBox(
                        key: const ValueKey('loader'),
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      )
                          : Icon(
                        Icons.arrow_forward_ios_rounded,
                        key: const ValueKey('arrow'),
                        size: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paymentChip(
      BuildContext context, {
        required bool isCash,
        required bool isMixed,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCash
                ? Icons.payments_outlined
                : Icons.account_balance_wallet_outlined,
            size: 14,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 4),
          Text(
            isMixed ? _tr('مختلط', 'Mixed') : isCash ? _tr('نقداً', 'Cash') : _tr('محفظة', 'Wallet'),
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(
      BuildContext context,
      String status,
      ) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCompleted = status == 'completed';

    final tone = isCompleted
        ? colorScheme.primary
        : colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        isCompleted
            ? _tr('مكتمل', 'Completed')
            : status == 'cancelled'
            ? _tr('ملغي', 'Cancelled')
            : status,
        style: TextStyle(
          color: tone,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _searchQuery.trim().isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_outlined,
                size: 38,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.trim().isNotEmpty
                  ? _tr('لا توجد نتائج مطابقة', 'No matching results')
                  : _tr('لا توجد مبيعات', 'No sales'),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () => _loadSales(showLoader: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.17,
          ),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: colorScheme.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: colorScheme.error,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _errorMessage ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: FilledButton.icon(
              onPressed: _loadSales,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(_tr('إعادة المحاولة', 'Try Again')),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManagerSaleDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> sale;
  final List<Map<String, dynamic>> saleItems;
  final Future<void> Function() onPrint;
  final Future<void> Function()? onRefund;

  const _ManagerSaleDetailsSheet({
    required this.sale,
    required this.saleItems,
    required this.onPrint,
    this.onRefund,
  });

  String _tr(BuildContext context, String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  String _money(BuildContext context, dynamic value) {
    final amount = (value as num?)?.toDouble() ?? 0;
    final formatted =
    amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2);
    return '$formatted ${_tr(context, 'ر.ي', 'YER')}';
  }

  String _dateTime(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year}  '
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final saleDate =
        DateTime.tryParse(sale['sale_date'] as String? ?? '') ?? DateTime.now();
    final paymentMethod = sale['payment_method'] as String? ?? 'cash';
    final status = sale['status'] as String? ?? 'completed';
    final isCash = paymentMethod == 'cash';
    final workerName = sale['worker_name'] as String?;
    final username = sale['worker_username'] as String?;
    final walletName = sale['wallet_name'] as String?;
    final walletNumber = sale['wallet_number'] as String?;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.60,
      maxChildSize: 0.97,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 9),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outline.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    18,
                    16,
                    18,
                    20 + MediaQuery.of(context).padding.bottom,
                  ),
                  children: [
                    _buildHeader(context, saleDate),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                      context,
                      status: status,
                      isCash: isCash,
                      isMixed: paymentMethod == 'mixed',
                      workerName: workerName,
                      username: username,
                      walletName: walletName,
                      walletNumber: walletNumber,
                    ),
                    const SizedBox(height: 18),
                    _buildProducts(context),
                    const SizedBox(height: 18),
                    _buildTotal(context),
                    const SizedBox(height: 16),
                    _buildPrintButton(context),
                    if (onRefund != null) OutlinedButton.icon(onPressed: onRefund, icon: const Icon(Icons.undo), label: const Text('مرتجع كلي / جزئي')),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(
      BuildContext context,
      DateTime saleDate,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: colorScheme.primary,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tr(context, 'تفاصيل الفاتورة', 'Invoice Details'),
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sale['invoice_number'] as String? ?? '',
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _dateTime(saleDate),
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
    );
  }

  Widget _buildInfoCard(
      BuildContext context, {
        required String status,
        required bool isCash,
        required bool isMixed,
        String? workerName,
        String? username,
        String? walletName,
        String? walletNumber,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.09),
        ),
      ),
      child: Column(
        children: [
          if (workerName != null && workerName.trim().isNotEmpty)
            _infoRow(
              context,
              icon: Icons.person_outline_rounded,
              label: _tr(context, 'العامل', 'Worker'),
              value: workerName,
            ),
          if (workerName != null &&
              workerName.trim().isNotEmpty &&
              username != null &&
              username.trim().isNotEmpty)
            const SizedBox(height: 12),
          if (username != null && username.trim().isNotEmpty)
            _infoRow(
              context,
              icon: Icons.alternate_email_rounded,
              label: _tr(context, 'اسم المستخدم', 'Username'),
              value: username,
            ),
          if ((workerName != null && workerName.trim().isNotEmpty) ||
              (username != null && username.trim().isNotEmpty))
            const SizedBox(height: 12),
          _infoRow(
            context,
            icon: isCash
                ? Icons.payments_outlined
                : Icons.account_balance_wallet_outlined,
            label: _tr(context, 'طريقة الدفع', 'Payment Method'),
            value: sale['credit_terms']!=null ? _tr(context,'آجل / دفعات','Credit / installments') : isMixed ? _tr(context, 'مختلط', 'Mixed') : isCash
                ? _tr(context, 'نقداً', 'Cash')
                : _tr(context, 'محفظة', 'Wallet'),
          ),
          if(sale['credit_terms']!=null) ...[
            Text('${sale['customer_name']??''} • ${(sale['credit_terms'] as Map)['due_date']}'),
            Text('${_tr(context,'المتبقي','Outstanding')}: ${((sale['credit_terms'] as Map)['remaining_minor'] as int)/100}'),
          ],
          if (isMixed) ...[
            const SizedBox(height: 8),
            Text('${_tr(context,'إجمالي المقبوض قبل المرتجعات','Gross receipts before refunds')}: Cash / نقد ${sale['cash_paid']} • Wallet / محفظة ${sale['wallet_paid']}'),
          ],
          if (!isCash &&
              walletName != null &&
              walletName.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _infoRow(
              context,
              icon: Icons.wallet_outlined,
              label: _tr(context, 'المحفظة', 'Wallet'),
              value: walletName,
            ),
          ],
          if (!isCash &&
              walletNumber != null &&
              walletNumber.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _infoRow(
              context,
              icon: Icons.numbers_rounded,
              label: _tr(context, 'رقم المحفظة', 'Wallet No.'),
              value: walletNumber,
            ),
          ],
          const SizedBox(height: 12),
          _infoRow(
            context,
            icon: status == 'completed'
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            label: _tr(context, 'الحالة', 'Status'),
            value: status == 'completed'
                ? _tr(context, 'مكتمل', 'Completed')
                : status == 'cancelled'
                ? _tr(context, 'ملغي', 'Cancelled')
                : status,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
      }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 17,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProducts(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _tr(context, 'المنتجات', 'Products'),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '${saleItems.length} ${_tr(context, 'صنف', 'items')}',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...saleItems.map(
              (item) => _productItem(context, item),
        ),
      ],
    );
  }

  Widget _productItem(
      BuildContext context,
      Map<String, dynamic> item,
      ) {
    final colorScheme = Theme.of(context).colorScheme;

    final productName =
    (item['product_name'] as String?)?.trim().isNotEmpty == true
        ? item['product_name'] as String
        : '${_tr(context, 'منتج', 'Product')} #${item['product_id']}';

    final sku = (item['product_sku'] as String?)?.trim();
    final barcode = (item['product_barcode'] as String?)?.trim();

    final qty = (item['quantity'] as num?)?.toInt() ?? 0;
    final unitPrice = (item['unit_price'] as num?)?.toDouble() ?? 0;
    final total = (item['total_price'] as num?)?.toDouble() ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: colorScheme.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if ((sku != null && sku.isNotEmpty) ||
                    (barcode != null && barcode.isNotEmpty)) ...[
                  const SizedBox(height: 3),
                  Text(
                    [
                      if (sku != null && sku.isNotEmpty) 'SKU: $sku',
                      if (barcode != null && barcode.isNotEmpty)
                        '${_tr(context, 'باركود', 'Barcode')}: $barcode',
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 9,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  '$qty × ${_money(context, unitPrice)}',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _money(context, total),
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotal(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.13),
        ),
      ),
      child: Row(
        children: [
          Text(
            _tr(context, 'الإجمالي النهائي', 'Grand Total'),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          Text(
            _money(context, sale['total_amount']),
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrintButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 52,
      child: FilledButton.icon(
        onPressed: () async {
          await onPrint();
        },
        icon: const Icon(Icons.print_rounded),
        label: Text(
          _tr(context, 'طباعة الفاتورة', 'Print Invoice'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _AnimatedSaleCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedSaleCard({
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ),
      duration: Duration(
        milliseconds: 300 + (index.clamp(0, 8) * 40),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              12 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
