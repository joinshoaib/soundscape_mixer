import 'package:flutter/material.dart';

import '../../ads/consent_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _privacyRequired = false;

  @override
  void initState() {
    super.initState();
    _checkPrivacy();
  }

  Future<void> _checkPrivacy() async {
    final required = await ConsentService.isPrivacyOptionsRequired();
    if (mounted) setState(() => _privacyRequired = required);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom + 24,
        ),
        children: [
          const _SectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Soundscape Mixer'),
            subtitle: const Text('Version 0.1.0'),
            onTap: () {},
          ),
          const Divider(),
          const _SectionHeader('Privacy'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            subtitle: const Text('How your data is handled'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add your hosted URL here')),
              );
            },
          ),
          if (_privacyRequired)
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Privacy Options'),
              subtitle: const Text('Manage ad consent'),
              onTap: () => ConsentService.showPrivacyOptionsForm(),
            ),
          const Divider(),
          const _SectionHeader('Legal'),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Licenses'),
            onTap: () => showLicensePage(context: context),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.accent,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
