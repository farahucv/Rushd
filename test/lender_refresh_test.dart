// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:loan_comparison/models/app_settings.dart';
import 'package:loan_comparison/screens/review_requests_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  var submitted = false, fail = false, empty = false, failPipeline = false;
  var lists = 0, details = 0, debts = 0;
  Completer<void>? gate;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    AppSettings.instance.setArabic(false);
    await Supabase.initialize(
      url: 'https://mock.invalid',
      publishableKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        persistSession: false,
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
      httpClient: MockClient((req) async {
        final url = req.url;
        final params = url.queryParameters;
        http.Response reply(Object data, [int status = 200]) => http.Response(
          jsonEncode(data),
          status,
          request: req,
          headers: {'content-type': 'application/json'},
        );
        switch (url.pathSegments.last) {
          case 'loan_requests':
            lists++;
            await gate?.future;
            if (fail || params['lender_id'] != 'eq.lender') {
              return reply({'message': 'test error'}, 400);
            }
            return reply(
              empty
                  ? []
                  : [
                      {
                        'id': 'r1',
                        'borrower_id': 'b',
                        'status': 'approved',
                        'loan_type': 'Personal',
                        'requested_amount': 5000,
                      },
                    ],
            );
          case 'profiles':
            return reply([
              {'full_name': submitted ? 'Updated borrower' : 'Borrower A'},
            ]);
          case 'borrower_profiles':
            return reply([
              {'monthly_income': 8000},
            ]);
          case 'loan_applications':
            if (!params.containsKey('request_id')) {
              return failPipeline
                  ? reply({'message': 'test error'}, 400)
                  : reply([]);
            }
            details++;
            return reply(
              submitted
                  ? [
                      {
                        'id': 'a1',
                        'request_id': 'r1',
                        'status': 'submitted',
                        'full_name': 'Updated applicant',
                      },
                    ]
                  : [],
            );
          case 'rushd_borrower_obligations':
            debts++;
            return reply({
              'rushd_installments': submitted ? 345 : 100,
              'declared_debts': 50,
            });
          case 'financing_offers':
          case 'financing_agreements':
            return reply([]);
          default:
            throw StateError(url.path);
        }
      }),
    );
    final payload = base64Url
        .encode(utf8.encode('{"exp":4102444800,"sub":"lender"}'))
        .replaceAll('=', '');
    await Supabase.instance.client.auth.recoverSession(
      jsonEncode({
        'access_token': 'e30.$payload.test',
        'refresh_token': 'mock',
        'token_type': 'bearer',
        'user': {
          'id': 'lender',
          'aud': 'authenticated',
          'app_metadata': {},
          'created_at': '2026-01-01T00:00:00Z',
        },
      }),
    );
  });
  tearDownAll(() => Supabase.instance.dispose());
  setUp(() {
    submitted = fail = empty = failPipeline = false;
    lists = details = debts = 0;
    gate = null;
  });
  Future<void> open(WidgetTester t, [double width = 1300]) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 2000);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const MaterialApp(home: ReviewRequestsScreen()));
    await t.pumpAndSettle();
  }

  final refresh = find.byIcon(Icons.refresh).first;
  for (final width in [1300.0, 390.0]) {
    testWidgets('Same request reloads application and obligations at $width', (
      t,
    ) async {
      await open(t, width);
      expect(find.textContaining('Waiting for the borrower'), findsOneWidget);
      expect(find.text('SAR 150.00'), findsOneWidget);
      submitted = true;
      await t.tap(refresh);
      await t.pumpAndSettle();
      expect(find.text('Updated borrower'), findsOneWidget);
      expect([lists, details, debts], [2, 2, 2]);
      expect(find.text('Updated applicant'), findsOneWidget);
      expect(find.text('READY FOR REVIEW'), findsOneWidget);
      expect(find.text('SAR 395.00'), findsOneWidget);
    });
  }
  testWidgets('Empty list, delayed repeat taps and new request', (t) async {
    empty = true;
    await open(t);
    expect(find.text('No Borrower Requests'), findsOneWidget);
    empty = false;
    gate = Completer<void>();
    await t.tap(refresh);
    await t.pump();
    await t.tap(refresh);
    await t.pump();
    final loading = find.byType(CircularProgressIndicator).evaluate().length;
    gate!.complete();
    await t.pumpAndSettle();
    expect(lists, 2);
    expect(loading, greaterThan(0));
    expect(find.text('Borrower A'), findsOneWidget);
  });
  testWidgets('Failed request then successful retry', (t) async {
    await open(t);
    fail = true;
    await t.tap(refresh);
    await t.pumpAndSettle();
    expect(find.text('Try Again'), findsOneWidget);
    fail = false;
    await t.tap(find.text('Try Again'));
    await t.pumpAndSettle();
    expect(find.text('Borrower A'), findsOneWidget);
  });
  testWidgets('Inner refresh reloads only the application', (t) async {
    await open(t);
    submitted = true;
    await t.tap(find.byIcon(Icons.refresh).last);
    await t.pumpAndSettle();
    expect([lists, details, debts], [1, 2, 1]);
    expect(find.text('Updated applicant'), findsOneWidget);
  });
  testWidgets('Partial failure is visible without losing requests', (t) async {
    await open(t);
    failPipeline = true;
    await t.tap(refresh);
    await t.pumpAndSettle();
    expect(find.text('Borrower A'), findsOneWidget);
    expect(
      find.textContaining('financing offers could not be refreshed'),
      findsOneWidget,
    );
  });
  testWidgets('Leaving the page during a refresh is safe', (t) async {
    await open(t);
    gate = Completer<void>();
    await t.tap(refresh);
    await t.pump();
    await t.pumpWidget(const SizedBox());
    gate!.complete();
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
