part of 'profile_bloc.dart';

@immutable
sealed class ProfileState {}

final class ProfileInitial extends ProfileState {}

/// -------------------- Get Current User --------------------
class GetCurrentUserLoading extends ProfileState {}

class GetCurrentUserSuccess extends ProfileState {
  final UserModel user;

  GetCurrentUserSuccess(this.user);
}

class GetCurrentUserError extends ProfileState {
  final String message;
  final AppErrorCode? errorCode;

  GetCurrentUserError(this.message, {this.errorCode});
}

/// -------------------- Edit Profile --------------------
class EditProfileLoading extends ProfileState {}

class EditProfileSuccess extends ProfileState {
  final UserModel user;

  EditProfileSuccess(this.user);
}

class EditProfileError extends ProfileState {
  final String message;

  EditProfileError(this.message);
}

/// -------------------- Upload File --------------------
class UploadFileLoading extends ProfileState {
  final int tempId;
  final double progress;

  UploadFileLoading(this.tempId, this.progress);
}

class UploadFileSuccess extends ProfileState {
  final int tempId;
  final String fileName;

  UploadFileSuccess({required this.tempId, required this.fileName});
}

class UploadFileError extends ProfileState {
  final int tempId;
  final String message;

  UploadFileError({required this.tempId, required this.message});
}

/// -------------------- Notifications --------------------
class NotificationDataLoadingState extends ProfileState {}

class NotificationDataSuccessState extends ProfileState {
  final NotificationModel? notificationModel;

  NotificationDataSuccessState(this.notificationModel);
}

class NotificationDataFailedState extends ProfileState {
  final String message;

  NotificationDataFailedState(this.message);
}

class MarkNotificationAsReadSuccessState extends ProfileState {
  final NotificationDoc notification;

  MarkNotificationAsReadSuccessState({required this.notification});
}

class MarkAllNotificationsAsReadSuccessState extends ProfileState {
  final int count;

  MarkAllNotificationsAsReadSuccessState({required this.count});
}
