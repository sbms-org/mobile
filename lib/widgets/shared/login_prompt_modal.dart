import 'package:flutter/material.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/routes/app_routes.dart';

class LoginPromptModal {
  static void show(
    BuildContext context, {
    required String message,
    bool allowGuestContinue = false,
    VoidCallback? onGuestContinue,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.account_circle,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            
            // Message
            Text(
              message,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Sign In Button (Primary)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, AppRoutes.login);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Sign In',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // Create Account Button (Secondary)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(context, AppRoutes.register);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Create Account',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
            // Continue as Guest Button (conditional)
            if (allowGuestContinue) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onGuestContinue?.call();
                },
                child: const Text(
                  'Continue as Guest',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  // Context-specific helper methods
  static void showForCart(BuildContext context) {
    show(
      context,
      message: 'You need to sign in to add items to cart. Please sign in or create an account.',
      allowGuestContinue: false,
    );
  }
  
  static void showForWishlist(BuildContext context) {
    show(
      context,
      message: 'You need to sign in to save items to your wishlist. Please sign in or create an account.',
      allowGuestContinue: false,
    );
  }
  
  static void showForOrders(BuildContext context) {
    show(
      context,
      message: 'You need to sign in to view your orders. Please sign in or create an account.',
      allowGuestContinue: false,
    );
  }
  
  static void showForCheckout(BuildContext context) {
    show(
      context,
      message: 'You need to sign in to proceed with checkout. Please sign in or create an account.',
      allowGuestContinue: false,
    );
  }
}