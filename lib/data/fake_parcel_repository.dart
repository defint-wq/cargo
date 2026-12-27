import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'parcel_repository.dart';

class FakeParcelRepository implements ParcelRepository, ParcelStreamRepository {
  FakeParcelRepository({List<Parcel>? parcels})
    : _parcels = List.of(parcels ?? sampleParcels);

  static const demoUserId = 'demo-user';
  static final shared = FakeParcelRepository();

  final List<Parcel> _parcels;

  static final List<Parcel> sampleParcels = List.unmodifiable([
    Parcel(
      trackingId: 'UBC-202612-001',
      userId: demoUserId,
      title: 'Өвлийн хүрэм',
      store: 'Taobao',
      status: ParcelStatus.transit,
      weightKg: 1.8,
      priceMnt: 18000,
      eta: DateTime(2026, 12, 28),
      createdAt: DateTime(2026, 12, 12, 9),
      updatedAt: DateTime(2026, 12, 22, 14),
      timeline: [
        ParcelTimelineEntry(
          title: 'Захиалга бүртгэгдлээ',
          time: DateTime(2026, 12, 12, 9),
        ),
        ParcelTimelineEntry(
          title: 'Эрээн агуулахад хүлээн авлаа',
          time: DateTime(2026, 12, 16, 11),
        ),
        ParcelTimelineEntry(
          title: 'Улаанбаатар руу хөдөллөө',
          time: DateTime(2026, 12, 22, 14),
        ),
      ],
    ),
    Parcel(
      trackingId: 'UBC-202612-002',
      userId: demoUserId,
      title: 'Ноосон цамц',
      store: '1688',
      status: ParcelStatus.warehouse,
      weightKg: 0.7,
      priceMnt: 7000,
      eta: DateTime(2026, 12, 30),
      createdAt: DateTime(2026, 12, 17, 10),
      updatedAt: DateTime(2026, 12, 21, 16),
      timeline: [
        ParcelTimelineEntry(
          title: 'Захиалга бүртгэгдлээ',
          time: DateTime(2026, 12, 17, 10),
        ),
        ParcelTimelineEntry(
          title: 'Эрээн агуулахад хүлээн авлаа',
          time: DateTime(2026, 12, 21, 16),
        ),
      ],
    ),
    Parcel(
      trackingId: 'UBC-202612-003',
      userId: demoUserId,
      title: 'Арьсан цүнх',
      store: 'Taobao',
      status: ParcelStatus.registered,
      weightKg: 1.2,
      priceMnt: 12000,
      eta: DateTime(2027, 1, 3),
      createdAt: DateTime(2026, 12, 20, 13),
      updatedAt: DateTime(2026, 12, 20, 13),
      timeline: [
        ParcelTimelineEntry(
          title: 'Захиалга бүртгэгдлээ',
          time: DateTime(2026, 12, 20, 13),
        ),
      ],
    ),
  ]);

  @override
  Future<List<Parcel>> getParcels({
    required String userId,
    bool isAdmin = false,
  }) async {
    return List.unmodifiable(
      isAdmin ? _parcels : _parcels.where((parcel) => parcel.userId == userId),
    );
  }

  @override
  Future<void> addParcel({required Parcel parcel}) async {
    _parcels.add(parcel);
  }

  @override
  Future<void> importShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  }) async {}

  @override
  Future<void> importAllShopLiteOrders() async {}

  @override
  Stream<void> watchAllShopLiteOrders() => const Stream<void>.empty();

  @override
  Future<void> saveCargoPricing({
    required String documentId,
    required double weightKg,
    required int basePriceMnt,
  }) async {}

  @override
  Future<void> advanceCargoStatus({required String documentId}) async {}

  @override
  Stream<List<Parcel>> watchParcels({
    required String userId,
    bool isAdmin = false,
  }) {
    return Stream.value(
      List.unmodifiable(
        isAdmin
            ? _parcels
            : _parcels.where((parcel) => parcel.userId == userId),
      ),
    );
  }

  @override
  Stream<void> watchShopLiteOrders({
    required String userId,
    required String ownerName,
    required String ownerPhone,
    String ownerStudentId = '',
  }) {
    return const Stream<void>.empty();
  }
}
