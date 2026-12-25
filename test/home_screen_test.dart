import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/screens/home/home_screen.dart';
import 'package:cargo/screens/parcels/parcels_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('status counter opens a parcel list filtered to that group', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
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

    expect(find.text('Онцлох ачаа'), findsOneWidget);

    await tester.tap(find.text('Замд').first);
    await tester.pumpAndSettle();

    expect(find.text('Замд'), findsOneWidget);
    expect(find.text('Өвлийн хүрэм'), findsOneWidget);
    expect(find.text('Ноосон цамц'), findsNothing);
  });
}
