import '../../../core/services/session_service.dart';
import '../domain/team_member_entity.dart';

/// Repository for Splash screen startup logic and team credits.
class SplashRepository {
  List<TeamMemberEntity> getTeamMembers() {
    return const [
      TeamMemberEntity(name: 'Ahmed Bilal'),
      TeamMemberEntity(name: 'Kamil Hassan'),
      TeamMemberEntity(name: 'Zainullah'),
    ];
  }

  /// Waits for the splash screen display duration.
  Future<void> waitSplashDuration() async {
    await Future<void>.delayed(const Duration(milliseconds: 2500));
  }

  /// Returns true if the user has already completed or skipped onboarding.
  Future<bool> hasSeenOnboarding() {
    return SessionService.hasSeenOnboarding();
  }

  /// Returns the saved session if it is still valid (not expired).
  /// Automatically clears any expired session.
  Future<SessionData?> getValidSession() async {
    final isValid = await SessionService.isSessionValid();
    if (!isValid) {
      await SessionService.clearSession();
      return null;
    }
    return SessionService.getSavedSession();
  }
}
