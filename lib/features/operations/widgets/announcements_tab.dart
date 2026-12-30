import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';

import '../bloc/operations_bloc.dart';
import '../models/operations_models.dart';
import 'announcement_card.dart';
import 'notification_delivery_card.dart';

class AnnouncementsTab extends StatelessWidget {
  final List<AnnouncementModel> announcements;
  final List<NotificationDeliveryModel> deliveries;
  final VoidCallback onAddNew;
  final VoidCallback onRetry;

  const AnnouncementsTab({
    super.key,
    required this.announcements,
    required this.deliveries,
    required this.onAddNew,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_announcement',
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        onPressed: onAddNew,
        icon: const Icon(Icons.campaign_rounded),
        label: const Text('اعلان جدید'),
      ),
      body: BlocBuilder<OperationsBloc, OperationsState>(
        buildWhen: (previous, current) =>
            current is AnnouncementsLoadingState ||
            current is AnnouncementsSuccessState ||
            current is AnnouncementsFailedState,
        builder: (context, state) {
          if (state is AnnouncementsLoadingState && announcements.isEmpty) {
            return GlobalLoadingSection();
          }
          if (state is AnnouncementsFailedState && announcements.isEmpty) {
            return GlobalErrorSection(message: state.message, onRetry: onRetry);
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 88.h),
            children: [
              Text(
                'اعلان‌های ارسال‌شده',
                style: theme.textTheme.headlineMedium,
              ),
              SizedBox(height: 8.h),
              if (announcements.isEmpty)
                Text(
                  'هنوز اعلانی ثبت نشده است.',
                  style: theme.textTheme.bodySmall,
                )
              else
                ...announcements.map(
                  (ann) => AnnouncementCard(announcement: ann),
                ),
              // SizedBox(height: 20.h),
              // Text(
              //   'لاگ وضعیت ارسال پیامک و پوش (Celery)',
              //   style: theme.textTheme.headlineMedium,
              // ),
              // SizedBox(height: 8.h),
              // if (deliveries.isEmpty)
              //   Text(
              //     'لاگ ارسالی ثبت نشده است.',
              //     style: theme.textTheme.bodySmall,
              //   ),
              // else
              //   ...deliveries
              //       .take(15)
              //       .map(
              //         (d) => NotificationDeliveryCard(delivery: d),
              //       ),
            ],
          );
        },
      ),
    );
  }
}
