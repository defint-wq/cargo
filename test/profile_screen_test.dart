import 'package:cargo/screens/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('profile shows cargo ID and no warehouse or extra menu', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Оюутны ID'), findsOneWidget);
    expect(find.text('demo-user'), findsOneWidget);
    expect(find.text('Эрээн агуулах'), findsNothing);
    expect(find.text('Миний ачаанууд'), findsNothing);
    expect(find.text('Тусламжийн төв'), findsNothing);
  });

  testWidgets('admin profile shows admin actions and role label', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProfileScreen(role: ProfileRole.admin)),
    );
    await tester.pumpAndSettle();

    expect(find.text('АДМИН'), findsOneWidget);
    expect(find.text('demo-admin'), findsOneWidget);
    expect(find.text('Ачаа бүртгэх'), findsNothing);
    expect(find.text('Бүх ачаанууд'), findsNothing);
    expect(find.text('Жин, төлөв удирдах'), findsNothing);
    expect(find.text('Миний ачаанууд'), findsNothing);
  });
}
