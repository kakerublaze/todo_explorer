import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/exports.dart';

class AppTextStyles {
  AppTextStyles._();

  static final _base = GoogleFonts.poppins();

  // 🔥 Headings
  static final headingLarge = _base.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  static final headingMedium = _base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static final headingSmall = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: Colors.black,
  );

  // 📄 Body
  static final bodyLarge = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.black,
  );

  static final bodyMedium = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: Colors.black,
  );

  static final bodySmall = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: Colors.black,
  );

  // 🧾 Labels / Buttons
  static final labelLarge = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static final labelMedium = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.black,
  );
}
