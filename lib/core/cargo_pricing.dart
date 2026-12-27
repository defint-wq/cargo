const int cargoPricePerKgMnt = 3200;
const int cargoMinimumShippingFeeMnt = 3000;

int calculateCargoShippingFee({required double weightKg}) {
  if (!weightKg.isFinite || weightKg <= 0) return 0;
  final fee = (weightKg * cargoPricePerKgMnt).round();
  return fee < cargoMinimumShippingFeeMnt ? cargoMinimumShippingFeeMnt : fee;
}

int calculateCargoTotalPrice({
  required int basePriceMnt,
  required double weightKg,
}) {
  return basePriceMnt + calculateCargoShippingFee(weightKg: weightKg);
}
