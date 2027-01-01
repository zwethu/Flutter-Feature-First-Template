import 'package:flutter_feature_first_template/core/update/update_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  UpdateStatus status(String current) => UpdateStatus.from(
        current: current,
        minimum: '1.2.0',
        latest: '1.10.0',
      );

  test('older than the minimum must update', () {
    expect(status('1.1.9'), UpdateStatus.required);
  });

  test('older than the latest can update', () {
    expect(status('1.2.0'), UpdateStatus.optional);
    expect(status('1.9.0'), UpdateStatus.optional);
  });

  test('latest or newer is fine', () {
    expect(status('1.10'), UpdateStatus.none);
    expect(status('2.0.0+5'), UpdateStatus.none);
  });

  test('empty config never blocks the app', () {
    expect(
      UpdateStatus.from(current: '1.0.0', minimum: '', latest: ''),
      UpdateStatus.none,
    );
  });
}
