import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/screens/add/add_screen.dart';
import 'package:cargo/screens/parcels/parcels_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test(
    'shipping fee uses the larger of the minimum, weight, and volume fees',
    () {
      expect(calculateShippingFee(weightKg: 0.5, volumeM3: 0), 3000);
      expect(calculateShippingFee(weightKg: 2, volumeM3: 0), 10000);
      expect(calculateShippingFee(weightKg: 0.5, volumeM3: 0.1), 35000);
      expect(calculateShippingFee(weightKg: 10, volumeM3: 0.2), 70000);
    },
  );

  testWidgets('registration uppercases the code and opens the parcel list', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/add',
      routes: [
        GoRoute(path: '/add', builder: (context, state) => const AddScreen()),
        GoRoute(
          path: '/parcels',
          builder: (context, state) => ParcelsScreen(
            group: ParcelStatusGroup.values
                .where(
                  (group) => group.name == state.uri.queryParameters['group'],
                )
                .firstOrNull,
            trackingId: state.uri.queryParameters['tracking'],
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Трак кодоо оруулна уу.'), findsOneWidget);
    expect(find.text('Барааны тайлбараа оруулна уу.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'abc-123-x');
    await tester.enterText(fields.at(1), 'Ном');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1688'));
    await tester.tap(find.text('1688'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      'ABC-123-X',
    );
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('ABC-123-X'), findsOneWidget);
    expect(find.text('Ном'), findsOneWidget);
    expect(find.text('Бүртгэгдсэн'), findsNWidgets(2));
  });
}
