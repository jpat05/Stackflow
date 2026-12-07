import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _baseUrl = String.fromEnvironment(
  'ATRIUM_BASE_URL',
  defaultValue: 'http://localhost:8080',
);
const _integrationEnabled = bool.fromEnvironment(
  'ATRIUM_INTEGRATION_TESTS',
  defaultValue: false,
);

final _email = Platform.environment['ATRIUM_TEST_EMAIL'];
final _password = Platform.environment['ATRIUM_TEST_PASSWORD'];
final _hasCredentials =
    _email?.isNotEmpty == true && _password?.isNotEmpty == true;

void main() {
  test(
    'Atrium health endpoint returns an OK status',
    () async {
      final dio = Dio(BaseOptions(baseUrl: _baseUrl));
      addTearDown(dio.close);

      final response = await dio.get<Map<String, dynamic>>('/healthz');

      expect(response.statusCode, 200);
      expect(response.data?['status'], 'ok');
    },
    skip: _integrationEnabled
        ? false
        : 'Enable with --dart-define=ATRIUM_INTEGRATION_TESTS=true.',
  );

  test(
    'Atrium accepts login and serves authenticated read endpoints',
    () async {
      final dio = Dio(BaseOptions(baseUrl: _baseUrl));
      addTearDown(dio.close);

      final login = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': _email, 'password': _password},
      );
      final session = login.data!;
      expect(session['token_type'], 'Bearer');
      expect(session['token'], isA<String>());
      expect(session['user'], isA<Map<String, dynamic>>());

      final headers = {'Authorization': 'Bearer ${session['token']}'};
      final me = await dio.get<Map<String, dynamic>>(
        '/me',
        options: Options(headers: headers),
      );
      expect(me.data?['id'], session['user']['id']);

      final books = await dio.get<Map<String, dynamic>>(
        '/books',
        queryParameters: {'limit': 20, 'offset': 0},
        options: Options(headers: headers),
      );
      expect(books.data?['items'], isA<List<dynamic>>());

      final settings = await dio.get<Map<String, dynamic>>(
        '/settings',
        options: Options(headers: headers),
      );
      expect(settings.data, contains('loan_period_days'));

      final loans = await dio.get<Map<String, dynamic>>(
        '/loans',
        queryParameters: {'limit': 20, 'offset': 0},
        options: Options(headers: headers),
      );
      expect(loans.data?['items'], isA<List<dynamic>>());

      final role = (session['user'] as Map<String, dynamic>)['role'];
      if (role == 'librarian' || role == 'admin') {
        final members = await dio.get<Map<String, dynamic>>(
          '/members',
          queryParameters: {'limit': 20, 'offset': 0},
          options: Options(headers: headers),
        );
        expect(members.data?['items'], isA<List<dynamic>>());
      }

      final items = books.data!['items'] as List<dynamic>;
      if (items.isNotEmpty) {
        final bookId = (items.first as Map<String, dynamic>)['id'] as int;
        final book = await dio.get<Map<String, dynamic>>(
          '/books/$bookId',
          options: Options(headers: headers),
        );
        expect(book.data?['id'], bookId);

        final copies = await dio.get<Map<String, dynamic>>(
          '/books/$bookId/copies',
          queryParameters: {'limit': 20, 'offset': 0},
          options: Options(headers: headers),
        );
        expect(copies.data?['items'], isA<List<dynamic>>());
      }

      await dio.post<void>('/auth/logout', options: Options(headers: headers));
    },
    skip: !_integrationEnabled
        ? 'Enable with --dart-define=ATRIUM_INTEGRATION_TESTS=true.'
        : !_hasCredentials
        ? 'Set ATRIUM_TEST_EMAIL and ATRIUM_TEST_PASSWORD for protected endpoints.'
        : false,
  );
}
