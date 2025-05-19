import 'package:flutter/material.dart';

const borderRadius = 24.0;
const borderWidth = 2.0;
const padding = 16.0;

class MyTheme {
  // static Color primaryColor = const Color.fromARGB(255, 80, 200, 120);
  // static Color secondaryColor = const Color.fromARGB(255, 255, 255, 255);

  // static InputDecorationTheme myInputDecoration(Color color) {
  //   return InputDecorationTheme(
  //     // padding
  //     contentPadding: const EdgeInsets.all(padding),
  //     isDense: false,
  //     floatingLabelBehavior: FloatingLabelBehavior.auto,
  //     // borders
  //     enabledBorder: buildBorder(Colors.grey[600]!),
  //     disabledBorder: buildBorder(Colors.grey[300]!),
  //     focusedBorder: buildBorder(const Color(0xFF99abff)),
  //     errorBorder: buildBorder(Colors.red),
  //   );
  // }

  // static OutlineInputBorder buildBorder(Color color, {bool isNote = false}) {
  //   return OutlineInputBorder(
  //     borderRadius: const BorderRadius.all(
  //       Radius.circular(borderRadius),
  //     ),
  //     borderSide: BorderSide(
  //       color: color,
  //       width: (isNote) ? borderWidth * 2 : borderWidth,
  //     ),
  //   );
  // }

  // static ElevatedButtonThemeData myElevatedButtonTheme() {
  //   return ElevatedButtonThemeData(
  //     style: ElevatedButton.styleFrom(
  //       shape: const StadiumBorder(),
  //     ),
  //   );
  // }

  // static TextStyle myTextStyle() {
  //   return TextStyle(
  //     fontWeight: FontWeight.w600,
  //     fontSize: 16,
  //     color: Colors.grey[600],
  //   );
  // }

  // static ListTileThemeData myListTileTheme() {
  //   return ListTileThemeData(
  //     tileColor: primaryColor,
  //   );
  // }
}

// Light Theme
Color lightThemeSurface = Colors.grey.shade400;
Color lightThemePrimary = Colors.grey.shade300;
Color lightThemeSecondary = Colors.grey.shade200;

ThemeData myLightTheme = ThemeData(
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    surface: lightThemeSurface,
    primary: lightThemePrimary,
    secondary: lightThemeSecondary,
  ),
  inputDecorationTheme: inputDecorationTheme,
  cardTheme: cardTheme,
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    foregroundColor: Colors.black,
  ),
  shadowColor: Colors.grey.withValues(alpha: 0.9),
);

// Dark Theme
Color darkThemeSurface = Colors.grey.shade900;
Color darkThemePrimary = Colors.grey.shade800;
Color darkThemeSecondary = Colors.grey.shade700;

ThemeData myDarkTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    surface: darkThemeSurface,
    primary: darkThemePrimary,
    secondary: darkThemeSecondary,
  ),
  inputDecorationTheme: inputDecorationTheme,
  cardTheme: cardTheme,
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    foregroundColor: Colors.white,
  ),
  shadowColor: Colors.grey.withValues(alpha: 0.1),
);

// Decorations
InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
  // padding
  contentPadding: const EdgeInsets.all(padding),
  isDense: false,
  floatingLabelBehavior: FloatingLabelBehavior.auto,
  // borders
  errorBorder: buildBorder(Colors.red),
);

CardTheme cardTheme = CardTheme(
  elevation: 6,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16.0),
  ),
);

OutlineInputBorder buildBorder(Color color, {bool isNote = false}) {
  return OutlineInputBorder(
    borderRadius: const BorderRadius.all(
      Radius.circular(borderRadius),
    ),
    borderSide: BorderSide(
      color: color,
      width: (isNote) ? borderWidth * 2 : borderWidth,
    ),
  );
}
