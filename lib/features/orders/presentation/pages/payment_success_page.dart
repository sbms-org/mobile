import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/services/payment_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:servicebook/core/utils/logger.dart';
import 'package:servicebook/features/auth/presentation/pages/root_page.dart';

class PaymentSuccessPage extends StatefulWidget {
  const PaymentSuccessPage({super.key});

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  bool _isVerifying = true;
  String? _txRef;
  String? _orderId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // In a real scenario, we'd pass these or extract from URL if using web
    // For now, we'll try to find the latest pending order for the user
    _verifyLatestPayment();
  }

  Future<void> _verifyLatestPayment() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isVerifying = false);
        return;
      }

      // Get the latest pending order from this user
      final orderResponse = await Supabase.instance.client
          .from('orders')
          .select()
          .eq('user_id', user.id)
          .eq('payment_status', 'pending')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (orderResponse == null) {
        AppLogger.i('No pending orders found for verification.');
        if (mounted) setState(() => _isVerifying = false);
        return;
      }

      final order = orderResponse;
      _orderId = order['id'];
      
      // Look for the payment record to get tx_ref
      final paymentResponse = await Supabase.instance.client
          .from('payments')
          .select('chapa_tx_ref')
          .eq('order_id', _orderId as Object)
          .maybeSingle();
      
      if (paymentResponse == null) {
        AppLogger.i('No payment record found for order $_orderId.');
        if (mounted) setState(() => _isVerifying = false);
        return;
      }

      _txRef = paymentResponse['chapa_tx_ref'];

      if (_txRef != null) {
        final chapaService = ChapaService();
        final isVerified = await chapaService.verifyPayment(_txRef!);

        if (isVerified) {
          // Update order status in Supabase
          await Supabase.instance.client.from('orders').update({
            'payment_status': 'paid',
            'order_status': 'confirmed',
            'paid_at': DateTime.now().toIso8601String(),
          }).eq('id', _orderId as Object);

          AppLogger.i('Order $_orderId marked as paid via manual verification');
        }
      }
    } catch (e) {
      AppLogger.e('Auto-verification failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              if (_isVerifying)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Verifying payment...'),
                  ],
                )
              else ...[
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.tick_circle,
                    color: AppColors.primary,
                    size: 80,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Payment Successful!',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your order has been placed successfully and is being prepared by the pharmacy.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : () {
                    Navigator.pushAndRemoveUntil(
                      context, 
                      MaterialPageRoute(
                        builder: (_) => const RootPage(initialIndex: 3),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Track My Order',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _isVerifying ? null : () {
                  Navigator.pushAndRemoveUntil(
                    context, 
                    MaterialPageRoute(
                      builder: (_) => const RootPage(initialIndex: 0),
                    ),
                    (route) => false,
                  );
                },
                child: Text(
                  'Back to Home',
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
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
