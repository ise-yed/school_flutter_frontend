import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_flutter_frontend/core/widgets/notification_bell_button.dart';
import 'package:school_flutter_frontend/features/operations/bloc/operations_bloc.dart';
import 'package:school_flutter_frontend/features/profile/bloc/profile_bloc.dart';
import 'package:school_flutter_frontend/features/root/root_screen.dart';
import 'package:school_flutter_frontend/features/schools/bloc/schools_bloc.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';

/// پاک‌سازی کامل وضعیت تمام BLoCهای ریشه، تب فعال و بج اعلان‌ها هنگام Logout یا خطای 401
void resetAllSessionState(BuildContext context) {
  unreadNotificationsCount.value = 0;
  currentIndex.value = 0;

  context.read<SchoolsBloc>().add(ResetSchoolsBlocEvent());
  context.read<StudentsBloc>().add(ResetStudentsBlocEvent());
  context.read<OperationsBloc>().add(ResetOperationsBlocEvent());
  context.read<ProfileBloc>().add(ResetProfileBlocEvent());
}
