import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentProfileService {
  static const String _usersCollection = 'users';

  static Stream<DocumentSnapshot<Map<String, dynamic>>> watch(User user) {
    return FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(user.uid)
        .snapshots();
  }

  static String? displayName(
    User? user, {
    Map<String, dynamic>? profile,
  }) {
    return resolveDisplayName(
      authenticationName: user?.displayName,
      email: user?.email,
      profile: profile,
    );
  }

  static String? resolveDisplayName({
    String? authenticationName,
    String? email,
    Map<String, dynamic>? profile,
  }) {
    final emailPrefix = email?.split('@').first.trim().toLowerCase();
    final candidates = [
      authenticationName,
      profile?['name']?.toString(),
      profile?['fullName']?.toString(),
    ];

    for (final candidate in candidates) {
      final name = candidate?.trim();
      if (name == null || name.isEmpty) continue;
      if (emailPrefix != null && name.toLowerCase() == emailPrefix) continue;
      return name;
    }

    return null;
  }

  static Future<void> saveName(User user, String name) async {
    final normalizedName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalizedName.length < 2) {
      throw ArgumentError.value(
          name, 'name', 'Name must be at least 2 characters.');
    }

    await FirebaseFirestore.instance
        .collection(_usersCollection)
        .doc(user.uid)
        .set({'name': normalizedName}, SetOptions(merge: true));
    await user.updateDisplayName(normalizedName);
    await user.reload();
  }
}
