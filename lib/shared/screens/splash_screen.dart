import '../../core/theme/retail_design.dart';
import 'package:provider/provider.dart';
import '../../core/store/store_provider.dart';
import '../../core/store/brand_logo.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'change_password_screen.dart';
import '../../core/services/business_day_service.dart';
import '../../core/auth/session_manager.dart';
import '../../core/database/database_helper.dart';
import 'first_run_wizard_screen.dart';
import 'role_selection_screen.dart';
import '../../modules/manager/presentation/screens/manager_dashboard_screen.dart';
import '../../modules/worker/presentation/screens/worker_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final BusinessDayService _businessDayService = BusinessDayService.instance;
  final SessionManager _sessionManager = SessionManager.instance;

  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
    await context.read<StoreProvider>().reload();
    await _businessDayService.ensureBusinessDay();
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final hasManager = await _authHasManager();
    if (!mounted) return;
    if (!hasManager) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const FirstRunWizardScreen()),
      );
      return;
    }

    final currentUser = await _sessionManager.getCurrentUser();
    if (!mounted) return;
    if (currentUser != null && currentUser.isActive) {
      if (currentUser.mustChangePassword) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChangePasswordScreen(user: currentUser)));
        return;
      }
      if (currentUser.isManager) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ManagerDashboardScreen(user: currentUser)),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => WorkerDashboardScreen(user: currentUser)),
        );
      }
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    );
    } catch (e) { if (mounted) setState(() => _error = 'تعذر فتح بيانات المتجر. تحقق من التخزين ثم أعد المحاولة.'); }
  }

  Future<bool> _authHasManager() async {
    final result = await DatabaseHelper.instance.query(
        'users',
        where: "role = 'manager'",
      );
    return result.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<StoreProvider>().profile;
    final fill = profile.adaptiveContrast ? profile.brandPrimary : profile.primary;
    final ink = RetailDesign.inkOn(fill);
    return Scaffold(
      backgroundColor: fill,
      body: SafeArea(child: Center(
        child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: profile.logoPath.isEmpty
                  ? Padding(padding: const EdgeInsets.all(10), child: Image.asset('assets/branding/retail_icon_master.png', fit: BoxFit.contain))
                  : BrandLogo(size: 50, color: profile.primary),
            ),
            const SizedBox(height: 24),
            Text(
              profile.name,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32 * profile.fontScale, fontWeight: FontWeight.bold, color: ink),
            ),
            const SizedBox(height: 8),
            Text(
              RetailDesign.tr(context, 'نظام إدارة المتاجر ونقاط البيع', 'Retail management & POS'),
              style: TextStyle(
                fontSize: 14 * profile.fontScale,
                color: ink,
              ),
            ),
            const SizedBox(height: 40),
            if (_error != null) ...[Text(_error!, style: TextStyle(color: ink), textAlign: TextAlign.center), TextButton(onPressed: () { setState(() => _error = null); _initialize(); }, child: Text(RetailDesign.tr(context, 'إعادة المحاولة', 'Retry'), style: TextStyle(color: ink)))] else SizedBox(
              width: 35,
              height: 35,
              child: CircularProgressIndicator(color: ink, strokeWidth: 3),
            ),
          ],
        )),
      )),
    );
  }
}