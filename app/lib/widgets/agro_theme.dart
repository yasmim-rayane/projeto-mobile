import 'package:material_ui/material_ui.dart';

import '../models/registro_campo.dart';
import '../models/talhao.dart';

class AgroTheme {
  // Paleta oficial extraída da logo AgroCampo
  static const Color primaryGreen = Color(0xFF388E3C);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color secondaryBlue = Color(0xFF4DA3FF);
  static const Color deepBlue = Color(0xFF1565C0);

  // Superfícies Claro
  static const Color lightBackground = Color(0xFFF4F9F4);
  static const Color lightSurface = Colors.white;

  // Superfícies Escuro
  static const Color darkBackground = Color(0xFF101712);
  static const Color darkSurface = Color(0xFF19241C);

  /// Controlador global do tema (Claro / Escuro)
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);

  /// Cores de situação dos talhões
  static Color corSituacao(SituacaoTalhao situacao) {
    switch (situacao) {
      case SituacaoTalhao.saudavel:
        return const Color(0xFF2E7D32);
      case SituacaoTalhao.atencao:
        return const Color(0xFFEF6C00);
      case SituacaoTalhao.critico:
        return const Color(0xFFC62828);
      case SituacaoTalhao.colhido:
        return deepBlue;
    }
  }

  /// Cores de severidade dos alertas
  static Color corSeveridade(Severidade severidade) {
    switch (severidade.apiValue) {
      case 'baixa':
      case 'info':
        return deepBlue;
      case 'media':
      case 'atencao':
        return const Color(0xFFEF6C00);
      default:
        return const Color(0xFFC62828);
    }
  }

  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: secondaryBlue,
        tertiary: darkGreen,
        surface: lightBackground,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
      ),
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: darkGreen,
        elevation: 0.5,
        iconTheme: IconThemeData(color: darkGreen),
        titleTextStyle: TextStyle(
          color: darkGreen,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE0ECE0), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD2E2D2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD2E2D2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: deepBlue,
          side: const BorderSide(color: secondaryBlue, width: 1.4),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        selectedColor: const Color(0xFFDCEEDC),
        checkmarkColor: darkGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurface,
        indicatorColor: const Color(0xFFDCEEDC),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: darkGreen);
          }
          return const IconThemeData(color: Color(0xFF607360));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            );
          }
          return const TextStyle(color: Color(0xFF607360), fontSize: 12);
        }),
      ),
    );
  }

  static ThemeData buildDarkTheme() {
    const darkGreenAccent = Color(0xFF66BB6A);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: darkGreenAccent,
        secondary: secondaryBlue,
        tertiary: Color(0xFF81C784),
        surface: darkBackground,
        onPrimary: Color(0xFF0E1F12),
        onSecondary: Color(0xFF0A1929),
      ),
      scaffoldBackgroundColor: darkBackground,
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: Color(0xFFF1F8F2)),
        displayMedium: TextStyle(color: Color(0xFFF1F8F2)),
        displaySmall: TextStyle(color: Color(0xFFF1F8F2)),
        headlineLarge: TextStyle(color: Color(0xFFF1F8F2)),
        headlineMedium: TextStyle(color: Color(0xFFF1F8F2)),
        headlineSmall: TextStyle(color: Color(0xFFF1F8F2)),
        titleLarge: TextStyle(color: Color(0xFFF1F8F2)),
        titleMedium: TextStyle(color: Color(0xFFE8F5E9)),
        titleSmall: TextStyle(color: Color(0xFFD5E6D7)),
        bodyLarge: TextStyle(color: Color(0xFFE8F5E9)),
        bodyMedium: TextStyle(color: Color(0xFFDCE8DE)),
        bodySmall: TextStyle(color: Color(0xFFB4C6B7)),
        labelLarge: TextStyle(color: Color(0xFFF1F8F2)),
        labelMedium: TextStyle(color: Color(0xFFC5D6C8)),
        labelSmall: TextStyle(color: Color(0xFFA7BAA9)),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: Color(0xFFE8F5E9),
        subtitleTextStyle: TextStyle(color: Color(0xFFB4C6B7), fontSize: 13),
        iconColor: Color(0xFF81C784),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Color(0xFFE8F5E9),
        elevation: 0.5,
        iconTheme: IconThemeData(color: darkGreenAccent),
        titleTextStyle: TextStyle(
          color: Color(0xFFE8F5E9),
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF28382C), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF141E17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2D3F32)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2D3F32)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkGreenAccent, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: secondaryBlue,
          side: const BorderSide(color: secondaryBlue, width: 1.4),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: const Color(0xFF233829),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF66BB6A));
          }
          return const IconThemeData(color: Color(0xFF8FA394));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: Color(0xFF66BB6A),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            );
          }
          return const TextStyle(color: Color(0xFF8FA394), fontSize: 12);
        }),
      ),
    );
  }
}