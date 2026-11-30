import 'package:servicebook/core/api/auth_api.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicebook/widgets/shared/curved_header.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'root_page.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    final l10n = L10n.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final isSignUp = _tabController.index == 1;

    if (email.isEmpty || password.isEmpty) {
      AppToast.error(context, l10n.fillAllFields);
      return;
    }

    if (isSignUp) {
      if (password != _confirmPasswordController.text.trim()) {
        AppToast.error(context, l10n.passwordsDoNotMatch);
        return;
      }
      if (password.length < 6) {
        AppToast.error(context, l10n.passwordTooShort);
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final authApi = ref.read(authApiProvider);
      final Map<String, dynamic> response;

      if (isSignUp) {
        response = await authApi.signUpWithEmailPassword(email, password);
      } else {
        response = await authApi.signInWithEmailPassword(email, password);
      }

      if (!mounted) return;

      if (response['success']) {
        // Check if user is admin - admins cannot use the mobile app
        final supabase = Supabase.instance.client;
        final currentUser = supabase.auth.currentUser;
        if (currentUser != null) {
          final profileData = await supabase
              .from('profiles')
              .select('role')
              .eq('id', currentUser.id)
              .maybeSingle();

          if (profileData != null && profileData['role'] == 'admin') {
            await supabase.auth.signOut();
            if (mounted) {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Access Denied'),
                  content: const Text('Admins must use the admin web portal.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }
            setState(() => _isLoading = false);
            return;
          }
        }

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const RootPage()),
          (route) => false,
        );
      } else {
        AppToast.error(context, response['message'] ?? 'Authentication failed');
      }
    } catch (e) {
      if (mounted) AppToast.error(context, l10n.genericError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CurvedSection(height: 160),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('assets/images/light.png', height: 70),
                  Text(
                    _tabController.index == 0 ? l10n.login : l10n.signUp,
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // Modern Custom Toggle
                  Container(
                    height: 54,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(27),
                    ),
                    child: Stack(
                      children: [
                        // Sliding Background
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          alignment: _tabController.index == 0
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: FractionallySizedBox(
                            widthFactor: 0.5,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(23),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Tab Labels
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  _tabController.animateTo(0);
                                  setState(() {});
                                },
                                behavior: HitTestBehavior.opaque,
                                child: Center(
                                  child: Text(
                                    l10n.login,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _tabController.index == 0
                                          ? AppColors.primary
                                          : Colors.grey[500],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  _tabController.animateTo(1);
                                  setState(() {});
                                },
                                behavior: HitTestBehavior.opaque,
                                child: Center(
                                  child: Text(
                                    l10n.signUp,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _tabController.index == 1
                                          ? AppColors.primary
                                          : Colors.grey[500],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Email Field
                  _buildTextField(
                    controller: _emailController,
                    label: l10n.email,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  _buildTextField(
                    controller: _passwordController,
                    label: l10n.password,
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),

                  if (_tabController.index == 1) ...[
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _confirmPasswordController,
                      label: l10n.confirmPassword,
                      icon: Icons.lock_reset,
                      obscureText: _obscurePassword,
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Auth Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleAuth,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _tabController.index == 0
                                ? l10n.login
                                : l10n.signUp,
                          ),
                  ),

                  const SizedBox(height: 32),

                  // OAuth Divider
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(l10n.orContinueWith),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Social Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _SocialAuthButton(
                          iconPath: 'assets/images/google_logo.png',
                          label: 'Google',
                          onPressed: () async {
                            setState(() => _isLoading = true);
                            final result = await ref
                                .read(authApiProvider)
                                .signInWithGoogle();
                            if (!mounted) return;
                            setState(() => _isLoading = false);
                            if (result['success'] == true) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const RootPage(),
                                ),
                                (route) => false,
                              );
                            } else {
                              AppToast.error(
                                context,
                                result['message'] ??
                                    'Google sign-in failed',
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _SocialAuthButton(
                          iconPath: 'assets/images/apple_logo.png',
                          label: 'Apple',
                          onPressed: () =>
                              ref.read(authApiProvider).signInWithApple(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // Navigate to Pharmacist Registration
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RootPage(initialIndex: 3), // Navigate to profile then registration
                          ),
                        );
                      },
                      child: Text(
                        'Are you a Pharmacist? Become a Seller',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }
}

class _SocialAuthButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onPressed;

  const _SocialAuthButton({
    required this.iconPath,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            iconPath,
            height: 24,
            errorBuilder: (context, error, stackTrace) => Icon(
              label == 'Google' ? Icons.g_mobiledata : Icons.apple,
              size: 24,
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}
