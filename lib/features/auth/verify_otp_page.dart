import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/auth_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/notification_service.dart';
import '../../main.dart';
import '../../widgets/common.dart';

enum OtpMode { register, reset }

class VerifyOtpPage extends StatefulWidget {
  final OtpMode mode;
  final String destination;
  final String challengeId;
  final String channel;

  const VerifyOtpPage({
    super.key,
    required this.mode,
    required this.destination,
    required this.challengeId,
    required this.channel,
  });

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (code.length != 6) {
      showAppSnack(context, 'Enter the 6-digit code', error: true);
      return;
    }
    if (widget.mode == OtpMode.reset && _password.text.length < 12) {
      showAppSnack(context, 'Use at least 12 characters for the new password',
          error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      if (widget.mode == OtpMode.register) {
        final auth = AuthScope.of(context, listen: false);
        final ok = await auth.verifyLoginOtp(widget.challengeId, code);
        if (!ok) {
          if (mounted) {
            showAppSnack(context, auth.error ?? 'Invalid code', error: true);
          }
          return;
        }
        if (!mounted) return;
        await NotificationService.initialise();
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        await AuthApi.instance.resetPassword(
          destination: widget.destination,
          challengeId: widget.challengeId,
          code: code,
          newPassword: _password.text,
        );
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
        showAppSnack(context, 'Password updated. You can sign in now.');
      }
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReset = widget.mode == OtpMode.reset;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(isReset ? 'Reset password' : 'Verify your account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHeader(
                title: isReset ? 'Choose a new password' : 'Check your messages',
                subtitle:
                    'We sent a 6-digit code to ${widget.destination} by ${widget.channel == 'email' ? 'email' : 'SMS'}.',
              ),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  letterSpacing: 12,
                  fontWeight: FontWeight.w700,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: '••••••',
                ),
              ),
              const SizedBox(height: 8),
              if (isReset) ...[
                TextField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'New password',
                    helperText: 'At least 12 characters',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              const SizedBox(height: 12),
              PrimaryButton(
                label: isReset ? 'Reset password' : 'Verify and continue',
                loading: _busy,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  isReset
                      ? 'Codes expire after 10 minutes.'
                      : 'Registration is only complete after verification.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
