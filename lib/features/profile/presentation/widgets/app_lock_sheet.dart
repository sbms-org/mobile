import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:pinput/pinput.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/providers/app_lock_provider.dart';
import 'package:servicebook/core/providers/security_settings_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';

enum LockSheetMode { set, change, remove }

class AppLockSheet extends ConsumerStatefulWidget {
  const AppLockSheet({super.key});

  @override
  ConsumerState<AppLockSheet> createState() => _AppLockSheetState();
}

class _AppLockSheetState extends ConsumerState<AppLockSheet> {
  LockSheetMode _mode = LockSheetMode.set;
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  final _focusNode1 = FocusNode();
  final _focusNode2 = FocusNode();
  final _focusNode3 = FocusNode();
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(securitySettingsProvider).value;
    if (settings != null && settings.appLockPin != null) {
      _mode = settings.appLockEnabled ? LockSheetMode.change : LockSheetMode.set;
    }
  }

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    _focusNode1.dispose();
    _focusNode2.dispose();
    _focusNode3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final settings = ref.watch(securitySettingsProvider).value;
    final hasPin = settings?.appLockPin != null;
    final isEnabled = settings?.appLockEnabled ?? false;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _getTitle(l10n),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              l10n.pinInfo,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_mode == LockSheetMode.change || _mode == LockSheetMode.remove)
            _buildPinField(l10n.enterCurrentPin, _currentPinController, _focusNode1),
          if (_mode != LockSheetMode.remove) ...[
            _buildPinField(
              _mode == LockSheetMode.set ? l10n.enterPin : l10n.enterNewPin,
              _newPinController,
              _focusNode2,
            ),
            const SizedBox(height: 12),
            _buildPinField(l10n.confirmPin, _confirmPinController, _focusNode3),
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: GoogleFonts.poppins(
                  color: Colors.red.shade600,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      l10n.cancel,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.saveChanges,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ],
            ),
          ),
          if (hasPin && isEnabled) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _mode = LockSheetMode.remove;
                  _error = null;
                });
              },
              icon: const Icon(Iconsax.trash, size: 16, color: Colors.red),
              label: Text(
                l10n.removePin,
                style: GoogleFonts.poppins(color: Colors.red, fontWeight: FontWeight.w500),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _getTitle(L10n l10n) {
    switch (_mode) {
      case LockSheetMode.set:
        return l10n.setPin;
      case LockSheetMode.change:
        return l10n.changePin;
      case LockSheetMode.remove:
        return l10n.removePin;
    }
  }

  Widget _buildPinField(String label, TextEditingController controller, FocusNode focusNode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Pinput(
            controller: controller,
            focusNode: focusNode,
            length: 4,
            keyboardType: TextInputType.number,
            obscureText: true,
            obscuringCharacter: '●',
            pinAnimationType: PinAnimationType.fade,
            mainAxisAlignment: MainAxisAlignment.center,
            defaultPinTheme: PinTheme(
              width: 56,
              height: 64,
              textStyle: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
            ),
            focusedPinTheme: PinTheme(
              width: 56,
              height: 64,
              textStyle: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            submittedPinTheme: PinTheme(
              width: 56,
              height: 64,
              textStyle: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final l10n = L10n.of(context);
    final notifier = ref.read(appLockProvider.notifier);
    final settingsNotifier = ref.read(securitySettingsProvider.notifier);

    if (_mode == LockSheetMode.remove) {
      final currentPin = _currentPinController.text;
      if (currentPin.length != 4) {
        setState(() => _error = l10n.pinMustBe4Digits);
        return;
      }
      final currentHash = await notifier.hashPin(currentPin);
      final storedHash = ref.read(securitySettingsProvider).value?.appLockPin;
      if (currentHash != storedHash) {
        setState(() => _error = l10n.wrongPin);
        return;
      }

      setState(() => _isSubmitting = true);
      await settingsNotifier.removeAppLockPin();
      await notifier.clearLocalPin();
      notifier.resetFailedAttempts();
      setState(() => _isSubmitting = false);

      if (mounted) {
        Navigator.pop(context);
        AppToast.success(context, l10n.pinRemoved);
      }
      return;
    }

    final newPin = _newPinController.text;
    final confirmPin = _confirmPinController.text;

    if (newPin.length != 4 || confirmPin.length != 4) {
      setState(() => _error = l10n.pinMustBe4Digits);
      return;
    }

    if (newPin != confirmPin) {
      setState(() => _error = l10n.pinMismatch);
      return;
    }

    if (_mode == LockSheetMode.change) {
      final currentPin = _currentPinController.text;
      if (currentPin.length != 4) {
        setState(() => _error = l10n.pinMustBe4Digits);
        return;
      }
      final currentHash = await notifier.hashPin(currentPin);
      final storedHash = ref.read(securitySettingsProvider).value?.appLockPin;
      if (currentHash != storedHash) {
        setState(() => _error = l10n.wrongPin);
        return;
      }
    }

    setState(() => _isSubmitting = true);
    final hashedPin = await notifier.hashPin(newPin);
    await settingsNotifier.setAppLockPin(hashedPin);
    notifier.resetFailedAttempts();
    setState(() => _isSubmitting = false);

    if (mounted) {
      Navigator.pop(context);
      AppToast.success(
        context,
        _mode == LockSheetMode.set ? l10n.pinSetSuccessfully : l10n.pinChanged,
      );
    }
  }
}
