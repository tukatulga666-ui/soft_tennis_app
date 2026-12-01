import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_tennis_admin/screens/admin/user_management_screen.dart';

void main() {
  test('displays supported user roles in Mongolian', () {
    expect(adminUserRoleLabel('ADMIN'), 'Администратор');
    expect(adminUserRoleLabel('REFEREE'), 'Шүүгч');
    expect(adminUserRoleLabel('USER'), 'Тамирчин / хэрэглэгч');
    expect(adminUserRoleLabel('unknown'), 'Тодорхойгүй эрх');
  });

  test('treats only an explicit true value as active', () {
    expect(adminUserStatusLabel(true), 'Идэвхтэй');
    expect(adminUserStatusLabel(false), 'Идэвхгүй');
    expect(adminUserStatusLabel(null), 'Идэвхгүй');
  });

  testWidgets('loads filtered users and opens user details', (tester) async {
    final calls = <(String, String?, bool?, int, int)>[];
    await tester.pumpWidget(
      MaterialApp(
        home: UserManagementScreen(
          loadUsers:
              ({
                String search = '',
                String? role,
                bool? active,
                int page = 1,
                int pageSize = 25,
              }) async {
                calls.add((search, role, active, page, pageSize));
                return {
                  'items': [
                    {
                      'id': 'user-1',
                      'name': 'Бат',
                      'email': 'bat@example.com',
                      'role': 'REFEREE',
                      'isActive': true,
                    },
                  ],
                  'total': 1,
                  'page': 1,
                  'pageSize': 25,
                };
              },
          loadUser: (userId) async => {
            'id': userId,
            'name': 'Бат',
            'email': 'bat@example.com',
            'role': 'REFEREE',
            'isActive': true,
            'createdAt': '2026-11-01T10:00:00.000Z',
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Бат'), findsOneWidget);
    expect(find.text('REFEREE'), findsNothing);
    expect(find.textContaining('Шүүгч'), findsWidgets);
    expect(calls.single, ('', '', null, 1, 25));

    await tester.enterText(
      find.widgetWithText(TextField, 'Нэр эсвэл имэйлээр хайх'),
      'Bat',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(calls.last.$1, 'Bat');
    await tester.tap(find.text('Бат'));
    await tester.pumpAndSettle();

    expect(find.text('bat@example.com'), findsOneWidget);
    expect(find.text('Эрх: Шүүгч'), findsOneWidget);
  });
}
