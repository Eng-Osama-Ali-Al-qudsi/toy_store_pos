import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/store/store_provider.dart';
import 'core/store/store_profile.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/retail_design.dart';
import 'core/localization/locale_provider.dart';
import 'core/localization/app_localizations.dart';
import 'shared/screens/splash_screen.dart';

class ToyStoreApp extends StatelessWidget {
  const ToyStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<StoreProvider>().profile;
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return MaterialApp(
      title: profile.name,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(profile),
      darkTheme: buildDarkTheme(profile),
      themeMode: themeProvider.themeMode,
      locale: localeProvider.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }

  // ===== Light Theme =====
  static ThemeData buildLightTheme(StoreProfile profile) {
    final fill = profile.adaptiveContrast ? profile.brandPrimary : profile.primary;
    final ink = RetailDesign.inkOn(fill);
    final focus = RetailDesign.readableOn(profile.primary, Colors.white);
    return ThemeData(
      useMaterial3: true,
      fontFamily: profile.fontFamily,

      // ✅ خط Cairo لجميع النصوص
      textTheme: RetailDesign.scaleTheme(ThemeData.light().textTheme, profile.fontScale, profile.fontFamily),
      primaryTextTheme: RetailDesign.scaleTheme(ThemeData.light().primaryTextTheme, profile.fontScale, profile.fontFamily),

      colorScheme: ColorScheme.light(
        primary: profile.primary,
        secondary: profile.secondary,
        onSecondary: RetailDesign.inkOn(profile.secondary),
        tertiary: profile.accent,
        onTertiary: RetailDesign.inkOn(profile.accent),
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: profile.surfaceChoice == 'default' ? AppColors.background : profile.background(false),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 18 * profile.fontScale,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),

      // ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: fill,
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(profile.buttonRadius.toDouble()),
          ),
          textStyle: TextStyle(fontFamily: profile.fontFamily,
            fontSize: 16 * profile.fontScale,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:fill,foregroundColor:ink,minimumSize:const Size(48,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(profile.buttonRadius.toDouble())))),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: focus, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(fontFamily: profile.fontFamily, color: AppColors.textPrimary),
        hintStyle: TextStyle(fontFamily: profile.fontFamily, color: RetailDesign.readableOn(Colors.grey, Colors.grey.shade50)),
      ),

      // Card
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(profile.cardRadius.toDouble()),
          side: BorderSide(color: focus.withValues(alpha: .18)),
        ),
        color: Colors.white,
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: focus,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 12 * profile.fontScale,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: TextStyle(fontFamily: profile.fontFamily, fontSize: 12 * profile.fontScale),
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 18 * profile.fontScale,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        contentTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 14 * profile.fontScale,
          color: AppColors.textPrimary,
        ),
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF253341),
        contentTextStyle: TextStyle(fontFamily: profile.fontFamily, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: focus,
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(fontFamily: profile.fontFamily, fontWeight: FontWeight.bold),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: focus,
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(fontFamily: profile.fontFamily, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(profile.buttonRadius.toDouble()),
          ),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fill,
        foregroundColor: ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Chip
      chipTheme: RetailDesign.chips(Colors.white, focus, profile.fontFamily, profile.fontScale, profile.buttonRadius.toDouble()),
      segmentedButtonTheme: RetailDesign.segments(Colors.white, focus),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color.alphaBlend(focus.withValues(alpha: .14), Colors.white),
        selectedIconTheme: IconThemeData(color: RetailDesign.readableOn(focus, Color.alphaBlend(focus.withValues(alpha: .14), Colors.white))),
        unselectedIconTheme: const IconThemeData(color: AppColors.textPrimary),
        selectedLabelTextStyle: TextStyle(color: focus, fontWeight: FontWeight.bold),
        unselectedLabelTextStyle: const TextStyle(color: AppColors.textPrimary),
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        titleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 14 * profile.fontScale,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        subtitleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 12 * profile.fontScale,
          color: AppColors.textSecondary,
        ),
      ),

      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(profile.primary.withValues(alpha: 0.10)),
        headingTextStyle: TextStyle(fontFamily: profile.fontFamily, fontWeight: FontWeight.w700),
        dataTextStyle: TextStyle(fontFamily: profile.fontFamily),
        horizontalMargin: 16, columnSpacing: 20,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color.alphaBlend(focus.withValues(alpha: .14), Colors.white),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? RetailDesign.readableOn(focus, Color.alphaBlend(focus.withValues(alpha: .14), Colors.white)) : AppColors.textPrimary)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(color: states.contains(WidgetState.selected) ? focus : AppColors.textPrimary, fontFamily: profile.fontFamily, fontSize: 12 * profile.fontScale, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500)),
      ),
      // Divider
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0E0E0),
        thickness: 1,
      ),
    );
  }

  // ===== Dark Theme =====
  static ThemeData buildDarkTheme(StoreProfile profile) {
    final fill = profile.adaptiveContrast ? profile.brandPrimary : profile.primary;
    final ink = RetailDesign.inkOn(fill);
    final focus = RetailDesign.readableOn(profile.primary, const Color(0xFF1E1E1E));
    return ThemeData(
      useMaterial3: true,
      fontFamily: profile.fontFamily,

      // ✅ خط Cairo لجميع النصوص
      textTheme: RetailDesign.scaleTheme(ThemeData.dark().textTheme, profile.fontScale, profile.fontFamily),
      primaryTextTheme: RetailDesign.scaleTheme(ThemeData.dark().primaryTextTheme, profile.fontScale, profile.fontFamily),

      colorScheme: ColorScheme.dark(
        primary: profile.primary,
        secondary: profile.secondary,
        onSecondary: RetailDesign.inkOn(profile.secondary),
        tertiary: profile.accent,
        onTertiary: RetailDesign.inkOn(profile.accent),
        onPrimary: Colors.white,
        surface: const Color(0xFF1E1E1E),
        onSurface: Colors.white,
        error: const Color(0xFFEF5350),
      ),
      scaffoldBackgroundColor: profile.background(true),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 18 * profile.fontScale,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      // ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: fill,
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(profile.buttonRadius.toDouble()),
          ),
          textStyle: TextStyle(fontFamily: profile.fontFamily,
            fontSize: 16 * profile.fontScale,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:fill,foregroundColor:ink,minimumSize:const Size(48,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(profile.buttonRadius.toDouble())))),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2A2A2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: focus, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(fontFamily: profile.fontFamily, color: Colors.white70),
        hintStyle: TextStyle(fontFamily: profile.fontFamily, color: RetailDesign.readableOn(Colors.grey, const Color(0xFF2A2A2A))),
      ),

      // Card
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(profile.cardRadius.toDouble()),
          side: BorderSide(color: focus.withValues(alpha: .18)),
        ),
        color: const Color(0xFF1E1E1E),
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        selectedItemColor: focus,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 12 * profile.fontScale,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: TextStyle(fontFamily: profile.fontFamily, fontSize: 12 * profile.fontScale),
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        titleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 18 * profile.fontScale,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        contentTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 14 * profile.fontScale,
          color: Colors.white70,
        ),
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF253341),
        contentTextStyle: TextStyle(fontFamily: profile.fontFamily, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: focus,
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(fontFamily: profile.fontFamily, fontWeight: FontWeight.bold),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: focus,
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(fontFamily: profile.fontFamily, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(profile.buttonRadius.toDouble()),
          ),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fill,
        foregroundColor: ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Chip
      chipTheme: RetailDesign.chips(const Color(0xFF1E1E1E), focus, profile.fontFamily, profile.fontScale, profile.buttonRadius.toDouble()),
      segmentedButtonTheme: RetailDesign.segments(const Color(0xFF1E1E1E), focus),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        indicatorColor: Color.alphaBlend(focus.withValues(alpha: .14), const Color(0xFF1E1E1E)),
        selectedIconTheme: IconThemeData(color: RetailDesign.readableOn(focus, Color.alphaBlend(focus.withValues(alpha: .14), const Color(0xFF1E1E1E)))),
        unselectedIconTheme: const IconThemeData(color: Colors.white),
        selectedLabelTextStyle: TextStyle(color: focus, fontWeight: FontWeight.bold),
        unselectedLabelTextStyle: const TextStyle(color: Colors.white),
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        titleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 14 * profile.fontScale,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        subtitleTextStyle: TextStyle(fontFamily: profile.fontFamily,
          fontSize: 12 * profile.fontScale,
          color: Colors.white70,
        ),
      ),

      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(profile.primary.withValues(alpha: 0.10)),
        headingTextStyle: TextStyle(fontFamily: profile.fontFamily, fontWeight: FontWeight.w700),
        dataTextStyle: TextStyle(fontFamily: profile.fontFamily),
        horizontalMargin: 16, columnSpacing: 20,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        indicatorColor: Color.alphaBlend(focus.withValues(alpha: .14), const Color(0xFF1E1E1E)),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? RetailDesign.readableOn(focus, Color.alphaBlend(focus.withValues(alpha: .14), const Color(0xFF1E1E1E))) : Colors.white)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(color: states.contains(WidgetState.selected) ? focus : Colors.white, fontFamily: profile.fontFamily, fontSize: 12 * profile.fontScale, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500)),
      ),
      // Divider
      dividerTheme: const DividerThemeData(
        color: Color(0xFF3A3A3A),
        thickness: 1,
      ),
    );
  }
}
