import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learning_zone/admin_theme.dart';
import 'package:learning_zone/privacy_policy.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.embedded = false});

  final bool embedded;

  static const String _supportEmail = 'ammarejaz599@gmail.com';
  static const String _supportPhone = '03191728891';
  static const String _appVersion = '0.1.1+9';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminPalette.background,
      appBar: embedded
          ? null
          : AppBar(
              title: const Text('Settings'),
              backgroundColor: AdminPalette.primary,
              foregroundColor: Colors.white,
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Application settings',
                  style: TextStyle(
                    color: AdminPalette.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Information and support for Learning Zone.',
                  style: TextStyle(color: AdminPalette.muted),
                ),
                const SizedBox(height: 20),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About Learning Zone',
                  subtitle: 'Learn about the platform',
                  onTap: () => _showInfo(
                    context,
                    'About Learning Zone',
                    'Learning Zone helps students explore courses, practice '
                        'their skills with quizzes, and review their learning '
                        'results.',
                  ),
                ),
                const SizedBox(height: 11),
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy policy',
                  subtitle: 'Review how account information is handled',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyPolicyPage(),
                    ),
                  ),
                ),
                const SizedBox(height: 11),
                _SettingsTile(
                  icon: Icons.contact_support_outlined,
                  title: 'Contact information',
                  subtitle: 'Email or call Learning Zone support',
                  onTap: () => _showContact(context),
                ),
                const SizedBox(height: 11),
                const _SettingsTile(
                  icon: Icons.system_update_alt_rounded,
                  title: 'App version',
                  subtitle: 'Version $_appVersion',
                  showArrow: false,
                ),
                const SizedBox(height: 28),
                const Center(
                  child: Text(
                    'Learning Zone',
                    style: TextStyle(
                      color: AdminPalette.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                const Center(
                  child: Text(
                    'Learn · Practice · Succeed',
                    style: TextStyle(color: AdminPalette.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showContact(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contact Learning Zone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ContactLink(
              icon: Icons.email_outlined,
              label: _supportEmail,
              onTap: () => _openContactUri(
                dialogContext,
                Uri(scheme: 'mailto', path: _supportEmail),
              ),
            ),
            const SizedBox(height: 16),
            _ContactLink(
              icon: Icons.phone_outlined,
              label: _supportPhone,
              onTap: () => _openContactUri(
                dialogContext,
                Uri(scheme: 'tel', path: _supportPhone),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _openContactUri(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('No app is available to open this link.')),
        );
      }
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Unable to open contact link: ${error.message}')),
      );
    }
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showArrow = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: AdminPalette.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AdminPalette.paleGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: AdminPalette.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AdminPalette.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: showArrow
            ? const Icon(Icons.arrow_forward_ios_rounded, size: 15)
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _ContactLink extends StatelessWidget {
  const _ContactLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(icon, color: AdminPalette.primaryLight, size: 21),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AdminPalette.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: AdminPalette.muted,
            ),
          ],
        ),
      ),
    );
  }
}
