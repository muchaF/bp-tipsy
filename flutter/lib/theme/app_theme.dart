import 'package:flutter/material.dart';

/// Main accent color
final accentColor = Color(0xFFD9A459);

/// Theme configuration for the application
class AppTheme {
  /// Uses [ColorScheme.fromSeed] to automatically generate Material 3 
  /// color palette while ovverriding specific values
  static ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: Brightness.dark,
      primary: accentColor,
      surface: Color(0xff1b1b1b),
      surfaceContainer: Color(0xff212121),
      surfaceContainerHigh: Color(0xff212121)
    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
      ),
      displayMedium: TextStyle(
        fontSize: 24,
      ),    
      displaySmall: TextStyle(
        fontSize: 20,
      ), 
      headlineMedium: TextStyle(
        fontSize: 24,
        letterSpacing: 1.1,
        color: accentColor, // Using your seed color for labels
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        side: const BorderSide(
          color: Color(0xff2c2b25), // Using your primary gold
          width: 1.0,
        ),
        backgroundColor: Color(0xff212121),
      ),
    ),
  );

  /// Uses [ColorScheme.fromSeed] to automatically generate Material 3 
  /// color palette while ovverriding specific values
   static ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: Brightness.light,
      primary: accentColor,
      onSurface: Color.fromARGB(255, 64, 64, 64),
      surface: Color(0xffeaeaea),
      surfaceContainer: Color(0xfff2f2f2),
      surfaceContainerHigh: Color(0xfff2f2f2)

    ),

    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
      ),
      displayMedium: TextStyle(
        fontSize: 24,
      ),    
      displaySmall: TextStyle(
        fontSize: 20,
      ), 
      headlineMedium: TextStyle(
        fontSize: 24,
        letterSpacing: 1.1,
        color: accentColor, // Using your seed color for labels
      ),
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        side: const BorderSide(
          color: Color(0xffe8e4dc), // Using your primary gold
          width: 1.0,
        ),
        backgroundColor: Color(0xfff2f2f2),
      ),
    ),
  );
}
