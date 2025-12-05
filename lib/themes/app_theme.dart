import 'package:flutter/material.dart';

// 🎨 TEMA K-COLLECT V3 - CORES VIBRANTES COM MELHOR CONTRASTE
class KCollectTheme {
  // Cores principais da paleta (MAIS VIBRANTES!)
  static const Color amarelinho = Color(0xFFFFF176); // Amarelo mais forte!
  static const Color rosaClaro = Color(0xFFF8BBD0);  // Rosa mais saturado
  static const Color rosa = Color(0xFFFF4081);       // Rosa SUPER vibrante (pink accent)
  
  // Cores complementares
  static const Color roxo = Color(0xFFCE93D8);       // Roxo mais forte
  static const Color azulClaro = Color(0xFF90CAF9);  // Azul mais saturado
  static const Color laranja = Color(0xFFFFB74D);    // Laranja vibrante
  
  // Cores neutras - ✅ MELHORADAS PARA CONTRASTE
  static const Color branco = Color(0xFFFFFBF5);     // Branco cremoso
  static const Color cinzaClaro = Color(0xFFF5F5F5); // Cinza clarinho
  static const Color cinza = Color(0xFF757575);      // ✅ Cinza mais escuro para contraste
  static const Color cinzaEscuro = Color(0xFF424242); // ✅ Novo: cinza bem escuro
  static const Color preto = Color(0xFF2C2C2C);      // Preto suave
  
  // Tema claro (principal)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // Esquema de cores
      colorScheme: ColorScheme.light(
        primary: rosa,                    // Rosa VIBRANTE
        primaryContainer: rosaClaro,      // Rosa saturado
        secondary: amarelinho,            // Amarelo FORTE
        secondaryContainer: Color(0xFFFFF9C4), // Amarelo clarinho
        tertiary: roxo,                   // Roxo
        tertiaryContainer: azulClaro,     // Azul
        surface: branco,                  // Fundo
        surfaceContainerHighest: cinzaClaro,
        onPrimary: Colors.white,          // Texto em cima do rosa
        onSecondary: preto,               // Texto em cima do amarelo
        onSurface: preto,                 // Texto geral
        error: const Color(0xFFFF1744),   // Vermelho erro vibrante
      ),
      
