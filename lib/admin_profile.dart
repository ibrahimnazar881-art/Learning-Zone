import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:learning_zone/admin_theme.dart';
import 'package:learning_zone/student_profile_service.dart';

class AdminProfile extends StatelessWidget {
  const AdminProfile({super.key, this.embedded = false});

  final bool embedded;

  Future<void> changePassword(BuildContext context) async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No email is available for this account.')),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to send password reset email: $error')),
      );
    }
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AdminPalette.background,
      appBar: embedded
          ? null
          : AppBar(
              title: const Text('Admin Profile'),
              backgroundColor: AdminPalette.primary,
              foregroundColor: Colors.white,
            ),
      body: user == null
          ? const Center(child: Text('No authenticated admin account.'))
          : StreamBuilder(
              stream: StudentProfileService.watch(user),
              builder: (context, snapshot) {
                final profile = snapshot.data?.data();
                final name =
                    StudentProfileService.displayName(user, profile: profile) ??
                        'Admin';

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AdminPalette.primary,
                                  AdminPalette.primaryLight,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final avatar = CircleAvatar(
                                  radius: 34,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.16),
                                  child: Text(
                                    name.characters.first.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                );
                                final identity = Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 23,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      user.email ?? 'No email available',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.82,
                                        ),
                                      ),
                                    ),
                                    if (snapshot.hasError) ...[
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Profile details could not be refreshed.',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                                if (constraints.maxWidth < 430) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      avatar,
                                      const SizedBox(height: 16),
                                      identity,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    avatar,
                                    const SizedBox(width: 18),
                                    Expanded(child: identity),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                          _ProfileInformationCard(
                            icon: Icons.badge_outlined,
                            title: 'Account name',
                            value: name,
                          ),
                          const SizedBox(height: 10),
                          _ProfileInformationCard(
                            icon: Icons.email_outlined,
                            title: 'Email address',
                            value: user.email ?? 'Not available',
                          ),
                          const SizedBox(height: 18),
                          _ProfileActionCard(
                            icon: Icons.lock_reset_rounded,
                            title: 'Change password',
                            subtitle:
                                'Send a password reset link to your email.',
                            onTap: () => changePassword(context),
                          ),
                          const SizedBox(height: 10),
                          _ProfileActionCard(
                            icon: Icons.logout_rounded,
                            title: 'Log out',
                            subtitle: 'Sign out of the admin account.',
                            destructive: true,
                            onTap: () => logout(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ProfileInformationCard extends StatelessWidget {
  const _ProfileInformationCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AdminPalette.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AdminPalette.primaryLight),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AdminPalette.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminPalette.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  const _ProfileActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Colors.red.shade700 : AdminPalette.primary;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: AdminPalette.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 6),
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
        onTap: onTap,
      ),
    );
  }
}
