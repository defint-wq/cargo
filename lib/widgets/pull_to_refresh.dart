import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/parcel_provider.dart';

/// Доош татахад захиалгуудыг дахин уншина. [child] нь scroll хийдэг байх ёстой.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({required this.child, super.key});

  final Widget child;

  /// Scroll хийдэггүй агуулгыг (хоосон, алдааны дэлгэц) татаж болдог болгоно.
  static Widget fill(Widget child) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await context.read<ParcelProvider>().refresh();
        } catch (error) {
          debugPrint('[refresh] алдаа: $error');
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Шинэчилж чадсангүй. Дахин оролдоно уу.'),
            ),
          );
        }
      },
      child: child,
    );
  }
}
