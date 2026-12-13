import '../../core/theme/retail_design.dart';
import '../../core/store/store_provider.dart';
import '../../core/store/brand_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/auth/auth_service.dart';
import '../../core/localization/app_localizations.dart';
import '../../modules/manager/presentation/screens/manager_dashboard_screen.dart';
import '../../modules/worker/presentation/screens/worker_dashboard_screen.dart';
import 'change_password_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService.instance;

  String? _activeSheet;
  bool _isLoading = false;
  bool _obscureAdminPass = true;
  bool _obscureWorkerPass = true;

  final _adminFormKey = GlobalKey<FormState>();
  final _workerFormKey = GlobalKey<FormState>();
  final _adminUserController = TextEditingController();
  final _adminPassController = TextEditingController();
  final _workerUserController = TextEditingController();
  final _workerPassController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _sheetAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _sheetAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Cubic(0.32, 0.72, 0, 1),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _adminUserController.dispose();
    _adminPassController.dispose();
    _workerUserController.dispose();
    _workerPassController.dispose();
    super.dispose();
  }

  String _tr(String ar, String en) {
    return AppLocalizations.of(context).isArabic ? ar : en;
  }

  void _openSheet(String role) {
    setState(() => _activeSheet = role);
    _animationController.duration=RetailDesign.motion(context);
    _animationController.forward();
  }

  void _closeSheet() {
    FocusScope.of(context).unfocus();
    _animationController.reverseDuration=RetailDesign.motion(context);
    _animationController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _activeSheet = null;
          _adminUserController.clear();
          _adminPassController.clear();
          _workerUserController.clear();
          _workerPassController.clear();
        });
      }
    });
  }

  // ✅ نافذة تأكيد الخروج
  Future<bool?> _showExitConfirmation() {
    final colorScheme = Theme.of(context).colorScheme;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.exit_to_app, color: colorScheme.error, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _tr('تأكيد الخروج', 'Confirm Exit'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tr(
                'هل أنت متأكد من رغبتك في الخروج من التطبيق؟',
                'Are you sure you want to exit the app?',
              ),
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 18, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _tr(
                        'لم تقم بتسجيل الدخول بعد',
                        'You have not logged in yet',
                      ),
                      style: TextStyle(fontSize: 12, color: colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              _tr('إلغاء', 'Cancel'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.exit_to_app, size: 18),
            label: Text(_tr('خروج', 'Exit')),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin(String role) async {
    final formKey = role == 'admin' ? _adminFormKey : _workerFormKey;
    final userController = role == 'admin' ? _adminUserController : _workerUserController;
    final passController = role == 'admin' ? _adminPassController : _workerPassController;

    if (_isLoading || !formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    var didNavigate = false;

    try {
      final result = await _authService.login(
        userController.text.trim(),
        passController.text,
        expectedRole: role == 'admin' ? 'manager' : 'worker',
      );

      if (!mounted) return;

      if (result.success && result.user != null) {
        final user = result.user!;

        if (role == 'admin' && !user.isManager) {
          _showError(_tr('هذا الحساب ليس حساب مدير', 'This account is not a manager'));
          setState(() => _isLoading = false);
          return;
        }

        if (role == 'worker' && !user.isWorker) {
          _showError(_tr('هذا الحساب ليس حساب عامل', 'This account is not a worker'));
          setState(() => _isLoading = false);
          return;
        }

        if (user.mustChangePassword) {
          didNavigate = true;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => ChangePasswordScreen(user: user)),
          );
          return;
        }

        didNavigate = true;
        if (user.isManager) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => ManagerDashboardScreen(user: user)),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => WorkerDashboardScreen(user: user)),
          );
        }
      } else {
        _showError(result.message ?? _tr('فشل تسجيل الدخول', 'Login failed'));
      }
    } catch (e) {
      if (mounted) _showError(_tr('فشل تسجيل الدخول', 'Login failed'));
    } finally {
      if (mounted && !didNavigate) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFF44336),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF4F7F6);
    final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textMain = isDark ? Colors.white : const Color(0xFF1F2937);
    final textSec = isDark ? Colors.grey.shade400 : const Color(0xFF6B7280);
    final inputBg = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF3F4F6);

    // ✅ PopScope لاعتراض زر الرجوع
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        // إذا كان الشيت مفتوح → أغلقه
        if (_activeSheet != null) {
          _closeSheet();
          return;
        }

        // إذا لا يوجد شيت مفتوح → اعرض تأكيد الخروج
        final shouldExit = await _showExitConfirmation();
        if (shouldExit == true && mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: bgColor,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            // ===== الشاشة الرئيسية =====
            AnimatedBuilder(
              animation: _sheetAnimation,
              builder: (context, child) {
                final scale = 1 - (_sheetAnimation.value * 0.08);
                final translateY = _sheetAnimation.value * 10;
                return Transform.translate(
                  offset: Offset(0, translateY),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(_sheetAnimation.value * 40),
                      ),
                      child: child,
                    ),
                  ),
                );
              },
              child: _buildMainScreen(
                surfaceColor: surfaceColor,
                textMain: textMain,
                textSec: textSec,
                isDark: isDark,
              ),
            ),

            // ===== الطبقة المعتمة =====
            if (_activeSheet != null)
              AnimatedBuilder(
                animation: _sheetAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _sheetAnimation.value * 0.5,
                    child: GestureDetector(
                      onTap: _closeSheet,
                      child: Container(color: Colors.black),
                    ),
                  );
                },
              ),

            // ===== الشيت السفلي =====
            if (_activeSheet != null)
              AnimatedBuilder(
                animation: _sheetAnimation,
                builder: (context, child) {
                  final bottomInset = MediaQuery.of(context).viewInsets.bottom;
                  return Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: FractionalTranslation(
                      translation: Offset(0, 1 - _sheetAnimation.value),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: bottomInset),
                        child: child,
                      ),
                    ),
                  );
                },
                child: _buildLoginSheet(
                  role: _activeSheet!,
                  surfaceColor: surfaceColor,
                  textMain: textMain,
                  textSec: textSec,
                  inputBg: inputBg,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ===== الشاشة الرئيسية =====
  Widget _buildMainScreen({
    required Color surfaceColor,
    required Color textMain,
    required Color textSec,
    required bool isDark,
  }) {
    return SafeArea(
      child: RetailWorkspace(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: StoreProvider.current.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: StoreProvider.current.primary.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const BrandLogo(size: 56, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              StoreProvider.current.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: textMain,
              ),
            ),
            if(StoreProvider.current.description.isNotEmpty) Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:8),child:Text(StoreProvider.current.description,textAlign:TextAlign.center,maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(color:textSec))),
            const SizedBox(height: 8),
            Text(
              _tr('قم باختيار طريقة الدخول المناسبة', 'Choose your login type'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textSec,
              ),
            ),
            const SizedBox(height: 28),
            _buildOptionCard(
              surfaceColor: surfaceColor,
              textMain: textMain,
              textSec: textSec,
              iconBg: const Color(0xFFFEF3C7),
              iconColor: const Color(0xFFF59E0B),
              icon: Icons.admin_panel_settings,
              title: _tr('دخول المدير', 'Manager Login'),
              subtitle: _tr('إدارة النظام والصلاحيات', 'System management'),
              onTap: () => _openSheet('admin'),
            ),
            const SizedBox(height: 16),
            _buildOptionCard(
              surfaceColor: surfaceColor,
              textMain: textMain,
              textSec: textSec,
              iconBg: const Color(0xFFDBEAFE),
              iconColor: const Color(0xFF3B82F6),
              icon: Icons.person,
              title: _tr('دخول العامل', 'Worker Login'),
              subtitle: _tr('المبيعات ونقاط البيع (POS)', 'Sales and POS'),
              onTap: () => _openSheet('worker'),
            ),
          ],
        ),
      )),
    );
  }

  Widget _buildOptionCard({
    required Color surfaceColor,
    required Color textMain,
    required Color textSec,
    required Color iconBg,
    required Color iconColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black.withValues(alpha: 0.02)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 24, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: textMain,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: textSec),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: textSec),
            ],
          ),
        ),
      ),
    );
  }

  // ===== الشيت السفلي =====
  Widget _buildLoginSheet({
    required String role,
    required Color surfaceColor,
    required Color textMain,
    required Color textSec,
    required Color inputBg,
  }) {
    final isAdmin = role == 'admin';
    final accentColor = isAdmin ? const Color(0xFFF59E0B) : const Color(0xFF3B82F6);
    final formKey = isAdmin ? _adminFormKey : _workerFormKey;
    final userController = isAdmin ? _adminUserController : _workerUserController;
    final passController = isAdmin ? _adminPassController : _workerPassController;
    final obscurePass = isAdmin ? _obscureAdminPass : _obscureWorkerPass;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _closeSheet,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: inputBg,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(Icons.close, size: 18, color: textMain),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      isAdmin
                          ? _tr('تسجيل دخول المدير', 'Manager Login')
                          : _tr('تسجيل دخول العامل', 'Worker Login'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textMain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 36),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFormField(
                        label: _tr('اسم المستخدم', 'Username'),
                        hint: _tr('أدخل اسم المستخدم', 'Enter username'),
                        icon: Icons.person_outline,
                        controller: userController,
                        textMain: textMain,
                        inputBg: inputBg,
                        accentColor: accentColor,
                        validator: (v) => (v == null || v.isEmpty)
                            ? _tr('مطلوب', 'Required')
                            : null,
                      ),
                      const SizedBox(height: 20),
                      _buildFormField(
                        label: _tr('كلمة المرور', 'Password'),
                        hint: _tr('أدخل كلمة المرور', 'Enter password'),
                        icon: Icons.lock_outline,
                        controller: passController,
                        textMain: textMain,
                        inputBg: inputBg,
                        accentColor: accentColor,
                        obscureText: obscurePass,
                        showToggle: true,
                        onToggle: () {
                          setState(() {
                            if (isAdmin) {
                              _obscureAdminPass = !_obscureAdminPass;
                            } else {
                              _obscureWorkerPass = !_obscureWorkerPass;
                            }
                          });
                        },
                        validator: (v) => (v == null || v.isEmpty)
                            ? _tr('مطلوبة', 'Required')
                            : null,
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : () => _handleLogin(role),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 5,
                            shadowColor: accentColor.withValues(alpha: 0.5),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : Text(
                            _tr('تسجيل الدخول', 'Login'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required Color textMain,
    required Color inputBg,
    required Color accentColor,
    bool obscureText = false,
    bool showToggle = false,
    VoidCallback? onToggle,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textMain,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          textDirection: TextDirection.rtl,
          style: TextStyle(color: textMain),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade500),
            prefixIcon: Icon(icon, color: Colors.grey.shade500),
            suffixIcon: showToggle
                ? IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey.shade500,
              ),
              onPressed: onToggle,
            )
                : null,
            filled: true,
            fillColor: inputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: accentColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFF44336)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          ),
        ),
      ],
    );
  }
}