import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:happy_bee/theme/app_theme.dart';

void main() {
  test('la paleta coincide con los colores corporativos', () {
    expect(AppColors.brandYellow, const Color(0xFFFEEF2F));
    expect(AppColors.primaryBlue, const Color(0xFF2773BA));
    expect(AppColors.mediumBlue, const Color(0xFF72A4D2));
    expect(AppColors.softBlue, const Color(0xFF98BBDE));
    expect(AppColors.clearBlue, const Color(0xFFCFE3F6));
    expect(AppColors.veryLightBlue, const Color(0xFFE1EEF9));
    expect(AppColors.almostWhiteBlue, const Color(0xFFEEF5FC));
    expect(AppColors.creamSoft, const Color(0xFFFDFAD7));
    expect(AppColors.beeYellow, const Color(0xFFFCDA00));
    expect(AppColors.beeBlack, const Color(0xFF231F20));
    expect(AppColors.wingBlue, const Color(0xFFBAE4EF));
    expect(AppColors.wingDarkBlue, const Color(0xFF6F9FAF));
    expect(AppColors.wingTransparentBlue, const Color(0xFFEBF4F7));
  });

  test('el estilo de títulos usa Louis George Café Bold', () {
    final estilo = AppTextStyles.title();

    expect(estilo.fontFamily, 'LouisGeorgeCafe');
    expect(estilo.fontWeight, FontWeight.w700);
    expect(estilo.color, AppColors.primaryBlue);
  });
}
