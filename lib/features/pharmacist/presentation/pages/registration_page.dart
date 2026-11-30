import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servicebook/core/api/pharmacy_api.dart';
import 'package:servicebook/core/providers/ui_provider.dart';
import 'package:servicebook/core/providers/profile_provider.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';
import 'package:servicebook/core/services/location_service.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/l10n/generated/L10n.dart';

class PharmacistRegistrationPage extends ConsumerStatefulWidget {
  const PharmacistRegistrationPage({super.key});

  @override
  ConsumerState<PharmacistRegistrationPage> createState() =>
      _PharmacistRegistrationPageState();
}

class _PharmacistRegistrationPageState
    extends ConsumerState<PharmacistRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final _pharmacyNameController = TextEditingController();
  final _pharmacyAddressController = TextEditingController();
  final _pharmacyPhoneController = TextEditingController();
  final _pharmacyEmailController = TextEditingController();
  final _pharmacyLicenseNumberController = TextEditingController();
  final _pharmacistNameController = TextEditingController();
  final _pharmacistLicenseNumberController = TextEditingController();
  final _pharmacyDescriptionController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankAccountNameController = TextEditingController();
  final _bankAccountNumberController = TextEditingController();

  XFile? _pharmacyLicenseFile;
  XFile? _pharmacistLicenseFile;
  XFile? _pharmacyLogoFile;
  double? _latitude;
  double? _longitude;

  bool _isLoading = false;

  // Suggestion list
  List<Map<String, dynamic>> _addressSuggestions = [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _pharmacyNameController.dispose();
    _pharmacyAddressController.dispose();
    _pharmacyPhoneController.dispose();
    _pharmacyEmailController.dispose();
    _pharmacyLicenseNumberController.dispose();
    _pharmacistNameController.dispose();
    _pharmacistLicenseNumberController.dispose();
    _pharmacyDescriptionController.dispose();
    _bankNameController.dispose();
    _bankAccountNameController.dispose();
    _bankAccountNumberController.dispose();
    super.dispose();
  }

  void _onAddressChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (value.length > 2) {
        final suggestions = await LocationService.getAddressSuggestions(value);
        setState(() {
          _addressSuggestions = suggestions;
        });
      } else {
        setState(() {
          _addressSuggestions = [];
        });
      }
    });
  }

  Future<void> _pickImage(String type) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        if (type == 'pharmacy_license') {
          _pharmacyLicenseFile = pickedFile;
        } else if (type == 'pharmacist_license') {
          _pharmacistLicenseFile = pickedFile;
        } else if (type == 'pharmacy_logo') {
          _pharmacyLogoFile = pickedFile;
        }
      });
    }
  }

  void _removeImage(String type) {
    setState(() {
      if (type == 'pharmacy_license') {
        _pharmacyLicenseFile = null;
      } else if (type == 'pharmacist_license') {
        _pharmacistLicenseFile = null;
      } else if (type == 'pharmacy_logo') {
        _pharmacyLogoFile = null;
      }
    });
  }

  void _showImagePreview(XFile file) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: kIsWeb
                  ? Image.network(file.path, fit: BoxFit.contain)
                  : Image.file(File(file.path), fit: BoxFit.contain),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.5),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRegistration() async {
    final l10n = L10n.of(context);
    if (!_formKey.currentState!.validate()) return;

    if (_pharmacyLicenseFile == null || _pharmacistLicenseFile == null) {
      AppToast.error(context, l10n.uploadRequiredDocs);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final pharmacyApi = ref.read(pharmacyApiProvider);

      final businessLicenseUrl = await pharmacyApi.uploadFileToSupabase(
        _pharmacyLicenseFile!.path,
        bytes: await _pharmacyLicenseFile!.readAsBytes(),
        bucket: 'seller_docs',
      );
      final verificationDocUrl = await pharmacyApi.uploadFileToSupabase(
        _pharmacistLicenseFile!.path,
        bytes: await _pharmacistLicenseFile!.readAsBytes(),
        bucket: 'seller_docs',
      );

      String? storeLogoUrl;
      if (_pharmacyLogoFile != null) {
        storeLogoUrl = await pharmacyApi.uploadFileToSupabase(
          _pharmacyLogoFile!.path,
          bytes: await _pharmacyLogoFile!.readAsBytes(),
          bucket: 'pharmacy_logos',
        );
      }

      final rawName = _pharmacyNameController.text.trim();
      final storeSlug = rawName.toLowerCase().replaceAll(
        RegExp(r"[^a-z0-9]+"),
        '-',
      );

      await pharmacyApi.registerPharmacy(
        storeName: rawName,
        storeDescription: _pharmacyDescriptionController.text.trim(),
        businessAddress: _pharmacyAddressController.text.trim(),
        businessPhone: _pharmacyPhoneController.text.trim(),
        storeSlug: storeSlug,
        businessLicenseUrl: businessLicenseUrl,
        verificationDocUrl: verificationDocUrl,
        storeLogoUrl: storeLogoUrl,
        latitude: _latitude,
        longitude: _longitude,
        bankName: _bankNameController.text.trim(),
        bankAccountName: _bankAccountNameController.text.trim(),
        bankAccountNumber: _bankAccountNumberController.text.trim(),
        businessRegistration: _pharmacyLicenseNumberController.text.trim(),
      );

      await ref.read(profileProvider.notifier).fetchProfile();
      
      // Switch to seller view mode so they see the pending page
      ref.read(appViewModeProvider.notifier).setMode(AppViewMode.seller);

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Text(l10n.registrationSuccess),
            content: Text(l10n.registrationSubmitted),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(l10n.ok),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      AppToast.error(context, l10n.error(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PharmacistPageHeader(
            title: l10n.registerServiceProvider,
            showBackButton: true,
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Trial info banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF7B1FA2).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF7B1FA2).withOpacity(0.2)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Iconsax.info_circle, color: Color(0xFF7B1FA2), size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Try Free for 14 Days',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF7B1FA2),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'After admin approval, start your 14-day free trial from the web seller platform. Add products first, then go live!',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _buildSectionTitle(l10n.serviceProviderProfile),
                          const SizedBox(height: 16),
                          _buildTextField(
                            context: context,
                            controller: _pharmacyNameController,
                            label: l10n.serviceProviderName,
                            icon: Iconsax.shop,
                          ),
                          const SizedBox(height: 16),

                          // Address with suggestions
                          Stack(
                            children: [
                              _buildTextField(
                                context: context,
                                controller: _pharmacyAddressController,
                                label: l10n.serviceProviderAddress,
                                icon: Iconsax.location,
                                onChanged: _onAddressChanged,
                              ),
                              if (_addressSuggestions.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 60),
                                  constraints: const BoxConstraints(maxHeight: 200),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _addressSuggestions.length,
                                    itemBuilder: (context, index) {
                                      final s = _addressSuggestions[index];
                                      return ListTile(
                                        title: Text(
                                          s['address'],
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                        onTap: () {
                                          setState(() {
                                            _pharmacyAddressController.text =
                                                s['address'];
                                            _latitude = s['lat'];
                                            _longitude = s['lng'];
                                            _addressSuggestions = [];
                                          });
                                        },
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),

                          if (_latitude != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, left: 12),
                              child: Text(
                                l10n.coordinates(_latitude!, _longitude!),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.green,
                                ),
                              ),
                            ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  context: context,
                                  controller: _pharmacyPhoneController,
                                  label: l10n.businessPhone,
                                  icon: Iconsax.call,
                                  keyboardType: TextInputType.phone,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  context: context,
                                  controller: _pharmacyEmailController,
                                  label: l10n.businessEmail,
                                  icon: Iconsax.sms,
                                  keyboardType: TextInputType.emailAddress,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            context: context,
                            controller: _pharmacyLicenseNumberController,
                            label: l10n.serviceProviderLicenseNumber,
                            icon: Iconsax.card,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            context: context,
                            controller: _pharmacyDescriptionController,
                            label: l10n.description,
                            icon: Iconsax.document_text,
                            maxLines: 3,
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle('Bank Account Details'),
                          const SizedBox(height: 16),
                          _buildTextField(
                            context: context,
                            controller: _bankNameController,
                            label: 'Bank Name',
                            icon: Iconsax.bank,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            context: context,
                            controller: _bankAccountNameController,
                            label: 'Account Name',
                            icon: Iconsax.user,
                          ),
                          const SizedBox(height: 12),
                          _buildTextField(
                            context: context,
                            controller: _bankAccountNumberController,
                            label: 'Account Number',
                            icon: Iconsax.card_edit,
                            keyboardType: TextInputType.number,
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle(l10n.requiredDocuments),
                          const SizedBox(height: 16),
                          _buildDocPicker(
                            context,
                            l10n.serviceProviderLicense,
                            _pharmacyLicenseFile,
                            () => _pickImage('pharmacy_license'),
                            () => _removeImage('pharmacy_license'),
                          ),
                          const SizedBox(height: 12),
                          _buildDocPicker(
                            context,
                            l10n.serviceProviderLicense,
                            _pharmacistLicenseFile,
                            () => _pickImage('pharmacist_license'),
                            () => _removeImage('pharmacist_license'),
                          ),
                          const SizedBox(height: 12),
                          _buildDocPicker(
                            context,
                            l10n.logoOptional,
                            _pharmacyLogoFile,
                            () => _pickImage('pharmacy_logo'),
                            () => _removeImage('pharmacy_logo'),
                          ),

                          const SizedBox(height: 48),
                          ElevatedButton(
                            onPressed: _submitRegistration,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              l10n.signUp,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    void Function(String)? onChanged,
    int maxLines = 1,
  }) {
    final l10n = L10n.of(context);
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: AppColors.surface,
      ),
      validator: (v) => v!.isEmpty ? l10n.fieldRequired : null,
    );
  }

  Widget _buildDocPicker(
    BuildContext context,
    String label,
    XFile? file,
    VoidCallback onTap,
    VoidCallback onRemove,
  ) {
    final l10n = L10n.of(context);
    return Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
          border: Border.all(
          color: file != null
              ? AppColors.primary.withOpacity(0.5)
              : Colors.grey.shade200,
          width: 1.5,
          ),
        ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: file == null ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: file != null
                        ? AppColors.primary.withOpacity(0.1)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    file != null ? Iconsax.document_1 : Iconsax.document_upload,
                    color: file != null
                        ? AppColors.primary
                        : Colors.grey.shade400,
                    size: 20,
                  ),
            ),
                const SizedBox(width: 16),
            Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: file != null
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      if (file != null)
                        Text(
                          file.path.split('/').last,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        Text(
                          l10n.tapToUploadDoc,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.grey.shade400,
                          ),
            ),
          ],
                  ),
                ),
                if (file != null) ...[
                  IconButton(
                    icon: const Icon(
                      Iconsax.eye,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    onPressed: () => _showImagePreview(file),
                    tooltip: l10n.preview,
                  ),
                  IconButton(
                    icon: const Icon(
                      Iconsax.trash,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: onRemove,
                    tooltip: l10n.remove,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
