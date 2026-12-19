import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_comparison/models/app_settings.dart';
import 'package:loan_comparison/screens/admin_requests_panel.dart';
import 'package:loan_comparison/services/admin_request_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

AdminRequest request(String id, String status, {String? application}) =>
    AdminRequest.fromRow({
      'request_id': id,
      'request_status': status,
      'bank_name': 'Bank $id',
      'request_created_at': '2026-12-19T20:00:00Z',
      'application_status': application,
    });

class FakeRequests implements AdminRequestService {
  final signals = StreamController<void>.broadcast();
  List<AdminRequest> rows = [
    request('r1', 'pending'),
    request('r2', 'approved'),
    request('r3', 'rejected'),
    request('r4', 'approved', application: 'rejected'),
  ];
  Object? failure;
  Completer<void>? gate;
  int reads = 0;

  @override
  Stream<void> changes() => signals.stream;

  @override
  Future<List<AdminRequest>> fetch() async {
    reads++;
    final snapshot = rows;
    await gate?.future;
    if (failure != null) throw failure!;
    return snapshot;
  }
}

void main() {
  late FakeRequests api;
  setUp(() => api = FakeRequests());
  tearDown(() async {
    await api.signals.close();
    AppSettings.instance.setArabic(false);
  });

  Future<void> open(
    WidgetTester t, {
    double width = 1200,
    bool arabic = false,
  }) async {
    AppSettings.instance.setArabic(arabic);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 1300);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
            child: AdminRequestsPanel(service: api),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder filter(String key) => find.byKey(ValueKey('filter-$key'));
  final refresh = find.byKey(const Key('refresh-borrower-requests'));

  for (final width in [320.0, 390.0, 1280.0]) {
    testWidgets(
      'Includes requests without applications and separates decisions at $width',
      (t) async {
        await open(t, width: width);
        expect(t.takeException(), isNull);
        expect(find.text('4'), findsOneWidget);
        expect(find.text('Bank r1'), findsOneWidget);
        expect(find.text('Application not approved'), findsOneWidget);
        await t.tap(filter('approved'));
        await t.pumpAndSettle();
        expect(find.text('Bank r1'), findsNothing);
        expect(find.text('Bank r2'), findsOneWidget);
        expect(find.text('Bank r3'), findsNothing);
        expect(find.text('Bank r4'), findsOneWidget);
        expect(find.text('Awaiting borrower application'), findsOneWidget);
        await t.tap(filter('rejected'));
        await t.pumpAndSettle();
        expect(find.text('Bank r3'), findsOneWidget);
        expect(find.text('Bank r4'), findsNothing);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('Arabic filters, empty state, incoming request and decision', (
    t,
  ) async {
    api.rows = [];
    await open(t, width: 320, arabic: true);
    expect(find.text('طلبات المقترضين'), findsOneWidget);
    await t.tap(filter('pending'));
    await t.pumpAndSettle();
    expect(find.text('لا توجد طلبات بهذه الحالة.'), findsOneWidget);
    api.rows = [request('r5', 'pending')];
    api.signals.add(null);
    await t.pumpAndSettle();
    expect(find.text('Bank r5'), findsOneWidget);
    api.rows = [request('r5', 'rejected')];
    api.signals.add(null);
    await t.pumpAndSettle();
    expect(find.text('Bank r5'), findsNothing);
    await t.tap(filter('rejected'));
    await t.pumpAndSettle();
    expect(find.text('Bank r5'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Refresh coalesces events during a read and cancels on disposal',
    (t) async {
      await open(t);
      api.gate = Completer<void>();
      await t.tap(refresh);
      await t.pump();
      api.rows = [request('r6', 'approved')];
      api.signals
        ..add(null)
        ..add(null);
      await t.pump();
      expect(api.reads, 2);
      api.gate!.complete();
      await t.pumpAndSettle();
      expect(api.reads, 3);
      expect(find.text('Bank r6'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      expect(api.signals.hasListener, isFalse);
      await t.pump(const Duration(minutes: 1));
      expect(api.reads, 3);
    },
  );

  testWidgets('Missed notification recovers via timer and on resume', (
    t,
  ) async {
    await open(t);
    api.rows = [request('new', 'pending')];
    await t.pump(const Duration(seconds: 31));
    await t.pumpAndSettle();
    expect(find.text('Bank new'), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump(const Duration(seconds: 31));
    expect(api.reads, 2);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(api.reads, 3);
  });

  testWidgets(
    'Network failures show stale warning and access loss clears rows',
    (t) async {
      await open(t);
      api.failure = Exception('network');
      await t.tap(refresh);
      await t.pumpAndSettle();
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('Bank r1'), findsOneWidget);
      api.failure = const PostgrestException(message: 'Denied', code: '42501');
      await t.tap(find.text('Try Again'));
      await t.pumpAndSettle();
      expect(find.text('Bank r1'), findsNothing);
      expect(find.text('Administrator access denied.'), findsOneWidget);
      api.failure = null;
      await t.tap(find.text('Try Again'));
      await t.pumpAndSettle();
      expect(find.text('Bank r1'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
    },
  );
}
