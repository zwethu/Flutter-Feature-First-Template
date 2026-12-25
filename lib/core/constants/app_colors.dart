import 'package:flutter/material.dart';

/// All colors. On screens, use the methods with `context`,
/// for example `AppColors.background(context)`.
/// They pick light or dark by themselves.
abstract final class AppColors {
  // Light. Only AppTheme should use these.
  static const Color lightBackground = Color(0xFFFCFAF4);
  static const Color lightText = Color(0xFF2B2521);
  static const Color lightSecondary = Color(0xFF7B5E49);
  static const Color lightActive = Color(0xFF8A5A00);
  static const Color lightHover = Color(0xFF6E4700);
  static const Color lightFocus = Color(0xFFFFE2B8);
  static const Color lightPressed = Color(0xFF4D3200);
  static const Color lightInactive = Color(0xFFCABFB4);
  static const Color lightSuccess = Color(0xFF577B4D);
  static const Color lightWarning = Color(0xFFB97A1C);
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightLightGray = Color(0xFFE7DDD1);
  static const Color lightMediumGray = Color(0xFF7D7368);

  // Dark. Only AppTheme should use these.
  static const Color darkBackground = Color(0xFF121110);
  static const Color darkText = Color(0xFFEAE3DB);
  static const Color darkSecondary = Color(0xFFE3C7B1);
  static const Color darkActive = Color(0xFFF0C164);
  static const Color darkHover = Color(0xFFE3B252);
  static const Color darkFocus = Color(0xFF5D4635);
  static const Color darkPressed = Color(0xFF2A2622);
  static const Color darkInactive = Color(0xFFAFA397);
  static const Color darkSuccess = Color(0xFF8FBF7F);
  static const Color darkWarning = Color(0xFFD9A959);
  static const Color darkError = Color(0xFFF2B8B5);
  static const Color darkLightGray = Color(0xFF4F463C);
  static const Color darkMediumGray = Color(0xFFAFA397);

  static Color background(BuildContext context) =>
      _pick(context, lightBackground, darkBackground);

  static Color text(BuildContext context) =>
      _pick(context, lightText, darkText);

  static Color secondary(BuildContext context) =>
      _pick(context, lightSecondary, darkSecondary);

  static Color active(BuildContext context) =>
      _pick(context, lightActive, darkActive);

  static Color hover(BuildContext context) =>
      _pick(context, lightHover, darkHover);

  static Color focus(BuildContext context) =>
      _pick(context, lightFocus, darkFocus);

  static Color pressed(BuildContext context) =>
      _pick(context, lightPressed, darkPressed);

  static Color inactive(BuildContext context) =>
      _pick(context, lightInactive, darkInactive);

  static Color success(BuildContext context) =>
      _pick(context, lightSuccess, darkSuccess);

  static Color warning(BuildContext context) =>
      _pick(context, lightWarning, darkWarning);

  static Color error(BuildContext context) =>
      _pick(context, lightError, darkError);

  static Color lightGray(BuildContext context) =>
      _pick(context, lightLightGray, darkLightGray);

  static Color mediumGray(BuildContext context) =>
      _pick(context, lightMediumGray, darkMediumGray);

  static Color _pick(BuildContext context, Color light, Color dark) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
