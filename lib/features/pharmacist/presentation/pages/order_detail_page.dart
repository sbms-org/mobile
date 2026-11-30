import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:servicebook/core/constants/app_colors.dart';
import 'package:servicebook/core/models/order_model.dart';
import 'package:servicebook/core/providers/pharmacist_provider.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PharmacistOrderDetailPage extends ConsumerStatefulWidget {
  final String orderId;

  const PharmacistOrderDetailPage({super.key, required this.orderId});

  @override
  ConsumerState<PharmacistOrderDetailPage> createState() =>
      _PharmacistOrderDetailPageState();
}

class _PharmacistOrderDetailPageState
    extends ConsumerState<PharmacistOrderDetailPage> {
  Order? _order;
  bool _isLoading = true;
  final _notesController = TextEditingController();
  final _trackingController = TextEditingController();
  final _carrierController = TextEditingController();
  String? _selectedStatus;
  String? _selectedPrescriptionStatus;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    final order = await ref
        .read(pharmacistProvider.notifier)
        .loadOrderDetails(widget.orderId);
    if (order != null) {
      setState(() {
        _order = order;
        _isLoading = false;
        _notesController.text = order.notes ?? '';
        _trackingController.text = order.trackingNumber ?? '';
        _carrierController.text = order.carrier ?? '';
        _selectedStatus = order.orderStatus;
        _selectedPrescriptionStatus = order.prescriptionStatus;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _trackingController.dispose();
    _carrierController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final l10n = L10n.of(context);
    if (_order == null) return;

    final updates = {
      'order_status': _selectedStatus,
      'prescription_status': _selectedPrescriptionStatus,
      'notes': _notesController.text,
      'tracking_number': _trackingController.text,
      'carrier': _carrierController.text,
      'updated_at': DateTime.now().toIso8601String(),
    };

    try {
      await ref
          .read(pharmacistProvider.notifier)
          .updateOrder(_order!.id, updates);
      AppToast.success(context, l10n.bookingUpdatedSuccessfully);
      _loadOrder(); // Reload to get fresh data
    } catch (e) {
      AppToast.error(context, '${l10n.failedToUpdateBooking}: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // order details
          PharmacistPageHeader(
            title: l10n.bookingManagement,
            showBackButton: true,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _order == null
                ? _buildErrorState(l10n)
                : _buildContent(l10n),
          ),
        ],
      ),
      bottomNavigationBar: _order != null ? _buildBottomAction(l10n) : null,
    );
  }

  Widget _buildContent(L10n l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(l10n),
          const SizedBox(height: 20),
          _buildCustomerSection(l10n),
          const SizedBox(height: 20),
          _buildPaymentReviewSection(l10n),
          const SizedBox(height: 20),
          _buildPrescriptionSection(l10n),
          const SizedBox(height: 20),
          _buildItemsSection(l10n),
          const SizedBox(height: 20),
          _buildManagementSection(l10n),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildInfoCard(L10n l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.bookingNumber}: ${_order!.orderNumber}',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      DateFormat('MMM dd, yyyy HH:mm')
                          .format(_order!.createdAt ?? DateTime.now()),
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(_order!.orderStatus, l10n),
            ],
          ),
          const Divider(height: 32),
          _buildDetailRow(l10n.paymentMethod, _order!.paymentMethod ?? 'N/A'),
          _buildDetailRow(
            l10n.paymentStatus,
            _order!.paymentStatus.toUpperCase(),
          ),
          _buildDetailRow(
            l10n.totalAmount,
            'ETB ${_order!.totalAmount}',
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approvePayment() async {
    if (_order == null) return;

    try {
      final supabase = Supabase.instance.client;
      await supabase
          .from('payments')
          .update({'status': 'verified', 'reviewed_by': supabase.auth.currentUser?.id, 'reviewed_at': DateTime.now().toIso8601String()})
          .eq('order_id', _order!.id);

      await supabase
          .from('orders')
          .update({'payment_status': 'verified', 'order_status': 'confirmed', 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', _order!.id);

      await supabase.from('order_status_history').insert({
        'order_id': _order!.id,
        'new_status': 'confirmed',
        'notes': 'Payment verified by pharmacist',
      });

      final payment = await supabase.from('payments').select('amount').eq('order_id', _order!.id).single();
      final amount = payment['amount'] ?? 0;

      await supabase.from('notifications').insert({
        'user_id': _order!.user?.id,
        'type': 'payment',
        'title': 'Payment Verified',
        'message': 'Your payment of ETB ${amount.toStringAsFixed(2)} for order #${_order!.orderNumber} has been verified.',
        'related_id': _order!.id,
        'related_type': 'order',
        'data': {'action': 'payment_verified'},
      });

      AppToast.success(context, 'Payment approved! Order confirmed.');
      _loadOrder();
    } catch (e) {
      AppToast.error(context, 'Failed to approve payment: $e');
    }
  }

  Future<void> _rejectPayment() async {
    if (_order == null) return;

    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Provide a reason for rejecting this payment receipt:'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Enter reason...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, reasonController.text),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (reason == null || reason.trim().isEmpty) return;

    try {
      final supabase = Supabase.instance.client;
      await supabase
          .from('payments')
          .update({
            'status': 'rejected',
            'rejection_reason': reason.trim(),
            'reviewed_by': supabase.auth.currentUser?.id,
            'reviewed_at': DateTime.now().toIso8601String(),
          })
          .eq('order_id', _order!.id);

      await supabase
          .from('orders')
          .update({'payment_status': 'rejected', 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', _order!.id);

      await supabase.from('order_status_history').insert({
        'order_id': _order!.id,
        'new_status': 'pending',
        'notes': 'Payment rejected: ${reason.trim()}',
      });

      await supabase.from('notifications').insert({
        'user_id': _order!.user?.id,
        'type': 'payment',
        'title': 'Payment Rejected',
        'message': 'Your payment for order #${_order!.orderNumber} was rejected. Reason: ${reason.trim()}',
        'related_id': _order!.id,
        'related_type': 'order',
        'data': {'action': 'payment_rejected', 'rejection_reason': reason.trim()},
      });

      AppToast.success(context, 'Payment rejected. Customer has been notified.');
      _loadOrder();
    } catch (e) {
      AppToast.error(context, 'Failed to reject payment: $e');
    }
  }

  Widget _buildPaymentReviewSection(L10n l10n) {
    final paymentStatus = _order!.paymentStatus;
    if (paymentStatus != 'receipt_uploaded' && paymentStatus != 'verified' && paymentStatus != 'rejected') {
      return const SizedBox.shrink();
    }

    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchPaymentForOrder(),
      builder: (context, snapshot) {
        final payment = snapshot.data;
        final receiptUrl = payment?['receipt_url'] as String?;
        final rejectionReason = payment?['rejection_reason'] as String?;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: paymentStatus == 'verified'
                  ? Colors.green.withOpacity(0.3)
                  : paymentStatus == 'rejected'
                      ? Colors.red.withOpacity(0.3)
                      : Colors.orange.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    paymentStatus == 'verified'
                        ? Iconsax.tick_circle
                        : paymentStatus == 'rejected'
                            ? Iconsax.close_circle
                            : Iconsax.clock,
                    color: paymentStatus == 'verified'
                        ? Colors.green
                        : paymentStatus == 'rejected'
                            ? Colors.red
                            : Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Payment Review',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Spacer(),
                  _buildStatusBadge(paymentStatus, l10n),
                ],
              ),
              const SizedBox(height: 16),
              if (receiptUrl != null && receiptUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    receiptUrl,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 100, color: Colors.grey[200],
                      child: const Center(child: Icon(Iconsax.image, color: Colors.grey)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => _showFullReceipt(receiptUrl),
                  icon: const Icon(Iconsax.maximize, size: 16),
                  label: Text('View Full Receipt', style: GoogleFonts.poppins(fontSize: 12)),
                ),
              ],
              if (rejectionReason != null && rejectionReason.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Iconsax.info_circle, color: Colors.red, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rejection reason: $rejectionReason',
                          style: GoogleFonts.poppins(color: Colors.red[700], fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (paymentStatus == 'receipt_uploaded')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _rejectPayment,
                        icon: const Icon(Iconsax.close_circle, size: 16),
                        label: Text('Reject', style: GoogleFonts.poppins(fontSize: 13)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _approvePayment,
                        icon: const Icon(Iconsax.tick_circle, size: 16, color: Colors.white),
                        label: Text('Approve', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Future<Map<String, dynamic>?> _fetchPaymentForOrder() async {
    if (_order == null) return null;
    try {
      final data = await Supabase.instance.client
          .from('payments')
          .select('receipt_url, rejection_reason')
          .eq('order_id', _order!.id)
          .maybeSingle();
      return data;
    } catch (e) {
      return null;
    }
  }

  void _showFullReceipt(String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: InteractiveViewer(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(url, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerSection(L10n l10n) {
    final user = _order!.user;
    return _buildSection(
      l10n.customerInfo,
      Iconsax.user,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${user?.firstName ?? "Guest"} ${user?.lastName ?? ""}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (user?.email != null)
            Text(user!.email, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Text(
            l10n.shippingAddress,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          Text(
            _order!.shippingAddress?['address'] ?? l10n.noAddressProvided,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionSection(L10n l10n) {
    if (_order!.prescriptionUrl == null) return const SizedBox.shrink();

    return _buildSection(
      l10n.bookingRequest,
      Iconsax.document_text,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.bookingRequestStatus,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              _buildStatusBadge(_order!.prescriptionStatus, l10n),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              _order!.prescriptionUrl!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 100,
                color: Colors.grey[200],
                child: const Center(
                  child: Icon(Iconsax.image, color: Colors.grey),
                ),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () {}, // Add full screen view
            icon: const Icon(Iconsax.maximize, size: 16),
            label: Text(l10n.viewFullBookingRequest),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection(L10n l10n) {
    final items = _order!.items ?? [];
    return _buildSection(
      l10n.bookingItems,
      Iconsax.box,
      ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(height: 24),
        itemBuilder: (context, index) {
          final item = items[index];
          final product = item.products;
          return Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: product?.images.isNotEmpty == true
                    ? Image.network(
                        product!.images.first,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 50,
                        height: 50,
                        color: Colors.grey[200],
                        child: const Icon(Iconsax.image),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.name ?? l10n.unknownService,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${l10n.qty}: ${item.quantity}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                'ETB ${item.priceAtPurchase}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildManagementSection(L10n l10n) {
    return _buildSection(
      l10n.bookingManagement,
      Iconsax.setting_2,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdownField(
            l10n.bookingStatus,
            _selectedStatus,
            ['pending', 'processing', 'dispensed', 'shipped', 'delivered', 'cancelled'],
            (val) => setState(() => _selectedStatus = val),
          ),
          const SizedBox(height: 16),
          if (_order!.prescriptionUrl != null) ...[
            _buildDropdownField(
              l10n.bookingRequestStatus,
              _selectedPrescriptionStatus,
              ['pending', 'approved', 'rejected'],
              (val) => setState(() => _selectedPrescriptionStatus = val),
            ),
            const SizedBox(height: 16),
          ],
          _buildTextField(l10n.carrier, _carrierController, Iconsax.truck),
          const SizedBox(height: 16),
          _buildTextField(
            l10n.trackingNumber,
            _trackingController,
            Iconsax.barcode,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            l10n.adminNotes,
            _notesController,
            Iconsax.note_2,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> options,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value?.toLowerCase(),
              isExpanded: true,
              items: options
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(
                        e.toUpperCase(),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status, L10n l10n) {
    Color color;
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'processing':
        color = Colors.blue;
        break;
      case 'dispensed':
        color = AppColors.primary;
        break;
      case 'shipped':
        color = Colors.purple;
        break;
      case 'delivered':
        color = Colors.green;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildBottomAction(L10n l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _saveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          l10n.updateBooking,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(L10n l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.danger, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(l10n.bookingNotFound),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.goBack),
          ),
        ],
      ),
    );
  }
}
