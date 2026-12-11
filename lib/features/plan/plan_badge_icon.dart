import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'plan_notifier.dart';

class PlanBadgeIcon extends StatelessWidget {
  const PlanBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<PlanNotifier, int>((n) => n.pendingCount);
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: const Icon(Icons.calendar_month),
    );
  }
}
