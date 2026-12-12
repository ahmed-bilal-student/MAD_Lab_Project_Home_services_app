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

  /// Waits for the splash duration and checks whether a valid session token
  /// exists via [SessionService].
  Future<bool> checkInitialSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    return SessionService.hasValidToken();
  }
}
