import '../../auth/domain/user_entity.dart';

enum BookingStatus { pending, accepted, declined }

class ReviewEntity {
  final String id;
  final String reviewerName;
  final int rating;
  final String comment;

  const ReviewEntity({
    required this.id,
    required this.reviewerName,
    required this.rating,
    required this.comment,
  });
}

class BookingEntity {
  final String id;
  final String providerId;
  final String providerName;
  final ServiceCategory category;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String? customerPhotoUrl;
  final String? customerLocalPhotoPath;
  final String customerInitials;
  final String requirement;
  final String timeAgo;
  BookingStatus status;

  BookingEntity({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.category,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    this.customerPhotoUrl,
    this.customerLocalPhotoPath,
    required this.customerInitials,
    required this.requirement,
    required this.timeAgo,
    required this.status,
  });
}
