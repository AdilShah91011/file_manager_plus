class AppConstants {
  AppConstants._();

  // Storage thresholds
  static const double storageWarningThreshold = 0.85; // 85% used -> warning

  // File categories
  static const List<String> imageExtensions = [
    'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic', 'heif', 'tiff', 'svg',
  ];
  static const List<String> audioExtensions = [
    'mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a', 'wma', 'opus', 'aiff',
  ];
  static const List<String> videoExtensions = [
    'mp4', 'mkv', 'avi', 'mov', 'wmv', 'flv', 'webm', '3gp', 'm4v', 'ts',
  ];
  static const List<String> documentExtensions = [
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'rtf',
    'odt', 'ods', 'odp', 'csv', 'html', 'htm', 'xml', 'json',
  ];
  static const List<String> archiveExtensions = [
    'zip', 'rar', '7z', 'tar', 'gz', 'bz2', 'xz', 'cab',
  ];
  static const List<String> apkExtensions = ['apk', 'aab', 'xapk'];

  // Large file threshold (10 MB)
  static const int largeFileThresholdBytes = 10 * 1024 * 1024;

  // New files window (days)
  static const int newFilesDays = 7;

  // View modes
  static const String viewList = 'list';
  static const String viewGrid = 'grid';
  static const String viewDetail = 'detail';

  // Sort options
  static const String sortName = 'name';
  static const String sortSize = 'size';
  static const String sortDate = 'date';
  static const String sortType = 'type';

  // SharedPrefs keys
  static const String prefViewMode = 'pref_view_mode';
  static const String prefSortBy = 'pref_sort_by';
  static const String prefSortAsc = 'pref_sort_asc';
  static const String prefShowHidden = 'pref_show_hidden';
  static const String prefUseBin = 'pref_use_bin';
  static const String prefShowHistory = 'pref_show_history';
  static const String prefDateFormat = 'pref_date_format';
  static const String prefFavorites = 'pref_favorites';
  static const String prefHistory = 'pref_history';
  static const String prefCloudLocations = 'pref_cloud_locations';
  static const String prefRemoteLocations = 'pref_remote_locations';

  // Grid columns
  static const int gridColumnsImages = 3;
  static const int gridColumnsVideos = 3;
  static const int gridColumnsFiles = 4;
}
