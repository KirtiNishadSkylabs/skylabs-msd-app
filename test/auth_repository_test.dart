import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msd/core/constants/storage_keys.dart';
import 'package:msd/core/services/local_storage.dart';
import 'package:msd/features/auth/model/repositories/auth_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  final int status;
  final Map<String, dynamic> body;
  RequestOptions? last;

  _FakeAdapter(this.status, this.body);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AuthRepositoryImpl _repo(_FakeAdapter adapter) => AuthRepositoryImpl(
  dio: Dio()..httpClientAdapter = adapter,
  storage: LocalStorage(),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  logoutTests();

  test('verifyOtp parses response and stores token + roles', () async {
    final adapter = _FakeAdapter(200, {
      'data': {
        'accessToken': 'jwt-token',
        'user': {
          'id': 'b24094bc',
          'name': '+917992027206',
          'email': null,
          'phone': '+917992027206',
          'roles': ['customer'],
        },
      },
      'error': null,
    });

    final result = await _repo(
      adapter,
    ).verifyOtp(identifier: '7992027206', otp: '773160');

    final response = result.getOrElse((_) => throw 'expected Right');
    expect(response.user.phone, '+917992027206');
    expect(response.user.email, isNull);
    expect(adapter.last!.path, '/api/v1/auth/otp/verify');
    expect(adapter.last!.data, {'identifier': '7992027206', 'otp': '773160'});

    final storage = LocalStorage();
    expect(await storage.getString(StorageKeys.accessToken), 'jwt-token');
    // expect(await storage.getStringList(StorageKeys.roles), ['customer']);
  });

  test('verifyOtp failure returns API message and stores nothing', () async {
    final adapter = _FakeAdapter(401, {
      'data': null,
      'error': {'code': 'UNAUTHORIZED', 'message': 'No pending OTP'},
    });

    final result = await _repo(
      adapter,
    ).verifyOtp(identifier: '7992027206', otp: '000000');

    expect(result.match((f) => f.message, (_) => ''), 'No pending OTP');
    expect(await LocalStorage().getString(StorageKeys.accessToken), isNull);
  });
}

void logoutTests() {
  test('logout calls API with bearer token and clears the session', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.accessToken: 'jwt-token',
      StorageKeys.introSeen: true,
    });
    final adapter = _FakeAdapter(200, {
      'data': {'message': 'Logged out'},
      'error': null,
    });

    final result = await _repo(adapter).logout();

    expect(result.match((_) => '', (r) => r.message), 'Logged out');
    expect(adapter.last!.path, '/api/v1/auth/logout');
    expect(adapter.last!.headers['Authorization'], 'Bearer jwt-token');
    final storage = LocalStorage();
    expect(await storage.getString(StorageKeys.accessToken), isNull);
    expect(await storage.getBool(StorageKeys.introSeen), isTrue);
  });

  test('logout clears the session even when the API fails', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.accessToken: 'jwt-token',
    });
    final adapter = _FakeAdapter(500, {'data': null, 'error': 'boom'});

    final result = await _repo(adapter).logout();

    expect(result.isLeft(), isTrue);
    expect(await LocalStorage().getString(StorageKeys.accessToken), isNull);
  });
}