      // AppBar - MAIS COLORIDO
      appBarTheme: AppBarTheme(
        backgroundColor: rosaClaro,        // Rosa saturado
        foregroundColor: preto,
        elevation: 2,                      // Sombra!
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: preto,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      
      // Cards - COM COR!
      cardTheme: CardThemeData(
        color: branco,
        elevation: 3,                      // Mais sombra
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        shadowColor: Color.fromRGBO(255, 64, 129, 0.3), // Sombra rosa forte
      ),
      
      // FloatingActionButton - AMARELO!
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: amarelinho,       // AMARELO aqui!
        foregroundColor: preto,            // Ícone preto
        elevation: 6,                      // Mais sombra
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Botões - ROSA VIBRANTE
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: rosa,            // Rosa vibrante
          foregroundColor: Colors.white,
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: rosa,
          side: BorderSide(color: rosa, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: rosa,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      
      // Input - AMARELINHO DE FUNDO!
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFFFF9C4),     // Amarelo clarinho!
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: amarelinho, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: rosa, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF1744), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        // ✅ MELHORADO: Texto mais escuro para contraste
        hintStyle: TextStyle(color: cinza),
        labelStyle: TextStyle(color: cinzaEscuro),
      ),
      
      // Chips - AMARELO E ROSA
      chipTheme: ChipThemeData(
        backgroundColor: Color(0xFFFFF9C4), // Amarelo clarinho
        selectedColor: amarelinho,           // Amarelo forte!
        disabledColor: cinzaClaro,
        labelStyle: const TextStyle(color: preto, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: preto, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      
      // NavigationBar (bottom) - COLORIDO COM MELHOR CONTRASTE
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: branco,
        indicatorColor: amarelinho,        // Indicador AMARELO!
        elevation: 8,                      // Sombra
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: preto,
            );
          }
          // ✅ MELHORADO: Cinza mais escuro para não sumir
          return const TextStyle(
            fontSize: 12,
            color: cinzaEscuro,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: preto, size: 28);
          }
          // ✅ MELHORADO: Cinza mais escuro para não sumir
          return const IconThemeData(color: cinzaEscuro, size: 24);
        }),
      ),
      
      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: preto,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: branco,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 8,
        // ✅ MELHORADO: Texto com melhor contraste
        titleTextStyle: const TextStyle(
          color: preto,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: TextStyle(
          color: Colors.black87,
          fontSize: 16,
        ),
      ),
      
      // Divider
      dividerTheme: DividerThemeData(
        color: Color.fromRGBO(248, 187, 208, 0.5),
        thickness: 1,
      ),
      
      // Progress Indicators - AMARELO!
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: amarelinho,                 // Amarelo!
        linearTrackColor: Color(0xFFFFF9C4),
        circularTrackColor: Color(0xFFFFF9C4),
      ),
      
      // ListTile - ✅ MELHORADO
      listTileTheme: ListTileThemeData(
        tileColor: branco,
        selectedTileColor: Color(0xFFFFF9C4), // Amarelo clarinho
        selectedColor: preto,
        iconColor: rosa,
        textColor: Colors.black87,
        subtitleTextStyle: TextStyle(
          color: Colors.black54,
          fontSize: 14,
        ),
      ),
      
      // Switch - AMARELO
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return amarelinho;
          }
          return cinza;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Color(0xFFFFF9C4);
          }
          return cinzaClaro;
        }),
      ),
      
      // Checkbox - ROSA
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return rosa;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),
      
      // Radio - ROSA
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return rosa;
          }
          return cinza;
        }),
      ),
    );
  }
  
  // 🌙 TEMA ESCURO (DARK MODE) - ✅ MELHORADO
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // Esquema de cores escuras - ✅ MÁXIMO CONTRASTE
      colorScheme: ColorScheme.dark(
        primary: rosa,                    // Rosa VIBRANTE
        primaryContainer: Color(0xFF880E4F), // Rosa escuro
        secondary: amarelinho,            // Amarelo FORTE
        secondaryContainer: Color(0xFFF57F17), // Amarelo escuro
        tertiary: roxo,                   // Roxo
        tertiaryContainer: Color(0xFF4A148C), // Roxo escuro
        surface: Color(0xFF121212),       // ✅ Fundo MAIS escuro
        surfaceContainerHighest: Color(0xFF1E1E1E), // ✅ Cinza escuro
        onPrimary: Colors.white,          // Texto em cima do rosa
        onSecondary: Colors.black,        // Texto em cima do amarelo
        onSurface: Colors.white,          // ✅ Texto geral BRANCO
        error: const Color(0xFFFF1744),   // Vermelho erro vibrante
      ),
      
      // AppBar - ESCURO COM CONTRASTE MÁXIMO
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF121212), // ✅ Preto mais escuro
        foregroundColor: Colors.white,       // ✅ Branco puro
        elevation: 2,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,               // ✅ Branco puro
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      
      // Cards - ESCUROS COM MELHOR CONTRASTE
      cardTheme: CardThemeData(
        color: Color(0xFF1E1E1E),         // ✅ Cinza escuro mais visível
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        shadowColor: Color.fromRGBO(255, 64, 129, 0.3),
      ),
      
      // FloatingActionButton - AMARELO!
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: amarelinho,
        foregroundColor: Colors.black,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Botões - ROSA VIBRANTE
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: rosa,
          foregroundColor: Colors.white,
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: rosa,
          side: BorderSide(color: rosa, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: rosa,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      
      // Input - ESCURO COM AMARELO
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF3C3C3C),     // Cinza escuro
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: amarelinho, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: rosa, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF1744), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        // ✅ MELHORADO: Texto mais claro para contraste no modo escuro
        hintStyle: TextStyle(color: Colors.white60),
        labelStyle: TextStyle(color: Colors.white70),
      ),
      
      // Chips - ESCUROS
      chipTheme: ChipThemeData(
        backgroundColor: Color(0xFF3C3C3C),
        selectedColor: amarelinho,
        disabledColor: Color(0xFF2C2C2C),
        labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      
      // NavigationBar - ESCURO COM MÁXIMO CONTRASTE
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Color(0xFF121212),  // ✅ Preto mais escuro
        indicatorColor: amarelinho,
        elevation: 8,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            );
          }
          // ✅ MELHORADO: Branco mais visível
          return const TextStyle(
            fontSize: 12,
            color: Colors.white,              // ✅ Branco puro!
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Colors.black, size: 28);
          }
          // ✅ MELHORADO: Branco mais visível
          return const IconThemeData(color: Colors.white, size: 24); // ✅ Branco puro!
        }),
      ),
      
      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Color(0xFF2C2C2C),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Dialog - ✅ MELHORADO
      dialogTheme: DialogThemeData(
        backgroundColor: Color(0xFF2C2C2C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 8,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(
          color: Colors.white70,
          fontSize: 16,
        ),
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: Color(0xFF3C3C3C),
        thickness: 1,
      ),
      
      // Progress Indicators - AMARELO!
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: amarelinho,
        linearTrackColor: Color(0xFF3C3C3C),
        circularTrackColor: Color(0xFF3C3C3C),
      ),
      
      // ListTile - ✅ MELHORADO COM MÁXIMO CONTRASTE
      listTileTheme: ListTileThemeData(
        tileColor: Color(0xFF1E1E1E),     // ✅ Cinza escuro
        selectedTileColor: Color(0xFF2C2C2C), // ✅ Cinza mais claro quando selecionado
        selectedColor: Colors.white,
        iconColor: rosa,
        textColor: Colors.white,          // ✅ Texto branco
        titleTextStyle: const TextStyle(
          color: Colors.white,            // ✅ Título branco
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: const TextStyle(
          color: Colors.white70,          // ✅ Subtítulo branco translúcido
          fontSize: 14,
        ),
      ),
      
      // Switch - AMARELO
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return amarelinho;
          }
          return Color(0xFF757575);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Color(0xFFF57F17);
          }
          return Color(0xFF424242);
        }),
      ),
      
      // Checkbox - ROSA
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return rosa;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),
      
      // Radio - ROSA
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return rosa;
          }
          return Color(0xFF757575);
        }),
      ),
    );
  }
}