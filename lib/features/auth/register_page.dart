import 'package:flutter/material.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../main.dart';
import '../../widgets/common.dart';
import 'verify_otp_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _password = TextEditingController();
  String _accountType = 'client';
  DateTime? _dateOfBirth;
  bool _obscure = true;
  bool _contactIsEmail = false;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      helpText: 'Date of birth',
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _submit() async {
    final auth = AuthScope.of(context, listen: false);
    auth.clearError();
    if (!_formKey.currentState!.validate()) return;
    if (_accountType == 'provider' && _dateOfBirth == null) {
      showAppSnack(context, 'Providers must confirm they are 18 or older',
          error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    final contact = _contact.text.trim();
    final challenge = await auth.register(
      accountType: _accountType,
      fullName: _name.text.trim(),
      password: _password.text,
      phone: _contactIsEmail ? null : contact,
      email: _contactIsEmail ? contact : null,
      dateOfBirth: _dateOfBirth?.toIso8601String().split('T').first,
    );
    if (!mounted) return;
    if (challenge == null) {
      showAppSnack(context, auth.error ?? 'Could not create the account',
          error: true);
      return;
    }
    final challengeId = challenge['otp_challenge_id']?.toString();
    if (challengeId == null) {
      showAppSnack(context, 'Missing verification challenge', error: true);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerifyOtpPage(
          mode: OtpMode.register,
          destination: contact,
          challengeId: challengeId,
          channel: _contactIsEmail ? 'email' : 'sms',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text('Create account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthHeader(
                  title: 'Join ServiceBook',
                  subtitle:
                      'Clients book verified providers. Providers publish services and manage bookings.',
                ),
                AuthErrorBanner(message: auth.error),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      _RoleTab(
                        label: 'Client',
                        icon: Icons.search,
                        selected: _accountType == 'client',
                        onTap: () => setState(() => _accountType = 'client'),
                      ),
                      _RoleTab(
                        label: 'Provider',
                        icon: Icons.handyman_outlined,
                        selected: _accountType == 'provider',
                        onTap: () => setState(() => _accountType = 'provider'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Enter your full name'
                          : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Phone')),
                          ButtonSegment(value: true, label: Text('Email')),
                        ],
                        selected: {_contactIsEmail},
                        onSelectionChanged: (value) {
                          setState(() {
                            _contactIsEmail = value.first;
                            _contact.clear();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _contact,
                  keyboardType: _contactIsEmail
                      ? TextInputType.emailAddress
                      : TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: _contactIsEmail ? 'Email address' : 'Phone number',
                    prefixIcon: Icon(
                      _contactIsEmail
                          ? Icons.mail_outline
                          : Icons.phone_outlined,
                    ),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return _contactIsEmail
                          ? 'Enter your email'
                          : 'Enter your phone number';
                    }
                    if (_contactIsEmail && !text.contains('@')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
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
                  validator: (value) {
                    if (value == null || value.length < 12) {
                      return 'Use at least 12 characters';
                    }
                    return null;
                  },
                ),
                if (_accountType == 'provider') ...[
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(16),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date of birth',
                        prefixIcon: Icon(Icons.cake_outlined),
                        suffixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(
                        _dateOfBirth == null
                            ? 'Select your date of birth'
                            : '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}',
                        style: TextStyle(
                          color: _dateOfBirth == null
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Providers must be at least 18 years old.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Create account',
                  loading: auth.busy,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                const Text(
                  'By continuing you accept the ServiceBook terms of service and privacy policy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
