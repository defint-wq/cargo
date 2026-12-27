import 'package:cargo/core/cargo_pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rate is 2500 plus 100 times the last student ID digit', () {
    expect(cargoPricePerKgFor('B230000'), 2500);
    expect(cargoPricePerKgFor('B230007'), 3200);
    expect(cargoPricePerKgFor('B230009'), 3400);
  });

  test('shipping fee and total are calculated independently', () {
    expect(
      calculateCargoShippingFee(weightKg: 2.5, studentId: 'B230007'),
      8000,
    );
    expect(
      calculateCargoTotalPrice(
        basePriceMnt: 3000,
        weightKg: 2.5,
        studentId: 'B230007',
      ),
      11000,
    );
  });

  test('invalid weights do not create shipping fees', () {
    expect(calculateCargoShippingFee(weightKg: 0), 0);
    expect(calculateCargoShippingFee(weightKg: -1), 0);
    expect(isValidCargoWeight(1000), isTrue);
    expect(isValidCargoWeight(1000.1), isFalse);
  });
}
