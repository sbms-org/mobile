import 'package:flutter/material.dart';

import '../../core/auth/auth_api.dart';
import '../../core/constants/app_colors.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'verify_otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _destination = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final destination = _destination.text.trim();
    if (destination.isEmpty) {
      showAppSnack(context, 'Enter your phone or email', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await AuthApi.instance.forgotPassword(destination);
      final challengeId = data['otp_challenge_id']?.toString();
      if (!mounted) return;
      if (challengeId == null) {
        showAppSnack(
          context,
          data['message']?.toString() ??
              'If the account exists, a reset code will be sent.',
        );
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyOtpPage(
            mode: OtpMode.reset,
            destination: destination,
            challengeId: challengeId,
            channel: destination.contains('@') ? 'email' : 'sms',
          ),
        ),
      );
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text('Forgot password'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthHeader(
                title: 'Reset your password',
                subtitle:
                    'Enter the phone number or email on your account and we will send a one-time code.',
              ),
              TextField(
                controller: _destination,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Phone or email',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Send code',
                loading: _busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
