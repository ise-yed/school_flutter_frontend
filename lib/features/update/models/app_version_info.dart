class AppVersionInfo {
  final String versionName;
  final int versionCode;
  final String? apkDownloadUrl;
  final String releaseNotes;
  final bool isForceUpdate;

  const AppVersionInfo({
    required this.versionName,
    required this.versionCode,
    this.apkDownloadUrl,
    required this.releaseNotes,
    required this.isForceUpdate,
  });

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) {
    return AppVersionInfo(
      versionName: json['version_name'] as String? ?? '1.0.0',
      versionCode: json['version_code'] as int? ?? 1,
      apkDownloadUrl: json['apk_download_url'] as String?,
      releaseNotes: json['release_notes'] as String? ?? '',
      isForceUpdate: json['is_force_update'] as bool? ?? false,
    );
  }
}
