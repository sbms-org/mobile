import 'package:flutter/material.dart';

import '../../core/auth/auth_controller.dart';
import '../../widgets/common.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _name = TextEditingController();
  final _bio = TextEditingController();
  final _city = TextEditingController();
  bool _saving = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final user = AuthScope.of(context, listen: false).user;
    _name.text = user?.fullName ?? '';
    _bio.text = user?.bio ?? '';
    _city.text = user?.city ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      showAppSnack(context, 'Name is required', error: true);
      return;
    }
    setState(() => _saving = true);
    final auth = AuthScope.of(context, listen: false);
    final ok = await auth.updateProfile(
      fullName: _name.text.trim(),
      bio: _bio.text.trim(),
      city: _city.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showAppSnack(context, 'Profile updated');
      Navigator.of(context).pop();
    } else {
      showAppSnack(context, auth.error ?? 'Could not save profile', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: const Color(0xFF1F2A3A),
        iconTheme: const IconThemeData(color: Color(0xFF1F2A3A)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _city,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'City',
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _bio,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'About you',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'Save changes',
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
