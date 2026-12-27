import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/screens/add/add_screen.dart';
import 'package:cargo/screens/parcels/parcels_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('shipping fee uses student tariff with a 3000 minimum', () {
    expect(calculateShippingFee(weightKg: 0.5), 3000);
    expect(
      calculateShippingFee(weightKg: 2, studentId: 'B230000'),
      5000,
    ); // код 7-оор төгсвөл 3200₮/кг
    expect(calculateShippingFee(weightKg: 2, studentId: 'B230007'), 6400);
    expect(calculateShippingFee(weightKg: 10, studentId: 'B230007'), 32000);
  });

  testWidgets('registration validates and uppercases tracking codes', (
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
    expect(find.text('Трак код 8-20 латин үсэг, цифр байна.'), findsOneWidget);
    expect(find.text('Барааны тайлбараа оруулна уу.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'abc123xy');
    await tester.enterText(fields.at(1), 'Ном');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1688'));
    await tester.tap(find.text('1688'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      'ABC123XY',
    );
    expect(
      tester.widget<TextFormField>(fields.at(0)).validator!(
        tester.widget<TextFormField>(fields.at(0)).controller!.text,
      ),
      isNull,
    );
  });
}
