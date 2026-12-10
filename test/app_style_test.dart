import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spentree/core/app_style.dart';

void main() {
  group('investment transaction card colors', () {
    tearDown(() {
      themeNotifier.value = ThemeMode.system;
    });

    test('uses the requested green background and primary icon tile', () {
      themeNotifier.value = ThemeMode.light;

      expect(
        AppColors.transactionCardBackground('Investments'),
        const Color(0xFFB8F0C9),
      );
      expect(
        AppColors.transactionCardIconBackground('Investments'),
        AppColors.primaryGreen,
      );

      themeNotifier.value = ThemeMode.dark;
      expect(
        AppColors.transactionCardBackground('Investments'),
        const Color(0xFFB8F0C9),
      );
      expect(
        AppColors.transactionCardIconBackground('Investments'),
        AppColors.primaryGreen,
      );
    });

    test('uses white icons in light mode and black icons in dark mode', () {
      themeNotifier.value = ThemeMode.light;
      expect(
        AppColors.transactionCardIconColor('Investments'),
        const Color(0xFFFFFFFF),
      );
      expect(AppColors.colblack, const Color(0xFF000000));

      themeNotifier.value = ThemeMode.dark;
      expect(
        AppColors.transactionCardIconColor('Investments'),
        const Color(0xFF000000),
      );
      expect(AppColors.colblack, const Color(0xFFFFFFFF));
    });
  });
}
