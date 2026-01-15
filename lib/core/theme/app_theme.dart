import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.green, // Assuming a nature/agri theme
    visualDensity: VisualDensity.adaptivePlatformDensity,
    // Add more theme customizations as needed
  );

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    primaryColor: Colors.green,
    // Customize dark theme
  );
}