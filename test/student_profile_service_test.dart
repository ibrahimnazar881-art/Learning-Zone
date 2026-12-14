import 'package:flutter_test/flutter_test.dart';
import 'package:learning_zone/student_profile_service.dart';

void main() {
  group('StudentProfileService.resolveDisplayName', () {
    test('uses the saved profile name instead of an email-prefix auth name',
        () {
      expect(
        StudentProfileService.resolveDisplayName(
          authenticationName: 'ammarqureshi669',
          email: 'ammarqureshi669@gmail.com',
          profile: {'name': 'Ammar'},
        ),
        'Ammar',
      );
    });

    test('prefers a proper Firebase Authentication display name', () {
      expect(
        StudentProfileService.resolveDisplayName(
          authenticationName: 'Ammar Ejaz',
          email: 'ammarqureshi669@gmail.com',
          profile: {'name': 'Ammar'},
        ),
        'Ammar Ejaz',
      );
    });

    test('returns no name rather than exposing the email prefix', () {
      expect(
        StudentProfileService.resolveDisplayName(
          authenticationName: 'ammarqureshi669',
          email: 'ammarqureshi669@gmail.com',
        ),
        isNull,
      );
    });
  });
}
