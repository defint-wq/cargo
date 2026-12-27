import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/cargo_pricing.dart';
import '../../core/theme.dart';
import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';

part 'add_screen/register_parcel_tab.dart';
part 'add_screen/register_parcel_tab_state.dart';
part 'add_screen/shipping_calculator_tab.dart';
part 'add_screen/shipping_calculator_tab_state.dart';
part 'add_screen/field_label.dart';
part 'add_screen/slider_heading.dart';

double calculateShippingFee({required double weightKg, String studentId = ''}) {
  return calculateCargoShippingFee(
    weightKg: weightKg,
    studentId: studentId,
  ).toDouble();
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
