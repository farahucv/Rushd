import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
// ignore: depend_on_referenced_packages
import 'package:http/testing.dart';
import 'package:loan_comparison/models/loan_offer.dart';
import 'package:loan_comparison/services/admin_request_service.dart';
import 'package:loan_comparison/services/loan_request_service.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <http.Request>[];
  var role = 'lender';
  var saveDecision = true;
  final offer = LoanOffer.fromMap({'id': 'offer', 'lender_id': 'lender'});

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://mock.invalid',
      publishableKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        persistSession: false,
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
      httpClient: MockClient((req) async {
        calls.add(req);
        http.Response json(Object data) => http.Response(
          jsonEncode(data),
          200,
          request: req,
          headers: {'content-type': 'application/json'},
        );
        switch (req.url.pathSegments.last) {
          case 'admin_get_request_statuses':
            final offset = int.parse(req.url.queryParameters['offset']!);
            return json(
              List.generate(
                offset == 0 ? 200 : 1,
                (i) => {
                  'request_id': 'r${i + offset}',
                  'request_status': 'pending',
                  'request_created_at': '2026-12-19T20:00:00Z',
                },
              ),
            );
          case 'profiles':
            return json([
              {'role': role},
            ]);
          case 'loan_requests':
            if (req.method == 'POST') return json([]);
            final status = jsonDecode(req.body)['status'];
            return json(
              saveDecision
                  ? [
                      {'id': 'r1', 'status': status},
                    ]
                  : [],
            );
          default:
            throw StateError(req.url.path);
        }
      }),
    );
    final payload = base64Url
        .encode(utf8.encode('{"exp":4102444800,"sub":"viewer"}'))
        .replaceAll('=', '');
    await Supabase.instance.client.auth.recoverSession(
      jsonEncode({
        'access_token': 'e30.$payload.test',
        'refresh_token': 'mock',
        'token_type': 'bearer',
        'user': {
          'id': 'viewer',
          'aud': 'authenticated',
          'app_metadata': {},
          'created_at': '2026-01-01T00:00:00Z',
        },
      }),
    );
  });
  tearDownAll(() => Supabase.instance.dispose());
  setUp(() {
    calls.clear();
    saveDecision = true;
    role = 'lender';
  });

  test('Admin loads more than one page using only the status RPC', () async {
    final rows = await AdminRequestService(Supabase.instance.client).fetch();
    expect(rows.length, 201);
    expect(rows.last.id, 'r200');
    expect(calls.length, 2);
    expect(
      calls.first.url.queryParameters['order'],
      'last_change_at.desc.nullslast,request_id.desc.nullslast',
    );
  });

  test('A lender cannot submit a borrower request', () async {
    await expectLater(
      LoanRequestService().submitRequest(
        offer: offer,
        requestedAmount: 100,
        loanType: 'Personal',
      ),
      throwsA(predicate((e) => e.toString().contains('borrower account'))),
    );
    expect(calls.single.url.pathSegments.last, 'profiles');
  });

  test('A borrower creates a pending request', () async {
    role = 'borrower';
    await LoanRequestService().submitRequest(
      offer: offer,
      requestedAmount: 100,
      loanType: 'Personal',
    );
    expect(calls.last.method, 'POST');
    expect(jsonDecode(calls.last.body)['status'], 'pending');
    expect(jsonDecode(calls.last.body)['borrower_id'], 'viewer');
  });

  for (final status in ['approved', 'rejected']) {
    test('Confirms the saved $status decision and scopes the update', () async {
      await LoanRequestService().updateRequestStatus(
        requestId: 'r1',
        status: status,
        rejectionReason: 'reason',
      );
      final call = calls.single;
      expect(call.method, 'PATCH');
      expect(call.url.queryParameters['lender_id'], 'eq.viewer');
      expect(call.url.queryParameters['status'], 'eq.pending');
      expect(
        jsonDecode(call.body)['rejection_reason'],
        status == 'approved' ? null : 'reason',
      );
    });
  }
  test('Zero updated rows cannot report a successful decision', () async {
    saveDecision = false;
    await expectLater(
      LoanRequestService().updateRequestStatus(
        requestId: 'r1',
        status: 'approved',
      ),
      throwsA(predicate((e) => e.toString().contains('not saved'))),
    );
  });
}
