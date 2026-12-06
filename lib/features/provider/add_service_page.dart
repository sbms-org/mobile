import 'package:flutter/material.dart';

import '../../core/api/sbms_api.dart';
import '../../core/constants/app_colors.dart';
import '../../main.dart';
import '../../widgets/common.dart';

class AddServicePage extends StatefulWidget {
  const AddServicePage({super.key});

  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _duration = TextEditingController(text: '60');
  List<Map<String, dynamic>> _categories = const [];
  String? _categoryId;
  String _pricing = 'fixed';
  bool _remote = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await SbmsApi.categories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _categoryId = categories.isNotEmpty
            ? categories.first['id']?.toString()
            : null;
      });
    } catch (error) {
      if (mounted) showActionError(context, error);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_categoryId == null) {
      showAppSnack(context, 'Choose a category', error: true);
      return;
    }
    if (_title.text.trim().isEmpty) {
      showAppSnack(context, 'Add a service title', error: true);
      return;
    }
    final priceMinor =
        ((double.tryParse(_price.text.trim()) ?? 0) * 100).round();
    if (priceMinor <= 0) {
      showAppSnack(context, 'Enter a valid price', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await SbmsApi.createService({
        'category_id': _categoryId,
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'pricing_model': _pricing,
        'base_price_minor': priceMinor,
        'duration_min': int.tryParse(_duration.text) ?? 60,
        'is_remote': _remote,
      });
      if (!mounted) return;
      showAppSnack(context, 'Service published');
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) showActionError(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add service'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(
              labelText: 'Category',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: [
              for (final category in _categories)
                DropdownMenuItem(
                  value: category['id'].toString(),
                  child: Text(category['name_en']?.toString() ?? 'Category'),
                ),
            ],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Service title',
              prefixIcon: Icon(Icons.design_services_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _description,
            maxLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Description',
              alignLabelWithHint: true,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Price',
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
                    labelText: 'Duration (min)',
                    prefixIcon: Icon(Icons.schedule),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _pricing,
            decoration: const InputDecoration(
              labelText: 'Pricing',
              prefixIcon: Icon(Icons.price_change_outlined),
            ),
            items: const [
              DropdownMenuItem(value: 'fixed', child: Text('Fixed price')),
              DropdownMenuItem(value: 'hourly', child: Text('Per hour')),
              DropdownMenuItem(value: 'per_item', child: Text('Per item')),
              DropdownMenuItem(value: 'quote', child: Text('Quote on request')),
            ],
            onChanged: (value) {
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
}
