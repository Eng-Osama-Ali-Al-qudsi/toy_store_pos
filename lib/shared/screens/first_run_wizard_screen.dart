import '../../core/store/setup_draft.dart';
import '../../core/store/initial_store_options.dart';
import '../../core/theme/retail_design.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/theme_provider.dart';
import 'dart:io';
import '../../core/store/brand_logo.dart';
import 'package:provider/provider.dart';
import '../../core/store/store_profile.dart';
import '../../core/store/store_provider.dart';
import '../../core/store/business_preset.dart';
import 'package:flutter/material.dart';
import '../../core/rbac/auth/auth_service.dart';
import 'role_selection_screen.dart';

class FirstRunWizardScreen extends StatefulWidget {
  const FirstRunWizardScreen({super.key});

  @override
  State<FirstRunWizardScreen> createState() => _FirstRunWizardScreenState();
}

class _FirstRunWizardScreenState extends State<FirstRunWizardScreen> {
  final AuthService _authService = AuthService.instance;
  final PageController _pageController = PageController();

  String _businessType = 'general';
  String _brandPrimary = '2E7D32';
  String _logoPath = '';
  String _fontChoice = 'cairo';
  String _surfaceChoice = 'default';
  bool _adaptiveContrast = false;
  int _fontPercent = 100;
  String _secondary = 'F57C00';
  String _accent = '1565C0';
  bool _pickingLogo = false;
  bool _profileCommitted = false;
  bool _restoring = true;
  bool _checkpointing = false;
  String _persistedLogo = '';
  String _dimension = 'count';
  final Set<String> _hidden = {};
  final _draftStore = const SetupDraft();
  final _address = TextEditingController();
  final _tax = TextEditingController();
  final _description = TextEditingController();
  final _unit = TextEditingController();
  final _wallet = TextEditingController();
  static const _titles = ['مرحباً', 'هوية المتجر', 'إعداد التشغيل', 'بيانات المدير', 'تأمين الحساب', 'المراجعة'];
  InitialStoreOptions get _options => InitialStoreOptions(unitName: _unit.text, dimension: _dimension, walletName: _wallet.text);

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    try {
      final d = await _draftStore.load();
      if (!mounted) return;
      if (d.isNotEmpty) {
        _storeNameController.text = d['name'] ?? '';
        _storePhoneController.text = d['phone'] ?? '';
        _address.text = d['address'] ?? '';
        _tax.text = d['tax'] ?? '';
        _description.text = d['description'] ?? '';
        _businessType = BusinessPreset.byId(d['business'] ?? 'general').id;
        _customType.text = d['custom'] ?? '';
        _brandPrimary = d['primary'] ?? StoreProfile.defaultPrimary;
        _secondary = d['secondary'] ?? StoreProfile.defaultSecondary;
        _accent = d['accent'] ?? StoreProfile.defaultAccent;
        _fontChoice = d['font'] == 'system' ? 'system' : 'cairo';
        _surfaceChoice = ['soft','plain'].contains(d['surface']) ? d['surface']! : 'default';
        _adaptiveContrast = d['adaptive'] == '1';
        _fontPercent = (int.tryParse(d['fontPercent'] ?? '') ?? 100).clamp(85,120).toInt();
        final path = d['logo'] ?? '';
        if (path.isNotEmpty && File(path).existsSync()) _logoPath = _persistedLogo = path;
        _fullNameController.text = d['fullName'] ?? '';
        _usernameController.text = d['username'] ?? '';
        _unit.text = d['unit'] ?? '';
        _wallet.text = d['wallet'] ?? '';
        _dimension = InitialStoreOptions.dimensions.contains(d['dimension']) ? d['dimension']! : 'count';
        _hidden.addAll((d['hidden'] ?? '').split(',').where(StoreProfile.optionalMenuKeys.contains));
        // A password is never saved; a resumed review must re-enter it.
        _currentPage = (int.tryParse(d['page'] ?? '') ?? 0).clamp(0,4).toInt();
        if (_currentPage > 1 && _draftProfile.validate() != null) _currentPage = 1;
        if (_currentPage > 3 && _fullNameController.text.trim().isEmpty) _currentPage = 3;
      }
    } catch (_) {
      if (mounted) _showMessage('تعذر استعادة المسودة؛ يمكنك متابعة إعداد جديد.');
    }
    if (!mounted) return;
    final resumePage = _currentPage;
    setState(() => _restoring = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) _pageController.jumpToPage(resumePage);
    });
  }

  Future<bool> _checkpoint(int page) async {
    if (_checkpointing) return false;
    setState(() => _checkpointing = true);
    try {
      await _draftStore.save({
        'page':'$page', 'name':_storeNameController.text, 'phone':_storePhoneController.text,
        'address':_address.text, 'tax':_tax.text, 'description':_description.text,
        'business':_businessType, 'custom':_customType.text, 'primary':_brandPrimary,
        'secondary':_secondary, 'accent':_accent, 'font':_fontChoice, 'surface':_surfaceChoice,
        'adaptive':_adaptiveContrast?'1':'0', 'fontPercent':'$_fontPercent',
        'logo':_logoPath, 'fullName':_fullNameController.text, 'username':_usernameController.text,
        'hidden':_hidden.join(','), 'unit':_unit.text, 'dimension':_dimension, 'wallet':_wallet.text,
      });
      _persistedLogo = _logoPath;
      return true;
    } catch (_) {
      if (mounted) _showMessage('تعذر حفظ تقدم الإعداد؛ أعد المحاولة.');
      return false;
    } finally {
      if (mounted) setState(() => _checkpointing = false);
    }
  }

  Future<void> _move(int page) async {
    FocusScope.of(context).unfocus();
    if (!await _checkpoint(page) || !mounted) return;
    await _pageController.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
  }

  final _customType = TextEditingController();
  int _currentPage = 0;
  bool _isLoading = false;

  final _storeNameController = TextEditingController();
  final _storePhoneController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    if (!_profileCommitted && _logoPath.isNotEmpty && _logoPath != _persistedLogo && !_checkpointing) File(_logoPath).delete().catchError((Object e) => File(_logoPath));
    _address.dispose();
    _tax.dispose();
    _description.dispose();
    _unit.dispose();
    _wallet.dispose();
    _customType.dispose();
    _pageController.dispose();
    _storeNameController.dispose();
    _storePhoneController.dispose();
    _fullNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  StoreProfile get _draftProfile => StoreProfile(name: _storeNameController.text, businessType: _businessType,
      customType: _customType.text, phone: _storePhoneController.text, primaryHex: _brandPrimary, secondaryHex: _secondary, accentHex: _accent, fontChoice: _fontChoice, surfaceChoice: _surfaceChoice, adaptiveContrast: _adaptiveContrast, fontPercent: _fontPercent, logoPath: _logoPath, address: _address.text, taxNumber: _tax.text, description: _description.text, hiddenMenu: _hidden.join(','));

  Future<void> _finishSetup() async {
    if (_isLoading) return;
    final profile = _draftProfile;
    final error = profile.validate();
    if (error != null) { _showMessage(error); return; }
    if (_usernameController.text.trim().isEmpty || _fullNameController.text.trim().isEmpty || _passwordController.text.length < 8) {
      _showMessage('أدخل بيانات المدير وكلمة مرور من 8 أحرف على الأقل'); return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showMessage('كلمتا المرور غير متطابقتين');
      return;
    }

    try { _options.validate(); } catch (e) { _showMessage(e.toString()); return; }
    setState(() => _isLoading = true);

    final result = await _authService.createFirstManager(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      phone: _storePhoneController.text.trim(),
      storeProfile: profile,
      initialOptions: _options,
    );

    if (result.success) {
      _profileCommitted = true;
      try { await _draftStore.clear(); } catch (_) { /* Account already committed; never retry creation. */ }
    }
    if (!mounted) return;
    if (result.success) {
      await context.read<StoreProvider>().reload();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      );
    } else {
      _showMessage(result.message ?? 'فشل إنشاء الحساب');
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFF44336),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_restoring) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final locked = _isLoading || _pickingLogo || _checkpointing;
    return PopScope(canPop: !locked, child: Scaffold(
      appBar: AppBar(title: Text(_titles[_currentPage]), actions: [
        TextButton(onPressed: locked ? null : () async {
          if (await _checkpoint(_currentPage) && mounted) _showMessage('تم حفظ التقدم. ستعيد إدخال كلمة المرور عند العودة.');
        }, child: Text(RetailDesign.tr(context, 'حفظ التقدم', 'Save progress'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
      ]),
      body: SafeArea(child: RetailWorkspace(
        child: Column(
          children: [
            // شريط التقدم
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _currentPage > 0 && !locked
                        ? () => _move(_currentPage - 1)
                        : null,
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_currentPage + 1) / _titles.length,
                      backgroundColor: Colors.grey.shade200,
                      color: StoreProvider.current.primary,
                      minHeight: 8,
                    ),
                  ),
                  Text(' ${_currentPage + 1}/${_titles.length}'),
                ],
              ),
            ),
            Expanded(
              child: AbsorbPointer(absorbing: locked, child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentPage = index),
                children: [
                  _buildWelcomePage(),
                  _buildStoreInfoPage(),
                  _buildOperationsPage(),
                  _buildManagerInfoPage(),
                  _buildCredentialsPage(),
                  _buildReviewPage(),
                ],
              )),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: locked
                    ? null
                    : () async {
                  if (_currentPage < 5) {
                    if (_currentPage == 1) {
                      final error = _draftProfile.validate();
                      if(error!=null){_showMessage(error);return;}
                    }
                    if (_currentPage == 3 && _fullNameController.text.trim().isEmpty) {_showMessage('أدخل اسم المدير');return;}
                    if (_currentPage == 4 && (_usernameController.text.trim().isEmpty || _passwordController.text.length<8 || _passwordController.text!=_confirmPasswordController.text)) {_showMessage('تحقق من اسم المستخدم وكلمتي المرور');return;}
                    if (_currentPage == 2) { try { _options.validate(); } catch (e) { _showMessage(e.toString()); return; } }
                    await _move(_currentPage + 1);
                  } else {
                    await _finishSetup();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: StoreProvider.current.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white),
                )
                    : Text(
                  _currentPage == 5 ? 'إنشاء الحساب' : 'التالي',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      )),
    ));
  }

  Widget _buildWelcomePage() => ListView(padding: const EdgeInsets.all(24), children: [
    const Icon(Icons.storefront_outlined, size: 72),
    const SizedBox(height: 20),
    Text('ابدأ متجرك', style: Theme.of(context).textTheme.headlineMedium),
    const Text('اختر نشاطك وهويتك، ثم جهز حساب المدير. يمكنك حفظ تقدمك والعودة لاحقاً. لا نحفظ كلمة المرور في المسودة.'),
    const SizedBox(height: 16),
    const Card(child: ListTile(leading: Icon(Icons.lock_outline), title: Text('إعداد محلي وآمن'), subtitle: Text('لا تُسجل أي أرصدة أو حساب مدير حتى التأكيد النهائي.'))),
  ]);

  Widget _buildOperationsPage() => ListView(padding: const EdgeInsets.all(24), children: [
    Text('إعداد التشغيل', style: Theme.of(context).textTheme.headlineSmall),
    const Card(child: ListTile(leading: Icon(Icons.payments_outlined), title: Text('الريال اليمني YER — منزلتان عشريتان'), subtitle: Text('الخزنة تبدأ دون رصيد جديد. أضف رصيدك الحقيقي لاحقاً من سند إيداع. لا يدعم هذا الإصدار تحويل العملات.'))),
    const SizedBox(height: 16),
    TextField(controller: _wallet, decoration: const InputDecoration(labelText: 'اسم محفظة اختيارية (رصيد صفر)')),
    const SizedBox(height: 16),
    const Text('الوحدات الأساسية جاهزة: قطعة، كرتون، جرام، كيلو، لتر، متر وغيرها.'),
    TextField(controller: _unit, decoration: const InputDecoration(labelText: 'وحدة إضافية اختيارية')),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(initialValue: _dimension, decoration: const InputDecoration(labelText: 'نوع الوحدة'), items: const [DropdownMenuItem(value: 'count', child: Text('عدد')), DropdownMenuItem(value: 'mass', child: Text('كتلة')), DropdownMenuItem(value: 'volume', child: Text('حجم')), DropdownMenuItem(value: 'length', child: Text('طول'))], onChanged: (v) => setState(() => _dimension = v!)),
    const SizedBox(height: 16),
    for (final key in StoreProfile.optionalMenuKeys) CheckboxListTile(value: !_hidden.contains(key), title: Text(key == 'customers' ? 'قسم العملاء' : 'قسم الحضور'), onChanged: (v) => setState(() {if (v == true) {_hidden.remove(key);} else {_hidden.add(key);}})),
    const Text('يمكنك إضافة الحقول والتحويلات والدفعات من مركز النشاط بعد إنشاء المتجر.'),
  ]);

  Widget _buildReviewPage() {
    final profile=_draftProfile;
    return ListView(padding:const EdgeInsets.all(24),children:[
      Text('معاينة المتجر',style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:16),
      Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        if(_logoPath.isNotEmpty)Image.file(File(_logoPath),height:72,errorBuilder:(_,__,___)=>const Icon(Icons.storefront)),
        Text(profile.name,style:Theme.of(context).textTheme.titleLarge),
        Text(profile.businessType=='custom'?profile.customType:BusinessPreset.byId(profile.businessType).label),
        Text(profile.phone), Text(profile.address), Text(profile.description), const SizedBox(height:12),
        if (_unit.text.trim().isNotEmpty) Text('وحدة إضافية: ${_unit.text}'),
        if (_wallet.text.trim().isNotEmpty) Text('محفظة: ${_wallet.text} (رصيد صفر)'),
        Text('الأقسام الاختيارية الظاهرة: ${StoreProfile.optionalMenuKeys.length - _hidden.length}'),
        Wrap(spacing:8,children:[for(final color in [profile.brandPrimary,profile.secondary,profile.accent]) CircleAvatar(backgroundColor:color,radius:16)]),
        const SizedBox(height:12),Text('المدير: ${_fullNameController.text}'),Text('المستخدم: ${_usernameController.text}'),
        const Text('العملة الحالية: YER — منزلتان عشريتان'),
        const Text('تُحفظ بيانات المتجر وحساب المدير عند التأكيد فقط. لا تُضاف منتجات أو أرصدة وهمية.'),
      ]))),
    ]);
  }

  Widget _buildStoreInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.store, size: 80, color: StoreProvider.current.primary),
          const SizedBox(height: 24),
          const Text(
            'بيانات المتجر',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(initialValue: context.watch<LocaleProvider>().currentLanguage,
            decoration: const InputDecoration(labelText: 'اللغة / Language'),
            items: const [DropdownMenuItem(value:'ar',child:Text('العربية')),DropdownMenuItem(value:'en',child:Text('English'))],
            onChanged: (v) { final locale=context.read<LocaleProvider>(); if(v=='en'){locale.setEnglish();}else{locale.setArabic();} }),
          const SizedBox(height: 12),
          DropdownButtonFormField<ThemeMode>(initialValue:context.watch<ThemeProvider>().themeMode,
            decoration:const InputDecoration(labelText:'المظهر / Appearance'),
            items:const [DropdownMenuItem(value:ThemeMode.light,child:Text('فاتح / Light')),DropdownMenuItem(value:ThemeMode.dark,child:Text('داكن / Dark')),DropdownMenuItem(value:ThemeMode.system,child:Text('النظام / System'))],
            onChanged:(v){if(v!=null)context.read<ThemeProvider>().setThemeMode(v);}),
          const SizedBox(height:12),
          DropdownButtonFormField<String>(initialValue:_fontChoice,decoration:const InputDecoration(labelText:'الخط / Font'),items:const [DropdownMenuItem(value:'cairo',child:Text('Cairo')),DropdownMenuItem(value:'system',child:Text('System'))],onChanged:(v)=>setState(()=>_fontChoice=v!)),
          const SizedBox(height:12),
          DropdownButtonFormField<String>(initialValue:_surfaceChoice,decoration:const InputDecoration(labelText:'الخلفية / Background'),items:const [DropdownMenuItem(value:'default',child:Text('افتراضية')),DropdownMenuItem(value:'plain',child:Text('بسيطة')),DropdownMenuItem(value:'soft',child:Text('هادئة'))],onChanged:(v)=>setState(()=>_surfaceChoice=v!)),
          const SizedBox(height: 12),
          TextField(
            controller: _storeNameController,
            decoration: InputDecoration(
              labelText: 'اسم المحل',
              prefixIcon: const Icon(Icons.store),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(initialValue: _businessType, decoration: const InputDecoration(labelText: 'نوع النشاط'),
            items: BusinessPreset.all.map((p) => DropdownMenuItem(value: p.id, child: Text(p.label))).toList(),
            onChanged: (v) => setState(() => _businessType = v!)),
          if (_businessType == 'custom') TextField(controller: _customType, decoration: const InputDecoration(labelText: 'اسم النشاط المخصص')),
          const SizedBox(height: 15),
          Wrap(spacing: 8, children: [for (final hex in ['2E7D32', '243B55', '5B347D']) ChoiceChip(label: Container(width: 28, height: 20, color: StoreProfile.color(hex, '2E7D32')), selected: _brandPrimary == hex, onSelected: (_) => setState(() { _brandPrimary = hex; _secondary = hex=='243B55'?'C78D42':hex=='5B347D'?'BF8267':'F57C00'; _accent = hex=='243B55'?'147D92':hex=='5B347D'?'266C73':'1565C0'; }))]),
          SwitchListTile(title: Text(RetailDesign.tr(context, 'التباين التكيفي', 'Adaptive contrast')), value: _adaptiveContrast, onChanged: (v)=>setState(() { _adaptiveContrast=v; if(!v&&!StoreProfile.readablePrimary(_brandPrimary)) _brandPrimary=StoreProfile.defaultPrimary; })),
          if (_adaptiveContrast) Wrap(spacing:8,children:[for(final hex in ['E0F2F1','FFF4D9','111827']) ChoiceChip(label:Text('#$hex'),selected:_brandPrimary==hex,onSelected:(_)=>setState(()=>_brandPrimary=hex))]),
          Text(RetailDesign.tr(context, 'حجم الخط: $_fontPercent%', 'Font size: $_fontPercent%')),
          Slider(value:_fontPercent.toDouble(),min:85,max:120,divisions:7,onChanged:(v)=>setState(()=>_fontPercent=v.round())),
          if (_logoPath.isNotEmpty) Image.file(File(_logoPath), height: 70, fit: BoxFit.contain),
          OutlinedButton.icon(onPressed: _pickingLogo ? null : () async {
            setState(() => _pickingLogo = true);
            try {
              final path = await LogoFiles.pick();
              if (path != null && mounted) {final old = _logoPath; setState(() => _logoPath = path); if (old.isNotEmpty && old != _persistedLogo) await File(old).delete();}
              else if (path != null) {await File(path).delete();}
            } catch (e) {if (mounted) _showMessage('تعذر اختيار الشعار: $e');}
            finally {if (mounted) setState(() => _pickingLogo = false);}
          }, icon: const Icon(Icons.image_outlined), label: const Text('اختيار شعار اختياري')),
          const SizedBox(height: 15),
          TextField(
            controller: _storePhoneController,
            decoration: InputDecoration(
              labelText: 'رقم الهاتف',
              prefixIcon: const Icon(Icons.phone),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          TextField(controller: _address, decoration: const InputDecoration(labelText: 'العنوان')),
          const SizedBox(height: 12),
          TextField(controller: _tax, decoration: const InputDecoration(labelText: 'الرقم الضريبي (اختياري)')),
          const SizedBox(height: 12),
          TextField(controller: _description, maxLength: 300, decoration: const InputDecoration(labelText: 'وصف المتجر')),
        ],
      ),
    );
  }

  Widget _buildManagerInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.person, size: 80, color: StoreProvider.current.primary),
          const SizedBox(height: 24),
          const Text(
            'بيانات المدير',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _fullNameController,
            decoration: InputDecoration(
              labelText: 'الاسم الكامل',
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCredentialsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.lock, size: 80, color: StoreProvider.current.primary),
          const SizedBox(height: 24),
          const Text(
            'بيانات الدخول',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: 'اسم المستخدم',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _passwordController,
            decoration: InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _confirmPasswordController,
            decoration: InputDecoration(
              labelText: 'تأكيد كلمة المرور',
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            obscureText: true,
          ),
        ],
      ),
    );
  }
}