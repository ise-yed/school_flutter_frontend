import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/operations_models.dart';

class NotificationDeliveryCard extends StatelessWidget {
  final NotificationDeliveryModel delivery;

  const NotificationDeliveryCard({
    super.key,
    required this.delivery,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: theme.colorScheme.surfaceDim,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${delivery.channel.toUpperCase()} • گیرنده: ${delivery.recipient} (${delivery.subject})',
              style: theme.textTheme.bodySmall,
            ),
          ),
          Text(
            delivery.status,
            style: theme.textTheme.titleSmall?.copyWith(
              color: delivery.status == 'sent'
                  ? AppColors.green
                  : AppColors.yellow,
            ),
          ),
        ],
      ),
    );
  }
}
