import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/services/device_service.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class DeviceInfoPage extends ConsumerStatefulWidget {
  const DeviceInfoPage({super.key});

  @override
  ConsumerState<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends ConsumerState<DeviceInfoPage> {
  String _appVersion = '--';
  String _deviceModel = '--';
  String _osVersion = '--';
  String _cacheSize = '--';

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final deviceInfo = DeviceInfoPlugin();
      String model = '--';
      String os = '--';

      if (Theme.of(context).platform == TargetPlatform.android) {
        final android = await deviceInfo.androidInfo;
        model = '${android.brand} ${android.model}';
        os = 'Android ${android.version.release}';
      } else if (Theme.of(context).platform == TargetPlatform.iOS) {
        final ios = await deviceInfo.iosInfo;
        model = '${ios.name} ${ios.model}';
        os = 'iOS ${ios.systemVersion}';
      }

      final deviceService = ref.read(deviceServiceProvider);
      final cache = await deviceService.getCacheSize();

      if (mounted) {
        setState(() {
          _appVersion = '${info.version}+${info.buildNumber}';
          _deviceModel = model;
          _osVersion = os;
          _cacheSize = cache;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    final items = [
      _InfoItem(l10n.appVersion, _appVersion, Iconsax.code),
      _InfoItem(l10n.deviceModel, _deviceModel, Iconsax.mobile),
      _InfoItem(l10n.osVersion, _osVersion, Iconsax.monitor),
      _InfoItem(l10n.cacheSize, _cacheSize, Iconsax.cloud),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.deviceInfoTitle,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: AppColors.primary, size: 20),
              ),
              title: Text(
                item.label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Text(
                item.value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  final IconData icon;

  const _InfoItem(this.label, this.value, this.icon);
}
