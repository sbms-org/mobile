import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/constants/app_constants.dart';
import 'package:servicebook/core/providers/cart_provider.dart';
import 'package:servicebook/core/providers/address_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servicebook/core/api/order_api.dart';
import 'package:servicebook/core/api/seller_payment_methods_api.dart';
import 'package:servicebook/core/models/address_model.dart';
import 'package:servicebook/core/providers/order_provider.dart';
import 'package:servicebook/features/profile/presentation/pages/shipping_address_page.dart';
import 'package:servicebook/features/cart/presentation/widgets/payment_method_selector.dart';
import 'package:servicebook/features/cart/presentation/widgets/manual_payment_details.dart';
import 'package:servicebook/features/cart/presentation/widgets/receipt_upload_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:servicebook/core/utils/logger.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  File? _prescriptionFile;
  bool _isProcessing = false;
  List<Map<String, dynamic>> _paymentMethods = [];
  String? _selectedMethodId;
  String? _receiptUrl;
  String? _sellerId;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    final sellerId = cart.first.product.sellerId;

    setState(() => _sellerId = sellerId);

    final api = SellerPaymentMethodsApi(Supabase.instance.client);
    final methods = await api.getSellerPaymentMethods(sellerId);
    if (mounted) {
      setState(() {
        _paymentMethods = methods;
        if (methods.isNotEmpty) {
          final defaultMethod = methods.firstWhere(
            (m) => m['is_default'] == true,
            orElse: () => methods.first,
          );
          _selectedMethodId = defaultMethod['id'];
        }
      });
    }
  }

  Future<void> _pickPrescription() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _prescriptionFile = File(image.path));
    }
  }

  Future<void> _processCheckout() async {
    final user = Supabase.instance.client.auth.currentUser;
    final l10n = L10n.of(context);

    if (user == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.loginRequired),
          content: Text(l10n.loginRequiredDesc),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
              child: Text(l10n.login),
            ),
          ],
        ),
      );
      return;
    }

    final profile = ref.read(profileProvider).value;
    if (profile != null && profile.role == AppConstants.sellerRole) {
      AppToast.error(context, 'Pharmacists cannot place orders.');
      Navigator.pop(context);
      return;
    }

    final cart = ref.read(cartProvider);
    final selectedAddress = ref.read(selectedAddressProvider);

    if (selectedAddress == null) {
      AppToast.error(context, l10n.selectAddressFirst);
      return;
    }

    if (_paymentMethods.isEmpty) {
      AppToast.error(context, 'This pharmacy has no payment methods available.');
      return;
    }

    if (_selectedMethodId == null) {
      AppToast.error(context, 'Please select a payment method.');
      return;
    }

    if (_receiptUrl == null) {
      AppToast.error(context, 'Please upload your payment receipt.');
      return;
    }

    final requiresPrescription = cart.any((item) => item.product.prescriptionRequired);
    if (requiresPrescription && _prescriptionFile == null) {
      AppToast.error(context, l10n.bookingRequestRequiredDesc);
      return;
    }

    setState(() => _isProcessing = true);

    try {
      String? prescriptionUrl;
      if (_prescriptionFile != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final path = 'prescriptions/${user.id}/$fileName';
        await Supabase.instance.client.storage.from('prescriptions').upload(path, _prescriptionFile!);
        prescriptionUrl = Supabase.instance.client.storage.from('prescriptions').getPublicUrl(path);
      }

      final selectedMethod = _paymentMethods.firstWhere((m) => m['id'] == _selectedMethodId);
      final paymentMethod = selectedMethod['method_type'] as String? ?? 'bank_transfer';

      final orderApi = ref.read(orderApiProvider);
      final order = await orderApi.createOrder(
        items: cart,
        shippingAddress: selectedAddress.toJson(),
        shippingCost: 0,
        paymentMethod: paymentMethod,
        prescriptionUrl: prescriptionUrl,
        notes: 'Medical order via App',
      );

      final orderId = order['id'];
      final orderNumber = order['order_number'];

      ref.invalidate(ordersProvider);

      await Supabase.instance.client
          .from('payments')
          .insert({
            'order_id': orderId,
            'payment_method': paymentMethod,
            'amount': cart.fold<double>(0, (sum, item) => sum + (item.product.price * item.quantity)),
            'status': 'receipt_uploaded',
            'receipt_url': _receiptUrl,
            'currency': 'ETB',
          });

      await orderApi.updatePaymentStatus(orderId.toString(), 'receipt_uploaded');

      final supabase = Supabase.instance.client;
      await supabase.from('order_status_history').insert([{
        'order_id': orderId,
        'new_status': 'pending',
        'notes': 'Order placed, payment receipt uploaded',
      }]);

      try {
        final sellerId = _sellerId;
        if (sellerId == null) {
          AppLogger.e('Seller ID is null, cannot send notification');
        } else {
          final sellerData = await supabase
              .from('sellers')
              .select('user_id')
              .eq('id', sellerId)
              .single();

          await supabase.from('notifications').insert({
            'user_id': sellerData['user_id'],
            'type': 'payment',
            'title': 'New Payment Receipt',
            'message': '${profile?.firstName ?? 'A customer'} uploaded a payment receipt for order #$orderNumber.',
            'related_id': orderId,
            'related_type': 'order',
            'data': {'action': 'review_payment'},
          });
        }
      } catch (e) {
        AppLogger.e('Failed to send seller notification: $e');
      }

      ref.read(cartProvider.notifier).clearCart();

      if (mounted) {
        AppToast.success(context, 'Order placed! Wait for payment verification.');
        Navigator.pushReplacementNamed(context, '/payment-success', arguments: {'orderId': orderId, 'orderNumber': orderNumber});
      }
    } catch (e) {
      AppLogger.e('Checkout error: $e');
      if (mounted) {
        AppToast.error(context, 'Checkout failed: $e');
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final l10n = L10n.of(context);
    final total = cart.fold<double>(0, (sum, item) => sum + (item.product.price * item.quantity));
    final requiresPrescription = cart.any((item) => item.product.prescriptionRequired);

    if (!requiresPrescription && _prescriptionFile != null) {
      _prescriptionFile = null;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.checkout, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(l10n.shippingAddress),
            _buildAddressCard(selectedAddress, l10n),
            const SizedBox(height: 32),

            _buildSectionHeader('Payment Method'),
            PaymentMethodSelector(
              methods: _paymentMethods,
              selectedMethodId: _selectedMethodId,
              onSelected: (id) => setState(() => _selectedMethodId = id),
            ),
            const SizedBox(height: 16),

            if (_selectedMethodId != null) ...[
              _buildSectionHeader('Payment Details'),
              ManualPaymentDetails(
                method: _paymentMethods.firstWhere((m) => m['id'] == _selectedMethodId),
              ),
              const SizedBox(height: 16),
              _buildSectionHeader('Upload Payment Receipt'),
              ReceiptUploadWidget(
                onUploadComplete: (url) => setState(() => _receiptUrl = url),
              ),
              const SizedBox(height: 32),
            ],

            _buildSectionHeader(l10n.bookingSummary),
            _buildOrderItems(cart),
            const SizedBox(height: 32),

            if (requiresPrescription) ...[
              _buildSectionHeader(l10n.uploadBookingRequest),
              _buildPrescriptionUpload(),
              const SizedBox(height: 32),
            ],

            _buildTotalSection(total, l10n),
            const SizedBox(height: 48),
            _buildPayButton(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildAddressCard(Address? address, L10n l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: address == null
          ? Column(
              children: [
                const Icon(Iconsax.location_add, size: 40, color: AppColors.primary),
                const SizedBox(height: 12),
                Text(l10n.noAddress, style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ShippingAddressPage()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(l10n.addNew),
                ),
              ],
            )
          : Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.surface,
                  child: Icon(Iconsax.location, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        address.fullName,
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        address.addressLine1,
                        style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${address.city}, ${address.country}',
                        style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.edit_2, size: 20, color: AppColors.primary),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ShippingAddressPage()),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildOrderItems(List<CartItem> cart) {
    return Column(
      children: cart.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${item.quantity}x ${item.product.name}',
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(item.product.price * item.quantity).toStringAsFixed(2)} ETB',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildPrescriptionUpload() {
    final l10n = L10n.of(context);
    return GestureDetector(
      onTap: _pickPrescription,
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: _prescriptionFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.file(_prescriptionFile!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.cloud_plus, color: AppColors.primary, size: 32),
                  const SizedBox(height: 8),
                  Text(l10n.uploadBookingRequest, style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }

  Widget _buildTotalSection(double total, L10n l10n) {
    return Column(
      children: [
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.total, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${total.toStringAsFixed(2)} ETB', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
      ],
    );
  }

  Widget _buildPayButton(L10n l10n) {
    return SizedBox(
      height: 64,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : _processCheckout,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
        child: _isProcessing
            ? const CircularProgressIndicator(color: Colors.white)
            : Text('Place Order', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
