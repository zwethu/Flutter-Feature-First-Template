import 'update_status.dart';

abstract interface class UpdateChecker {
  /// [UpdateStatus.none] when we cannot check, so the app always opens.
  Future<UpdateStatus> check();

  Future<void> openStore();
}
