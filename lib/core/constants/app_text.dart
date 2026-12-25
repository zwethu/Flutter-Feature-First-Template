import 'package:flutter/material.dart';

/// Text styles. They come from the theme, so they follow light and dark mode.
abstract final class AppText {
  static TextStyle headline(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium!;

  static TextStyle title(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!;

  static TextStyle body(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge!;

  static TextStyle label(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!;
}
