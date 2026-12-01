import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/app_theme.dart';
import 'package:soft_tennis_admin/core/widgets/brand_logo.dart';
import 'package:soft_tennis_admin/screens/auth/login_screen.dart';
import 'package:soft_tennis_admin/screens/auth/register_screen.dart';
import 'package:soft_tennis_admin/screens/match/scoring_details_rules_screen.dart';

void main() {
  setUpAll(() async {
    final fontLoader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
    await fontLoader.load();
  });

  testWidgets('login screen renders an interactive sign-in form', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.text('Нэвтрэх'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('login form rejects empty credentials without API access', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    final submit = find.widgetWithText(FilledButton, 'Нэвтрэх');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();

    expect(find.text('Зөв и-мэйл хаягаа оруулна уу.'), findsOneWidget);
    expect(find.text('Нууц үгээ оруулна уу.'), findsOneWidget);
  });

  testWidgets('registration collects referee profile fields and confirmation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Map<String, dynamic>? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          register:
              ({
                required email,
                required password,
                required name,
                required gender,
                required role,
                surname,
                birthDate,
                phone,
                clubName,
              }) async {
                submitted = {
                  'email': email,
                  'password': password,
                  'name': name,
                  'gender': gender,
                  'role': role,
                  'surname': surname,
                  'birthDate': birthDate,
                  'phone': phone,
                  'clubName': clubName,
                };
                return {'status': 'PENDING'};
              },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Тамирчин'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Шүүгч').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Админ баталгаажуулсны дараа'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Овог'), 'Бат');
    await tester.enterText(find.widgetWithText(TextFormField, 'Нэр'), 'Дорж');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'И-мэйл'),
      'referee@example.mn',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Утасны дугаар'),
      '99119911',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Клуб'),
      'MST Club',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Нууц үг'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Нууц үг давтах'),
      'secret123',
    );

    await tester.ensureVisible(find.text('Төрсөн он сар өдөр сонгох'));
    await tester.tap(find.text('Төрсөн он сар өдөр сонгох'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Бүртгүүлэх'));
    await tester.tap(find.text('Бүртгүүлэх'));
    await tester.pumpAndSettle();

    expect(submitted?['role'], 'REFEREE');
    expect(submitted?['surname'], 'Бат');
    expect(submitted?['name'], 'Дорж');
    expect(submitted?['phone'], '99119911');
    expect(submitted?['clubName'], 'MST Club');
  });

  testWidgets('scoring rules screen renders its guide and section heading', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ScoringDetailsRulesScreen()),
    );

    expect(find.text('Оноолтын товч лавлах'), findsOneWidget);
    expect(find.text('Онооны дараалал'), findsOneWidget);
  });

  testWidgets('Inter renders Mongolian text and tabular score figures', (
    tester,
  ) async {
    final previousComparator = goldenFileComparator;
    goldenFileComparator = _TolerantGoldenFileComparator(
      Uri.parse('test/widget_test.dart'),
      precisionTolerance: 0.0025,
    );
    addTearDown(() => goldenFileComparator = previousComparator);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: Text(
              'Үзүүрийн тоглогч — Soft Tennis 0123456789',
              style: TextStyle(
                fontFamily: 'Inter',
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(find.byType(Text));
    expect(paragraph.text.toPlainText(), contains('Үзүүрийн тоглогч'));
    expect(paragraph.text.style?.fontFamily, 'Inter');
    expect(
      paragraph.text.style?.fontFeatures,
      contains(FontFeature.tabularFigures()),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/inter-mongolian.png'),
    );
  });
}

class _TolerantGoldenFileComparator extends LocalFileComparator {
  _TolerantGoldenFileComparator(
    super.testFile, {
    required this.precisionTolerance,
  });

  final double precisionTolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    final passed = result.passed || result.diffPercent <= precisionTolerance;
    if (passed) {
      result.dispose();
      return true;
    }

    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
