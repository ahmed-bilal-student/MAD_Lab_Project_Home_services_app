import '../../auth/domain/user_entity.dart';

class ProviderStatsEntity {
  final double rating;
  final int totalReviews;
  final int jobsCompleted;
  final ServiceCategory activeCategory;
  final bool isOnline;

  const ProviderStatsEntity({
    required this.rating,
    required this.totalReviews,
    required this.jobsCompleted,
    required this.activeCategory,
    required this.isOnline,
  });
}
