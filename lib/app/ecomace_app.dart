import 'package:ecomace_app/providers/theme_provider.dart';
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:ecomace_app/view/splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class EcomaceApp extends StatelessWidget {
  const EcomaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en', 'US')],
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF21182D) : Colors.white;
    final scaffold = isDark ? const Color(0xFF17111F) : const Color(0xFFF8F7FC);
    final primaryText = isDark
        ? const Color(0xFFF4EFFB)
        : const Color(0xFF1F1235);
    final mutedText = isDark
        ? const Color(0xFFB7AFC7)
        : const Color(0xFF8A80A3);
    final field = isDark ? const Color(0xFF2A2038) : const Color(0xFFF7F5FB);
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AuthTheme.accent,
          brightness: brightness,
        ).copyWith(
          primary: AuthTheme.accent,
          onPrimary: Colors.white,
          surface: surface,
          onSurface: primaryText,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: colorScheme,
      canvasColor: scaffold,
      cardColor: surface,
      dividerColor: isDark ? const Color(0xFF3A3048) : const Color(0xFFEDEBF5),
      splashColor: AuthTheme.accent.withValues(alpha: 0.12),
      highlightColor: AuthTheme.accent.withValues(alpha: 0.07),
      hoverColor: AuthTheme.accent.withValues(alpha: 0.05),
      focusColor: AuthTheme.accent.withValues(alpha: 0.10),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AuthTheme.accent,
        selectionColor: AuthTheme.accent.withValues(alpha: 0.24),
        selectionHandleColor: AuthTheme.accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        hintStyle: TextStyle(color: mutedText),
        labelStyle: TextStyle(color: mutedText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF3A3048) : const Color(0xFFEDEBF5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AuthTheme.accent, width: 1.4),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: primaryText,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(color: mutedText, fontSize: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface,
        contentTextStyle: TextStyle(color: primaryText),
        actionTextColor: AuthTheme.accentLight,
        behavior: SnackBarBehavior.floating,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AuthTheme.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: field,
          disabledForegroundColor: mutedText,
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AuthTheme.accent),
      ),
      iconTheme: IconThemeData(color: primaryText),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: primaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      fontFamily: 'Poppins',
    );
  }
}
