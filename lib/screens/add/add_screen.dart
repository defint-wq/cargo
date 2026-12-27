import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';

double calculateShippingFee({
  required double weightKg,
  required double volumeM3,
}) {
  return max(max(3000.0, weightKg * 5000), volumeM3 * 350000).toDouble();
}

class AddScreen extends StatelessWidget {
  const AddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ачаа бүртгэх'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Бүртгэх'),
              Tab(text: 'Тооцоолуур'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_RegisterParcelTab(), _ShippingCalculatorTab()],
        ),
      ),
    );
  }
}

class _RegisterParcelTab extends StatefulWidget {
  const _RegisterParcelTab();

  @override
  State<_RegisterParcelTab> createState() => _RegisterParcelTabState();
}

class _RegisterParcelTabState extends State<_RegisterParcelTab> {
  final _formKey = GlobalKey<FormState>();
  final _trackingController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _store = 'Taobao';
  bool _saving = false;

  @override
  void dispose() {
    _trackingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveParcel() async {
    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AuthProvider>().account;
    if (account == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Нэвтэрсэн хэрэглэгчийн мэдээлэл олдсонгүй.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final trackingId = _trackingController.text.toUpperCase().replaceAll(
      RegExp('[^A-Z0-9]'),
      '',
    );
    final parcel = Parcel(
      trackingId: trackingId,
      userId: account.uid,
      title: _descriptionController.text.trim(),
      store: _store,
      status: ParcelStatus.registered,
      createdAt: now,
      updatedAt: now,
      timeline: [ParcelTimelineEntry(title: 'Захиалга бүртгэгдлээ', time: now)],
      ownerName: account.name,
      ownerPhone: account.phone,
      ownerStudentId: account.studentId,
    );

    try {
      await context.read<ParcelProvider>().addParcel(parcel);
      if (mounted) context.go('/parcels');
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ачаа хадгалж чадсангүй: ${error.message}')),
        );
      }
    } on StateError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ачаа хадгалж чадсангүй: ${error.message}')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 132),
        children: [
          Text(
            'Захиалгын мэдээлэл',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Трак код болон барааны мэдээллээ оруулна уу.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          _FieldLabel(label: 'Трак код'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _trackingController,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              TextInputFormatter.withFunction(
                (oldValue, newValue) =>
                    newValue.copyWith(text: newValue.text.toUpperCase()),
              ),
            ],
            decoration: _inputDecoration(
              hintText: 'Жишээ: UBC-202612-001',
              prefixIcon: Icons.qr_code_2_rounded,
            ),
            validator: (value) {
              final normalized = (value ?? '').toUpperCase().replaceAll(
                RegExp('[^A-Z0-9]'),
                '',
              );
              return normalized.length >= 8 && normalized.length <= 20
                  ? null
                  : 'Трак код 8-20 латин үсэг, цифр байна.';
            },
          ),
          const SizedBox(height: 18),
          _FieldLabel(label: 'Барааны тайлбар'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              hintText: 'Жишээ: Өвлийн хүрэм',
              prefixIcon: Icons.inventory_2_outlined,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Барааны тайлбараа оруулна уу.'
                : null,
          ),
          const SizedBox(height: 20),
          const _FieldLabel(label: 'Дэлгүүр'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 9,
            runSpacing: 8,
            children: [
              for (final store in ['Taobao', '1688', 'Pinduoduo'])
                ChoiceChip(
                  label: Text(store),
                  selected: _store == store,
                  onSelected: (_) => setState(() => _store = store),
                  selectedColor: AppColors.cobalt,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _store == store
                        ? AppColors.cobalt
                        : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: _store == store ? Colors.white : AppColors.obsidian,
                    fontWeight: FontWeight.w600,
                  ),
                  showCheckmark: false,
                ),
            ],
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _saving ? null : _saveParcel,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_rounded),
              label: const Text('Ачаа бүртгэх'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShippingCalculatorTab extends StatefulWidget {
  const _ShippingCalculatorTab();

  @override
  State<_ShippingCalculatorTab> createState() => _ShippingCalculatorTabState();
}

class _ShippingCalculatorTabState extends State<_ShippingCalculatorTab> {
  double _weightKg = 0.5;
  double _volumeM3 = 0;

  @override
  Widget build(BuildContext context) {
    final fee = calculateShippingFee(weightKg: _weightKg, volumeM3: _volumeM3);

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
          'Жин болон эзлэхүүнээ тохируулна уу.',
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
        const SizedBox(height: 22),
        _SliderHeading(
          label: 'Эзлэхүүн',
          value: '${_volumeM3.toStringAsFixed(1)} м³',
        ),
        Slider(
          value: _volumeM3,
          min: 0,
          max: 2,
          divisions: 20,
          label: '${_volumeM3.toStringAsFixed(1)} м³',
          onChanged: (value) => setState(() => _volumeM3 = value),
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
                'Тооцоолол нь жин болон эзлэхүүний аль өндөр үнээр бодогдоно.',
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _SliderHeading extends StatelessWidget {
  const _SliderHeading({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.cobalt, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

InputDecoration _inputDecoration({
  required String hintText,
  required IconData prefixIcon,
}) {
  return InputDecoration(
    hintText: hintText,
    prefixIcon: Icon(prefixIcon, size: 20),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.cobalt, width: 1.5),
    ),
  );
}

String _formatMnt(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(',');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}
