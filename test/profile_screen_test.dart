import 'package:cargo/screens/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('profile shows cargo ID and copies the warehouse address', (
    tester,
  ) async {
    final clipboardCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        clipboardCalls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Cargo ID'), findsOneWidget);
    expect(find.text('demo-user'), findsNWidgets(2));
    expect(find.text('Эрээн агуулах'), findsOneWidget);
    expect(
      find.text(
        'Жишээ байршил. Бодит хүргэлтийн хаягаа тээвэрлэгчээс баталгаажуулна уу.',
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byTooltip('Хаяг хуулах'));
    await tester.tap(find.byTooltip('Хаяг хуулах'));
    await tester.pumpAndSettle();

    expect(
      clipboardCalls
          .firstWhere((call) => call.method == 'Clipboard.setData')
          .arguments,
      {'text': '内蒙古自治区二连浩特市'},
    );
    expect(find.text('Хаягийн мэдээлэл хуулагдлаа'), findsOneWidget);
  });

  testWidgets('admin profile shows admin actions and role label', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProfileScreen(role: ProfileRole.admin)),
    );
    await tester.pumpAndSettle();

    expect(find.text('АДМИН'), findsOneWidget);
    expect(find.text('demo-admin'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text('Ачаа бүртгэх'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Бүх ачаанууд'), findsOneWidget);
    expect(find.text('Жин, төлөв удирдах'), findsOneWidget);
    expect(find.text('Миний ачаанууд'), findsNothing);
  });
}
