import 'package:flutter/material.dart';

class BlockedContactsPage extends StatelessWidget {
  const BlockedContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blocked Contacts')),
      body: const Center(
        child: Text('This feature is not available on mobile.'),
      ),
    );
  }
}
