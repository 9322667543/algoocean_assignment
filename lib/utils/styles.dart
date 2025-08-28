import 'package:flutter/material.dart';

class Styles {
  static const Color lightBg = Color(0xFFF4F7FF);
  static const Color darkBg = Color(0xFF071021);

  static final TextTheme textTheme = TextTheme(
    headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF071021)),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0B1B2D)),
    bodyMedium: TextStyle(fontSize: 14, color: Colors.black87),
  );

  static final TextTheme textThemeDark = TextTheme(
    headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white70),
    bodyMedium: TextStyle(fontSize: 14, color: Colors.white70),
  );
}
