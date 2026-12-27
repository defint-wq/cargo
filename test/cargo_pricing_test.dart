import 'package:cargo/core/cargo_pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shipping fee and total are calculated independently', () {
    expect(calculateCargoShippingFee(weightKg: 2.5), 8000);
    expect(calculateCargoTotalPrice(basePriceMnt: 3000, weightKg: 2.5), 11000);
  });

  test('invalid weights do not create shipping fees', () {
    expect(calculateCargoShippingFee(weightKg: 0), 0);
    expect(calculateCargoShippingFee(weightKg: -1), 0);
  });
}
