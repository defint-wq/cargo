import 'package:barcode_widget/barcode_widget.dart';
import 'package:cargo/screens/parcels/parcels_screen.dart';
import 'package:cargo/data/fake_parcel_repository.dart';
import 'package:cargo/models/parcel.dart';
import 'package:cargo/models/parcel_status.dart';
import 'package:cargo/providers/parcel_provider.dart';
import 'package:cargo/widgets/parcel_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('warehouse filter includes registered and warehouse parcels', (
    tester,
  ) async {
    await _pumpWithParcels(tester, const ParcelsScreen());

    await tester.tap(find.text('Агуулах'));
    await tester.pumpAndSettle();

    expect(find.text('Ноосон цамц'), findsOneWidget);
    expect(find.text('Арьсан цүнх'), findsOneWidget);
    expect(find.text('Өвлийн хүрэм'), findsNothing);
  });

  testWidgets('search matches parcel titles and shows an empty state', (
    tester,
  ) async {
    await _pumpWithParcels(tester, const ParcelsScreen());

    await tester.enterText(find.byType(TextField), 'цамц');
    await tester.pumpAndSettle();

    expect(find.text('Ноосон цамц'), findsOneWidget);
    expect(find.text('Өвлийн хүрэм'), findsNothing);

    await tester.enterText(find.byType(TextField), 'UBC-202612-002');
    await tester.pumpAndSettle();
    expect(find.text('Ноосон цамц'), findsOneWidget);
    expect(find.text('Арьсан цүнх'), findsNothing);

    await tester.enterText(find.byType(TextField), 'not-a-parcel');
    await tester.pumpAndSettle();
    expect(find.text('Таны хайлтад тохирох ачаа олдсонгүй.'), findsOneWidget);
  });

  testWidgets('copy action confirms the tracking ID was copied', (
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

    await _pumpWithParcels(tester, const ParcelsScreen());

    await tester.tap(find.byTooltip('Трак код хуулах').first);
    await tester.pumpAndSettle();

    expect(
      clipboardCalls.any((call) => call.method == 'Clipboard.setData'),
      isTrue,
    );
    expect(
      clipboardCalls
          .firstWhere((call) => call.method == 'Clipboard.setData')
          .arguments,
      {'text': 'UBC-202612-001'},
    );
    expect(find.text('Трак код хуулагдлаа'), findsOneWidget);
  });

  testWidgets('tapping a parcel card opens its detail sheet', (tester) async {
    await _pumpWithParcels(tester, const ParcelsScreen());

    await tester.tap(find.text('Ноосон цамц'));
    await tester.pumpAndSettle();

    expect(find.byType(BarcodeWidget), findsOneWidget);
    expect(find.text('0.7 кг'), findsOneWidget);
    expect(find.text('7,000 ₮'), findsOneWidget);
    expect(find.text('Эрээн агуулахад хүлээн авлаа'), findsOneWidget);
    expect(find.text('Хүргэлт захиалах'), findsNothing);
  });

  testWidgets('arrived parcel can request delivery and shows a toast', (
    tester,
  ) async {
    final parcel = Parcel(
      trackingId: 'UBC-ARRIVED-001',
      userId: FakeParcelRepository.demoUserId,
      title: 'Ирсэн ачаа',
      store: 'Taobao',
      status: ParcelStatus.arrived,
      weightKg: 2,
      priceMnt: 20000,
      eta: DateTime(2026, 12, 25),
      createdAt: DateTime(2026, 12, 20),
      updatedAt: DateTime(2026, 12, 24),
      timeline: [
        ParcelTimelineEntry(
          title: 'Улаанбаатарт ирлээ',
          time: DateTime(2026, 12, 24),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showParcelDetails(context, parcel),
              child: const Text('Дэлгэрэнгүй'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Дэлгэрэнгүй'));
    await tester.pumpAndSettle();

    expect(find.text('Хүргэлт захиалах'), findsOneWidget);
    await tester.tap(find.text('Хүргэлт захиалах'));
    await tester.pumpAndSettle();
    expect(
      find.text('Хүргэлт захиалах боломж удахгүй нээгдэнэ'),
      findsOneWidget,
    );
  });
}

Future<void> _pumpWithParcels(WidgetTester tester, Widget screen) async {
  final provider = ParcelProvider(FakeParcelRepository());
  addTearDown(provider.dispose);
  await provider.loadParcels(
    userId: FakeParcelRepository.demoUserId,
    ownerName: 'Demo User',
    ownerPhone: '99112233',
  );
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
}
