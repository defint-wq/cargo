part of '../add_screen.dart';

class _ShippingCalculatorTabState extends State<_ShippingCalculatorTab> {
  double _weightKg = 0.5;

  @override
  Widget build(BuildContext context) {
    final fee = calculateShippingFee(
      weightKg: _weightKg,
      studentId: context.watch<AuthProvider?>()?.account?.studentId ?? '',
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 132),
      children: [
        Text(
          'Хүргэлтийн үнэ тооцоолох',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          'Жингээ тохируулна уу.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 28),
        _SliderHeading(
          label: 'Жин',
          value: '${_weightKg.toStringAsFixed(1)} кг',
        ),
        Slider(
          value: _weightKg,
          min: 0.5,
          max: 30,
          divisions: 59,
          label: '${_weightKg.toStringAsFixed(1)} кг',
          onChanged: (value) => setState(() => _weightKg = value),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.obsidian,
            borderRadius: AppRadii.heroCard,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ТООЦООЛСОН ХҮРГЭЛТИЙН ҮНЭ',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white60,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${_formatMnt(fee.round())} ₮',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Жин × таны тариф, хамгийн багадаа 3000 ₮.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Colors.white60),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
