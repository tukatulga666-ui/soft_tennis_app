import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/tournaments/tournament_list_screen.dart';

void main() {
  testWidgets('admin tournament dialog fits narrow enlarged layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: TournamentListScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'A very long summer tournament title',
              'status': 'UPCOMING',
            },
          ],
          readSession: () async => {'role': 'ADMIN'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Тэмцээн үүсгэх'));
    await tester.pumpAndSettle();

    expect(find.text('Шинэ тэмцээн'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(1));
    expect(find.byType(DropdownButtonFormField<int>), findsNWidgets(1));
  });

  testWidgets('upcoming tournament metadata editor fits a narrow screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TournamentListScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'Summer tournament',
              'status': 'UPCOMING',
              'startDate': '2026-12-01T00:00:00.000Z',
              'endDate': '2026-12-02T00:00:00.000Z',
            },
          ],
          readSession: () async => {'role': 'ADMIN'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Нэр, огноо засах'), findsOneWidget);
    await tester.tap(find.text('Нэр, огноо засах'));
    await tester.pumpAndSettle();

    expect(find.text('Тэмцээний нэр, огноо засах'), findsOneWidget);
    expect(find.textContaining('Эхлэх:'), findsOneWidget);
    expect(find.textContaining('Дуусах:'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin updates tournament title and dates', (tester) async {
    final updates = <(String, String, DateTime, DateTime?)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: TournamentListScreen(
          loadTournaments: () async => [
            {
              'id': 'tournament-1',
              'title': 'Summer tournament',
              'status': 'UPCOMING',
              'startDate': '2026-12-01T00:00:00.000Z',
              'endDate': '2026-12-02T00:00:00.000Z',
            },
          ],
          readSession: () async => {'role': 'ADMIN'},
          updateTournamentDetails:
              ({
                required tournamentId,
                required title,
                required startDate,
                endDate,
              }) async {
                updates.add((tournamentId, title, startDate, endDate));
                return {'id': tournamentId};
              },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Нэр, огноо засах'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Тэмцээний нэр'),
      'Winter cup',
    );
    await tester.tap(find.text('Хадгалах'));
    await tester.pumpAndSettle();

    expect(updates.single.$1, 'tournament-1');
    expect(updates.single.$2, 'Winter cup');
    expect(updates.single.$3.year, 2026);
    expect(updates.single.$3.month, 12);
    expect(updates.single.$3.day, 1);
    expect(updates.single.$4?.year, 2026);
    expect(updates.single.$4?.month, 12);
    expect(updates.single.$4?.day, 2);
  });
}
