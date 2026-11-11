import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_app/app_theme.dart';
import 'package:soft_tennis_app/screens/auth/login_screen.dart';
import 'package:soft_tennis_app/screens/match/scoring_details_rules_screen.dart';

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

    expect(find.text('MN SOFT TENNIS'), findsOneWidget);
    expect(find.text('Нэвтрэх'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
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
