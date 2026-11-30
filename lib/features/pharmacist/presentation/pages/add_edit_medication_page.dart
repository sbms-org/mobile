import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/providers/pharmacist_provider.dart';
import '../../../../core/providers/product_provider.dart';
import '../../../../core/models/product_model.dart';
import 'package:servicebook/features/pharmacist/presentation/widgets/pharmacist_page_header.dart';
import 'package:servicebook/l10n/generated/L10n.dart';
import 'package:servicebook/widgets/shared/app_toast.dart';

class AddEditMedicationPage extends ConsumerStatefulWidget {
  final Product? medication;
  const AddEditMedicationPage({super.key, this.medication});

  @override
  ConsumerState<AddEditMedicationPage> createState() =>
      _AddEditMedicationPageState();
}

class _AddEditMedicationPageState extends ConsumerState<AddEditMedicationPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  late TextEditingController _dosageController;
  late TextEditingController _manufacturerController;
  late TextEditingController _expiryDateController;

  DateTime? _selectedExpiryDate;
  String? _selectedCategoryId;
  bool _prescriptionRequired = false;
  final List<XFile> _newImages = [];
  List<String> _existingImages = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medication?.name);
    _descriptionController = TextEditingController(
      text: widget.medication?.description,
    );
    _priceController = TextEditingController(
      text: widget.medication?.price.toString(),
    );
    _quantityController = TextEditingController(
      text: widget.medication?.quantity.toString(),
    );
    _dosageController = TextEditingController(text: widget.medication?.dosage);
    _manufacturerController = TextEditingController(
      text: widget.medication?.manufacturer,
    );

    if (widget.medication?.expiryDate != null) {
      _selectedExpiryDate = widget.medication!.expiryDate;
      _expiryDateController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(_selectedExpiryDate!),
      );
    } else {
      _expiryDateController = TextEditingController();
    }

    _prescriptionRequired = widget.medication?.prescriptionRequired ?? false;
    _selectedCategoryId = widget.medication?.categoryId;
    _existingImages = widget.medication?.images ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _dosageController.dispose();
    _manufacturerController.dispose();
    _expiryDateController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();

    if (pickedFiles.isNotEmpty) {
      setState(() {
        _newImages.addAll(pickedFiles);
      });
    }
  }

  Future<void> _selectExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedExpiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
        _expiryDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _save(L10n l10n) async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text,
      'description': _descriptionController.text,
      'price': double.parse(_priceController.text),
      'quantity': int.parse(_quantityController.text),
      'dosage': _dosageController.text,
      'manufacturer': _manufacturerController.text,
      'expiry_date': _selectedExpiryDate?.toIso8601String(),
      'prescription_required': _prescriptionRequired,
      'category_id': _selectedCategoryId,
    };

    final notifier = ref.read(pharmacistProvider.notifier);

    if (widget.medication == null) {
      await notifier.addMedication(
        data,
        _newImages,
      );
    } else {
      await notifier.updateMedication(
        widget.medication!.id,
        data,
        _newImages,
      );
    }

    if (mounted && ref.read(pharmacistProvider).error == null) {
      Navigator.of(context).pop();
      AppToast.success(
        context,
        widget.medication == null
            ? l10n.medicationAdded
            : l10n.medicationUpdated,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pharmacistProvider);
    final l10n = L10n.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PharmacistPageHeader(
            title: widget.medication == null ? l10n.addMedication : l10n.editMedication,
            showBackButton: true,
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(l10n.basicInformation),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _nameController,
                            label: 'Medication Name',
                            icon: Iconsax.box,
                            validator: (v) => v!.isEmpty ? 'Required' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _descriptionController,
                            label: l10n.description,
                            icon: Iconsax.document_text,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          _buildCategoryDropdown(context),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  controller: _priceController,
                                  label: l10n.price,
                                  icon: Iconsax.money_2,
                                  keyboardType: TextInputType.number,
                                  validator: (v) => v!.isEmpty ? 'Required' : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildTextField(
                                  controller: _quantityController,
                                  label: l10n.stockQuantity,
                                  icon: Iconsax.archive_1,
                                  keyboardType: TextInputType.number,
                                  validator: (v) => v!.isEmpty ? 'Required' : null,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle(l10n.medicalSpecifications),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _dosageController,
                            label: l10n.dosage,
                            icon: Iconsax.judge,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _manufacturerController,
                            label: l10n.manufacturer,
                            icon: Iconsax.building,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _expiryDateController,
                            label: l10n.expiryDate,
                            icon: Iconsax.calendar,
                            readOnly: true,
                            onTap: _selectExpiryDate,
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            title: Text(
                              l10n.prescriptionRequired,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              l10n.prescriptionRequiredDesc,
                            ),
                            value: _prescriptionRequired,
                            onChanged: (v) =>
                                setState(() => _prescriptionRequired = v),
                            activeThumbColor: AppColors.primary,
                            contentPadding: EdgeInsets.zero,
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle(l10n.medicationImages),
                          const SizedBox(height: 16),
                          _buildImagePicker(),

                          const SizedBox(height: 48),
                          ElevatedButton(
                            onPressed: () => _save(l10n),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              widget.medication == null
                                  ? l10n.addMedication
                                  : l10n.saveChanges,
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
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          InkWell(
            onTap: _pickImages,
            child: Container(
              width: 100,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade300,
                  style: BorderStyle.solid,
                ),
              ),
              child: const Icon(Iconsax.add, color: AppColors.primary),
            ),
          ),
          ..._existingImages.map(
            (url) => _buildImageThumbnail(NetworkImage(url)),
          ),
          ..._newImages.map((file) => _buildImageThumbnail(
                kIsWeb ? NetworkImage(file.path) : FileImage(File(file.path)) as ImageProvider,
              )),
        ],
      ),
    );
  }

  Widget _buildImageThumbnail(ImageProvider image) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(image: image, fit: BoxFit.cover),
      ),
    );
  }
  Widget _buildCategoryDropdown(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final l10n = L10n.of(context);

    return categoriesAsync.when(
      data: (categories) => DropdownButtonFormField<String>(
        value: _selectedCategoryId,
        decoration: InputDecoration(
          labelText: 'Category',
          prefixIcon: const Icon(Iconsax.category, color: AppColors.primary, size: 20),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        items: categories.map((cat) => DropdownMenuItem(
          value: cat.id,
          child: Text(
            cat.name,
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        )).toList(),
        onChanged: (value) => setState(() => _selectedCategoryId = value),
        validator: (v) => null,
      ),
      loading: () => const Center(child: LinearProgressIndicator()),
      error: (err, _) => Text('Error loading categories: $err'),
    );
  }
}
