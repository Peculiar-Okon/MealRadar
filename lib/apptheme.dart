import 'core.dart';

class AppTheme {
  // COLORS -------------------------------------------------------------

  // Light Mode
  static const Color lightBackground = Color(0xFFFAF0CA);
  static const Color lightText = Color(0xFF0D3B66);
  static const Color primary = Color(0xFFF95738);     // Tomato
  static const Color secondary = Color(0xFFF4D35E);   // Royal Gold

  // Food Tags (Light)
  static const Color carbs = Color(0xFFF4D35E);
  static const Color proteins = Color(0xFFEE964B);
  static const Color stews = Color(0xFFF95738);
  static const Color fruits = Color(0xFFFAF0CA);
  static const Color pastries = Color(0xFFF4D35E);

  // Dark Mode
  static const Color darkBackground = Color(0xFF0D3B66);
  static const Color darkText = Color(0xFFFAF0CA);

  // Food Tags (Dark)
  static const Color carbsDark = Color(0xFFF4D35E);
  static const Color proteinsDark = Color(0xFFEE964B);
  static const Color stewsDark = Color(0xFFF95738);
  static const Color fruitsDark = Color(0xFFFAF0CA);
  static const Color pastriesDark = Color(0xFFF4D35E);

  // LIGHT THEME --------------------------------------------------------

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBackground,

    colorScheme: const ColorScheme.light(
      primary: primary,
      secondary: secondary,
      surface: lightBackground,
      onSurface: lightText,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
    ),

    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: lightText),
      bodyLarge: TextStyle(color: lightText, fontSize: 18),
      titleLarge: TextStyle(color: lightText, fontWeight: FontWeight.bold),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
      ),
    ),
  );

  // DARK THEME ---------------------------------------------------------

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,

    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: darkBackground,
      onSurface: darkText,
      onPrimary: darkBackground,
      onSecondary: darkBackground,
    ),

    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: darkText),
      bodyLarge: TextStyle(color: darkText, fontSize: 18),
      titleLarge: TextStyle(color: darkText, fontWeight: FontWeight.bold),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: darkBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: secondary,
      ),
    ),
  );
}

