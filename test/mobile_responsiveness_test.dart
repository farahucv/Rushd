import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_comparison/models/app_settings.dart';
import 'package:loan_comparison/models/borrower_app_state.dart';
import 'package:loan_comparison/screens/home_screen.dart';
import 'package:loan_comparison/screens/journey_ui.dart';
import 'package:loan_comparison/screens/lender_mobile_header.dart';
import 'package:loan_comparison/screens/register_role_screen.dart';

void setPhone(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  final settings = AppSettings.instance;
  setUp(() {
    settings.setArabic(false);
    settings.setDark(true);
  });
  tearDown(() {
    settings.setArabic(false);
    settings.setDark(true);
  });

  for (final width in [320.0, 375.0, 390.0, 440.0, 599.0]) {
    for (final arabic in [false, true]) {
      testWidgets('Landing at ${width.toInt()}px, Arabic=$arabic',
          (tester) async {
        setPhone(tester, width);
        settings.setArabic(arabic);
        await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(settings.tr('Start Your Assessment')), findsOneWidget);
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -1800),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Lender navigation at ${width.toInt()}px, Arabic=$arabic',
          (tester) async {
        setPhone(tester, width);
        settings.setArabic(arabic);
        var openedReview = false;
        await tester.pumpWidget(MaterialApp(
          home: Directionality(
            textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              body: LenderMobileHeader(
                activeIndex: 1,
                trailing: const AppText('Sign Out'),
                onReview: () => openedReview = true,
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(settings.tr('Review Requests')));
        await tester.pump();
        expect(openedReview, isTrue);
      });
    }
  }

  testWidgets('Six-digit code fits inside narrow card and accepts input',
      (tester) async {
    setPhone(tester, 320);
    var entered = '';
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 220,
            child: OtpInput(onChanged: (value) => entered = value),
          ),
        ),
      ),
    ));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(entered, '123456');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Continue waits for account type selection', (tester) async {
    setPhone(tester, 320);
    await tester.pumpWidget(
      const MaterialApp(home: RegisterRoleScreen()),
    );
    await tester.pumpAndSettle();
    final button = find.widgetWithText(ElevatedButton, 'Continue');
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    await tester.tap(find.text('Borrower'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Existing translated labels refresh when language changes',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: AppText('Home')),
    ));
    expect(find.text('Home'), findsOneWidget);
    settings.setArabic(true);
    await tester.pump();
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('Signed-in visitor can resume from public home', (tester) async {
    setPhone(tester, 375);
    var resumed = false;
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(onResumeSession: () => resumed = true),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('I am a Lender'), findsNothing);
    await tester.tap(find.text('Dashboard'));
    await tester.pump();
    expect(resumed, isTrue);
    expect(tester.takeException(), isNull);
  });

  test('Switching borrower accounts clears local financial data', () {
    final state = BorrowerAppState.instance;
    state.register(name: 'First', emailAddress: 'first@example.test', mobile: '');
    state.selectLoanType('Business Loan');
    state.saveAssessment(
      monthlyIncome: 1000,
      existingDebts: 100,
      monthlyExpenses: 200,
      desiredAmount: 5000,
    );
    state.register(name: 'Second', emailAddress: 'second@example.test', mobile: '');
    expect(state.income, 0);
    expect(state.debts, 0);
    expect(state.expenses, 0);
    expect(state.amount, 0);
    expect(state.loanType, 'Personal Loan');
    expect(state.requests, isEmpty);
  });
}
