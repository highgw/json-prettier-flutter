import 'package:package_info_plus/package_info_plus.dart';

abstract final class AppInfo {
  static String _version = '';
  static String get version => _version;

  static String _buildNumber = '';
  static String get buildNumber => _buildNumber;

  static String _appName = '';
  static String get appName => _appName;

  static String _packageName = '';
  static String get packageName => _packageName;

  static const String dev = 'hie2gw';
  static const String repositoryUrl =
      'https://github.com/highgw/json-prettier-flutter';

  static Future<void> init() async {
    final info = await PackageInfo.fromPlatform();
    _version = info.version;
    _buildNumber = info.buildNumber;
    _appName = info.appName;
    _packageName = info.packageName;
  }
}
