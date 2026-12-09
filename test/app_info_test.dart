import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:servicebook/core/services/app_info.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'ServiceBook',
      packageName: 'com.sbms.mobile',
      version: '3.4.5',
      buildNumber: '42',
      buildSignature: '',
    );
  });

  test(
    'reads the version and build number from the platform metadata',
    () async {
      await AppInfo.load();

      expect(AppInfo.version, '3.4.5');
      expect(AppInfo.buildNumber, '42');
      expect(AppInfo.displayName, 'ServiceBook 3.4.5');
    },
  );

  test('falls back to the app name when no version is available', () async {
    PackageInfo.setMockInitialValues(
      appName: 'ServiceBook',
      packageName: 'com.sbms.mobile',
      version: '',
      buildNumber: '',
      buildSignature: '',
    );

    await AppInfo.load();

    expect(AppInfo.displayName, 'ServiceBook');
  });
}
