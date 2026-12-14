import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:learning_zone/admin_overview.dart';
import 'package:learning_zone/admin_profile.dart';
import 'package:learning_zone/admin_theme.dart';
import 'package:learning_zone/manage_courses.dart';
import 'package:learning_zone/manage_quizzes.dart';
import 'package:learning_zone/manage_students.dart';
import 'package:learning_zone/settings_page.dart';
import 'package:learning_zone/student_profile_service.dart';
import 'package:learning_zone/student_results.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  static const List<_AdminDestination> _destinations = [
    _AdminDestination('Dashboard', Icons.dashboard_rounded),
    _AdminDestination('Manage Students', Icons.people_alt_rounded),
    _AdminDestination('Manage Courses', Icons.menu_book_rounded),
    _AdminDestination('Manage Quizzes', Icons.quiz_rounded),
    _AdminDestination('Student Results', Icons.bar_chart_rounded),
    _AdminDestination('Admin Profile', Icons.account_circle_rounded),
    _AdminDestination('Settings', Icons.settings_rounded),
  ];

  late final User? _user;
  late final Stream<DocumentSnapshot<Map<String, dynamic>>>? _profileStream;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
    _profileStream = _user == null ? null : StudentProfileService.watch(_user);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final profileStream = _profileStream;
    if (user == null || profileStream == null) {
      return _accessMessage(
        title: 'Admin sign-in required',
        message: 'Sign in with an authorized admin account to continue.',
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: profileStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _accessMessage(
            title: 'Unable to verify admin access',
            message: snapshot.error.toString(),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: AdminPalette.background,
            body: Center(
              child: CircularProgressIndicator(color: AdminPalette.primary),
            ),
          );
        }

        final profile = snapshot.data!.data();
        if (profile?['role'] != 'admin') {
          return _accessMessage(
            title: 'Admin access required',
            message: 'This account is not authorized to open the Admin Panel.',
          );
        }

        final name =
            StudentProfileService.displayName(user, profile: profile) ??
                'Administrator';
        final email = user.email ?? '';
        return _buildAdminShell(context, name, email);
      },
    );
  }

  Widget _buildAdminShell(
    BuildContext context,
    String displayName,
    String email,
  ) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 980;
    final showAdminName = screenWidth >= 620;

    return Scaffold(
      backgroundColor: AdminPalette.background,
      drawer: compact
          ? Drawer(
              backgroundColor: AdminPalette.surface,
              child: _navigationContent(drawer: true, email: email),
            )
          : null,
      appBar: AppBar(
        backgroundColor: AdminPalette.surface,
        foregroundColor: AdminPalette.text,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: compact
            ? Builder(
                builder: (context) => IconButton(
                  tooltip: 'Open navigation',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              )
            : null,
        title: Text(
          _destinations[_selectedIndex].label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          if (showAdminName) ...[
            Text(
              displayName,
              style: const TextStyle(
                color: AdminPalette.text,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 10),
          ],
          CircleAvatar(
            radius: 17,
            backgroundColor: AdminPalette.paleGreen,
            child: Text(
              displayName.characters.first.toUpperCase(),
              style: const TextStyle(
                color: AdminPalette.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Log out',
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (!compact)
            SizedBox(
              width: 252,
              child: _navigationContent(drawer: false, email: email),
            ),
          Expanded(
            child: _selectedPage(
              displayName: displayName,
              email: email,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigationContent({
    required bool drawer,
    required String email,
  }) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AdminPalette.paleGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: AdminPalette.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Learning Zone',
                        style: TextStyle(
                          color: AdminPalette.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'ADMINISTRATION',
                        style: TextStyle(
                          color: AdminPalette.muted,
                          fontSize: 10,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AdminPalette.border),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
              itemCount: _destinations.length,
              itemBuilder: (context, index) {
                final destination = _destinations[index];
                final selected = index == _selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: selected
                          ? AdminPalette.paleGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        destination.icon,
                        size: 21,
                        color: selected
                            ? AdminPalette.primary
                            : AdminPalette.muted,
                      ),
                      title: Text(
                        destination.label,
                        style: TextStyle(
                          color: selected
                              ? AdminPalette.primary
                              : AdminPalette.text,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      onTap: () {
                        setState(() => _selectedIndex = index);
                        if (drawer) Navigator.of(context).pop();
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          if (email.isNotEmpty) ...[
            const Divider(height: 1, color: AdminPalette.border),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: AdminPalette.primaryLight,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AdminPalette.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _selectedPage({
    required String displayName,
    required String email,
  }) {
    switch (_selectedIndex) {
      case 1:
        return const ManageStudents(embedded: true);
      case 2:
        return const ManageCourses(embedded: true);
      case 3:
        return const ManageQuizzes(embedded: true);
      case 4:
        return const StudentResults(embedded: true);
      case 5:
        return const AdminProfile(embedded: true);
      case 6:
        return const SettingsPage(embedded: true);
      default:
        return AdminOverview(
          displayName: displayName,
          email: email,
          onNavigate: (index) => setState(() => _selectedIndex = index),
        );
    }
  }

  Widget _accessMessage({
    required String title,
    required String message,
  }) {
    return Scaffold(
      backgroundColor: AdminPalette.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AdminPalette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AdminPalette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AdminPalette.primary,
                    size: 42,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AdminPalette.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AdminPalette.muted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context)
                        .popUntil((route) => route.isFirst),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Return to app'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AdminPalette.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _AdminDestination {
  const _AdminDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}
