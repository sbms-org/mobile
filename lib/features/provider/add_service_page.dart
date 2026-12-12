import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/catalog_text.dart';
import '../../main.dart';
import '../../widgets/common.dart';

/// Providers publish an offering by choosing a category and one of its
/// curated service types. Titles and descriptions come from the catalog so the
/// same work is named the same way everywhere; price and duration stay
/// optional.
class AddServicePage extends StatefulWidget {
  const AddServicePage({super.key});

  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage> {
  final _price = TextEditingController();
  final _duration = TextEditingController();
  List<Map<String, dynamic>> _categories = const [];
  List<Map<String, dynamic>> _serviceTypes = const [];
  String? _categoryId;
  String? _serviceTypeId;
  String _pricing = 'quote';
  bool _remote = false;
  bool _loading = false;
  bool _typesLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await SbmsApi.categories();
      if (!mounted) return;
      setState(() => _categories = categories);
      if (categories.isNotEmpty) {
        final first = categories.first['id']?.toString();
        await _selectCategory(first);
      }
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  Future<void> _selectCategory(String? categoryId) async {
    setState(() {
      _categoryId = categoryId;
      _serviceTypeId = null;
      _serviceTypes = const [];
      _typesLoading = true;
    });
    if (categoryId == null) {
      setState(() => _typesLoading = false);
      return;
    }
    try {
      final types = await SbmsApi.serviceTypes(categoryId: categoryId);
      if (!mounted || _categoryId != categoryId) return;
      setState(() => _serviceTypes = types);
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _typesLoading = false);
    }
  }

  Map<String, dynamic>? get _selectedType {
    for (final type in _serviceTypes) {
      if (type['id']?.toString() == _serviceTypeId) return type;
    }
    return null;
  }

  void _onPriceChanged(String value) {
    final hasPrice = value.trim().isNotEmpty;
    setState(() {
      if (hasPrice && _pricing == 'quote') _pricing = 'fixed';
      if (!hasPrice) _pricing = 'quote';
    });
  }

  @override
  void dispose() {
    _price.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_serviceTypeId == null) {
      showAppSnack(context, 'Choose a service', error: true);
      return;
    }
    final priceText = _price.text.trim();
    final durationText = _duration.text.trim();
    final priceMinor =
        priceText.isEmpty ? null : ((double.tryParse(priceText) ?? 0) * 100).round();
    if (priceText.isNotEmpty && (priceMinor == null || priceMinor <= 0)) {
      showAppSnack(context, 'Enter a valid price or leave it empty', error: true);
      return;
    }
    final duration = durationText.isEmpty ? null : int.tryParse(durationText);
    if (durationText.isNotEmpty && (duration == null || duration <= 0)) {
      showAppSnack(context, 'Enter a valid duration or leave it empty', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await SbmsApi.createService({
        'service_type_id': _serviceTypeId,
        if (priceMinor != null) 'base_price_minor': priceMinor,
        if (duration != null) 'duration_min': duration,
        'pricing_model': priceMinor == null ? 'quote' : _pricing,
        'is_remote': _remote,
      });
      if (!mounted) return;
      showAppSnack(context, 'Service published');
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedType;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add service'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _CatalogDropdown(
            label: 'Category',
            icon: Icons.category_outlined,
            value: _categoryId,
            items: [
              for (final category in _categories)
                DropdownMenuItem(
                  value: category['id'].toString(),
                  child: Text(
                    localizedField(context, category, fallback: 'Category'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _selectCategory,
          ),
          const SizedBox(height: 14),
          _CatalogDropdown(
            label: 'Service',
            icon: Icons.design_services_outlined,
            value: _serviceTypeId,
            enabled: !_typesLoading,
            suffixIcon: _typesLoading
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
            items: [
              for (final type in _serviceTypes)
                DropdownMenuItem(
                  value: type['id'].toString(),
                  child: Text(
                    _serviceLabel(type),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _serviceTypeId = value),
          ),
          if (!_typesLoading && _serviceTypes.isEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'No services are available in this category yet.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ],
          if (selected != null) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizedField(context, selected,
                        fallback: 'Service name'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    localizedField(context, selected,
                        field: 'description',
                        fallback: 'No description'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: _onPriceChanged,
                  decoration: const InputDecoration(
                    labelText: 'Price (optional)',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _duration,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration (optional)',
                    prefixIcon: Icon(Icons.schedule),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _CatalogDropdown(
            label: 'Pricing',
            icon: Icons.price_change_outlined,
            value: _pricing,
            items: const [
              DropdownMenuItem(value: 'fixed', child: Text('Fixed price')),
              DropdownMenuItem(value: 'hourly', child: Text('Per hour')),
              DropdownMenuItem(value: 'per_item', child: Text('Per item')),
              DropdownMenuItem(value: 'quote', child: Text('Price on request')),
            ],
            onChanged: (value) {
              if (value == 'quote') _price.clear();
              if (value != null) setState(() => _pricing = value);
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: _remote,
            onChanged: (value) => setState(() => _remote = value),
            title: const Text('Remote service available'),
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Publish service',
            loading: _loading,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  String _serviceLabel(Map<String, dynamic> type) {
    final en = (type['name_en'] ?? '').toString().trim();
    final am = (type['name_am'] ?? '').toString().trim();
    if (en.isEmpty) return am.isEmpty ? 'Service' : am;
    if (am.isEmpty) return en;
    return '$en · $am';
  }
}

/// Dropdown that keeps its form-field look but limits the open menu width, so
/// the menu never covers the whole screen and the area beside it can be tapped
/// to dismiss it.
class _CatalogDropdown extends StatelessWidget {
  const _CatalogDropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
    this.enabled = true,
    this.suffixIcon,
  });

  final String label;
  final IconData icon;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?>? onChanged;
  final bool enabled;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final menuWidth =
        (MediaQuery.sizeOf(context).width - 96).clamp(220.0, 420.0).toDouble();
    return InputDecorator(
      isEmpty: value == null || value!.isEmpty,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        enabled: enabled,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          isDense: true,
          padding: EdgeInsets.zero,
          menuWidth: menuWidth,
          borderRadius: BorderRadius.circular(14),
          icon: const Icon(Icons.arrow_drop_down),
          items: items,
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }
}
