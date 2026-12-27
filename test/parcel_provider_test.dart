import 'package:cargo/data/fake_parcel_repository.dart';
import 'package:cargo/data/parcel_repository.dart';
import 'package:cargo/models/parcel.dart';
import 'package:cargo/providers/parcel_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fake repository returns parcels for the requested user', () async {
    final repository = FakeParcelRepository();

    final parcels = await repository.getParcels(
      userId: FakeParcelRepository.demoUserId,
    );
    final otherUserParcels = await repository.getParcels(userId: 'other-user');

    expect(parcels, hasLength(3));
    expect(otherUserParcels, isEmpty);
  });

  test('provider publishes loading then data states', () async {
    final provider = ParcelProvider(FakeParcelRepository());
    addTearDown(provider.dispose);

    final loading = provider.loadParcels(
      userId: FakeParcelRepository.demoUserId,
      ownerName: 'Demo User',
      ownerPhone: '99112233',
    );
    expect(provider.state, ParcelLoadState.loading);

    await loading;

    expect(provider.state, ParcelLoadState.data);
    expect(provider.parcels, hasLength(3));
    expect(provider.error, isNull);
  });

  test('provider exposes repository failures as an error state', () async {
    final failure = StateError('Unable to load parcels');
    final provider = ParcelProvider(_FailingParcelRepository(failure));
    addTearDown(provider.dispose);

    await provider.loadParcels(
      userId: 'demo-user',
      ownerName: 'Demo User',
      ownerPhone: '99112233',
    );

    expect(provider.state, ParcelLoadState.error);
    expect(provider.error, same(failure));
  });
}

class _FailingParcelRepository implements ParcelRepository {
  _FailingParcelRepository(this.failure);

  final Object failure;

  @override
  Future<List<Parcel>> getParcels({
    required String userId,
    bool isAdmin = false,
  }) async {
    throw failure;
  }

  @override
  Future<void> addParcel({required Parcel parcel}) async {
    throw failure;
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
  Future<void> saveCargoPricing({
    required String documentId,
    required double weightKg,
    required int basePriceMnt,
  }) async {}

  @override
  Future<void> advanceCargoStatus({required String documentId}) async {}
}