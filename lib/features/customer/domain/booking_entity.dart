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

  factory ReviewEntity.fromJson(Map<String, dynamic> json) {
    return ReviewEntity(
      id: json['id']?.toString() ?? '',
      reviewerName:
          json['reviewer_name'] as String? ??
          json['reviewerName'] as String? ??
          '',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String? ?? '',
    );
  }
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

  factory BookingEntity.fromJson(Map<String, dynamic> json) {
    BookingStatus status;
    switch (json['status']) {
      case 'accepted':
        status = BookingStatus.accepted;
        break;
      case 'declined':
        status = BookingStatus.declined;
        break;
      default:
        status = BookingStatus.pending;
    }

    Map<String, dynamic>? customerProfile;
    final rawCustomer = json['customer_profiles'] ?? json['profiles'];
    if (rawCustomer is Map) {
      customerProfile = Map<String, dynamic>.from(rawCustomer);
    } else if (rawCustomer is List && rawCustomer.isNotEmpty) {
      final first = rawCustomer.first;
      if (first is Map) {
        customerProfile = Map<String, dynamic>.from(first);
      }
    }

    final customerName =
        customerProfile?['full_name'] as String? ??
        json['customer_name'] as String? ??
        '';
    final initials = customerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    final providerProfile = json['provider_profiles'];
    Map<String, dynamic>? providerData;
    if (providerProfile is Map) {
      providerData = Map<String, dynamic>.from(providerProfile);
    }

    return BookingEntity(
      id: json['id']?.toString() ?? '',
      providerId:
          json['provider_id']?.toString() ??
          providerData?['id']?.toString() ??
          '',
      providerName:
          providerData?['full_name'] as String? ??
          json['provider_name'] as String? ??
          '',
      category: json['category'] == 'electrician'
          ? ServiceCategory.electrician
          : ServiceCategory.plumber,
      customerName: customerName,
      customerPhone:
          customerProfile?['phone'] as String? ??
          json['customer_phone'] as String? ??
          '',
      customerAddress:
          customerProfile?['address'] as String? ??
          json['customer_address'] as String? ??
          '',
      customerPhotoUrl:
          customerProfile?['photo_url'] as String? ??
          json['customer_photo_url'] as String?,
      customerInitials: initials.isEmpty ? 'GF' : initials,
      requirement: json['requirement'] as String? ?? '',
      timeAgo: json['created_at']?.toString() ?? 'Just now',
      status: status,
    );
  }
}
