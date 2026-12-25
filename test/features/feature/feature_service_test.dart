import 'package:flutter_feature_first_template/core/errors/app_exception.dart';
import 'package:flutter_feature_first_template/core/network/api_client.dart';
import 'package:flutter_feature_first_template/features/feature/models/feature_model.dart';
import 'package:flutter_feature_first_template/features/feature/services/feature_service_http_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final older = FeatureModel(id: 'a', title: 'A', createdAt: DateTime(2025));
  final newer = FeatureModel(id: 'b', title: 'B', createdAt: DateTime(2026));

  Matcher throwsType(AppErrorType type) =>
      throwsA(isA<AppException>().having((e) => e.type, 'type', type));

  group('http', () {
    test('getPage reads the list and sends the cursor', () async {
      final api = _FakeApi(answer: [newer.toJson()]);
      final models = await FeatureServiceHttpImpl(api)
          .getPage(limit: 20, after: older);
      expect(models.single.id, 'b');
      expect(api.calls, ['GET /features']);
      expect(api.lastQuery, {
        'limit': 20,
        'after': 'a',
        'afterCreatedAt': older.toJson()['createdAt'],
      });
    });

    test('a wrong JSON shape is a server error, not a crash', () async {
      final fails = throwsType(AppErrorType.server);
      final service = FeatureServiceHttpImpl(_FakeApi(answer: 'hello'));
      expect(service.getPage(limit: 20), fails);
      expect(service.getById('a'), fails);
    });

    test('save sends the model with its id', () async {
      final api = _FakeApi();
      await FeatureServiceHttpImpl(api).save(older);
      expect(api.calls, ['PUT /features/a']);
      expect(api.lastBody, older.toJson());
    });

    test('a strange id is safe in the path', () async {
      final api = _FakeApi(answer: older.toJson());
      await FeatureServiceHttpImpl(api).getById('a/b c');
      expect(api.calls, ['GET /features/a%2Fb%20c']);
    });

    test('save needs an id', () async {
      final api = _FakeApi();
      await expectLater(
        FeatureServiceHttpImpl(api).save(const FeatureModel(title: 'A')),
        throwsType(AppErrorType.badInput),
      );
      expect(api.calls, isEmpty);
    });

    test('delete hides only notFound', () async {
      await FeatureServiceHttpImpl(
        _FakeApi(error: AppErrorType.notFound),
      ).delete('a');
      expect(
        FeatureServiceHttpImpl(
          _FakeApi(error: AppErrorType.noInternet),
        ).delete('a'),
        throwsType(AppErrorType.noInternet),
      );
    });
  });
}

/// Saves the calls, and gives back one answer or one error.
class _FakeApi implements ApiClient {
  _FakeApi({this.answer, this.error});

  final Object? answer;
  final AppErrorType? error;
  final List<String> calls = [];
  Object? lastBody;
  Map<String, dynamic>? lastQuery;

  Future<dynamic> _call(String call, [Object? body]) async {
    calls.add(call);
    lastBody = body;
    final type = error;
    if (type != null) throw AppException(type);
    return answer;
  }

  @override
  Future<String?> Function()? get getToken => null;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    lastQuery = query;
    return _call('GET $path');
  }

  @override
  Future<dynamic> post(String path, {Object? body}) =>
      _call('POST $path', body);

  @override
  Future<dynamic> put(String path, {Object? body}) => _call('PUT $path', body);

  @override
  Future<dynamic> delete(String path) => _call('DELETE $path');
}
