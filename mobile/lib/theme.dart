// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Цвета и общие стили оформления приложения.
abstract final class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const accent = Color(0xFF7C3AED);
  static const background = Color(0xFFF5F6FF);
  static const ink = Color(0xFF1E1B4B);
  static const muted = Color(0xFF5B5F8F);
  static const border = Color(0xFFDADCFA);
  static const soft = Color(0xFFEEF0FF);
  static const success = Color(0xFF0F766E);
  static const successSoft = Color(0xFFE0F5F2);
  static const danger = Color(0xFFB91C1C);
  static const dangerSoft = Color(0xFFFDECEC);
}

/// Белая карточка с мягкой тенью.
BoxDecoration appCardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x144F46E5),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    );

/// Оформление текстовых полей: заливка и скруглённые углы.
InputDecoration appInput(String label, IconData icon) {
  final shape = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 20),
    filled: true,
    fillColor: AppColors.soft,
    border: shape,
    enabledBorder: shape,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );
}

ButtonStyle appFilledStyle() => FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

ButtonStyle appOutlinedStyle() => OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
