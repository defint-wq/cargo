/// 1 кг-ийн тариф = 2500 + 100 × (оюутны кодын сүүлийн цифр) ₮.
const int cargoBaseRatePerKgMnt = 2500;
const int cargoRatePerDigitMnt = 100;
const int cargoMinimumShippingFeeMnt = 3000;
const double cargoMaxWeightKg = 1000;

int cargoPricePerKgFor(String studentId) {
  final digits = studentId.replaceAll(RegExp('[^0-9]'), '');
  final lastDigit = digits.isEmpty ? 0 : int.parse(digits[digits.length - 1]);
  return cargoBaseRatePerKgMnt + cargoRatePerDigitMnt * lastDigit;
}

bool isValidCargoWeight(double weightKg) =>
    weightKg.isFinite && weightKg > 0 && weightKg <= cargoMaxWeightKg;

int calculateCargoShippingFee({
  required double weightKg,
  String studentId = '',
}) {
  if (!weightKg.isFinite || weightKg <= 0) return 0;
  final fee = (weightKg * cargoPricePerKgFor(studentId)).round();
  return fee < cargoMinimumShippingFeeMnt ? cargoMinimumShippingFeeMnt : fee;
}

int calculateCargoTotalPrice({
  required int basePriceMnt,
  required double weightKg,
  String studentId = '',
}) {
  return basePriceMnt +
      calculateCargoShippingFee(weightKg: weightKg, studentId: studentId);
}
