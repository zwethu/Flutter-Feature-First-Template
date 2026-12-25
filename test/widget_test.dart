import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_feature_first_template/core/constants/app_colors.dart';
import 'package:flutter_feature_first_template/core/constants/app_theme.dart';
import 'package:flutter_feature_first_template/core/setup/app_settings.dart';
import 'package:flutter_feature_first_template/core/storage/local_storage.dart';
import 'package:flutter_feature_first_template/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

void main() {
  setUp(() async {
    final box = await Hive.openBox<dynamic>('test', bytes: Uint8List(0));
    GetIt.instance.registerSingleton(AppSettings(LocalStorage(box)));
  });
  tearDown(() async {
    await GetIt.instance.reset();
    await Hive.close();
  });

  testWidgets('app starts, and the theme button works', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(find.text('It works'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('It works'));
    expect(AppColors.background(context), AppColors.darkBackground);
  });

  testWidgets('AppColors follows dark mode', (tester) async {
    late Color color;
    await tester.pumpWidget(
      Theme(
        data: AppTheme.dark,
        child: Builder(
          builder: (context) {
            color = AppColors.background(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(color, AppColors.darkBackground);
  });
}
