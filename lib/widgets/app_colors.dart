import 'package:flutter/material.dart';

// Shared colors and input style for the log in and settings screens.
// They follow the current theme, so dark mode works automatically.
class AppColors {
  static const Color accent = Color(0xFFFF6F89);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color card(BuildContext context) => isDark(context)
      ? const Color(0xFF26222B)
      : const Color(0xFFFFD6DB);

  static Color field(BuildContext context) => isDark(context)
      ? const Color(0xFF312C37)
      : const Color(0xFFFFF1F3);

  static Color border(BuildContext context) => isDark(context)
      ? const Color(0xFF453F4D)
      : const Color(0xFFF4B6C0);

  static Color mainText(BuildContext context) => isDark(context)
      ? const Color(0xFFF2EDF3)
      : const Color(0xFF4A2F36);

  static Color subText(BuildContext context) => isDark(context)
      ? const Color(0xFFB9AEBB)
      : const Color(0xFF8A6A72);

  static InputDecoration inputDecoration(
    BuildContext context, {
    String? label,
    String? hint,
    Widget? suffixIcon,
  }) {
    final normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: border(context)),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: subText(context)),
      hintStyle: TextStyle(color: subText(context)),
      suffixIcon: suffixIcon,
      isDense: true,
      filled: true,
      fillColor: field(context),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      border: normalBorder,
      enabledBorder: normalBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
    );
  }
}