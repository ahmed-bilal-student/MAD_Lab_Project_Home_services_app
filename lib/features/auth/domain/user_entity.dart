import '../../customer/domain/booking_entity.dart';

enum AppMode { customer, provider }

enum ServiceCategory { plumber, electrician }

extension ServiceCategoryX on ServiceCategory {
  String get label =>
      this == ServiceCategory.plumber ? 'Plumber' : 'Electrician';

  String get pluralLabel =>
      this == ServiceCategory.plumber ? 'Plumbers' : 'Electricians';

  String get requestLabel => this == ServiceCategory.plumber
      ? 'Plumbing Request'
      : 'Electrical Request';
}

/// Simple, unified UserEntity representing either a Customer or a Service Provider.
/// Intentionally has NO CNIC field per project requirements.
class UserEntity {
  final String id;
  String fullName;
  String email;
  String phone;
  String address;
  String city;
  String photoUrl;
  String? localPhotoPath;
  AppMode role;

  // Provider-specific fields
  ServiceCategory category;
  String specialty;
  double rating;
  int reviewCount;
  int yearsExperience;
  int jobsCompleted;
  bool isOnline;
  final List<ReviewEntity> reviews;

  // Customer-specific fields
  int completedBookings;

  UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.photoUrl,
    this.localPhotoPath,
    required this.role,
    this.category = ServiceCategory.plumber,
    this.specialty = '',
    this.rating = 4.9,
    this.reviewCount = 0,
    this.yearsExperience = 3,
    this.jobsCompleted = 0,
    this.isOnline = true,
    List<ReviewEntity> reviews = const [],
    this.completedBookings = 0,
  }) : reviews = List<ReviewEntity>.from(reviews);

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    final role = json['role'] == 'provider'
        ? AppMode.provider
        : AppMode.customer;
    final rawReviews = json['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
              .whereType<Map>()
              .map(
                (review) =>
                    ReviewEntity.fromJson(Map<String, dynamic>.from(review)),
              )
              .toList()
        : <ReviewEntity>[];

    return UserEntity(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      photoUrl: json['photo_url'] as String? ?? '',
      role: role,
      category: json['category'] == 'electrician'
          ? ServiceCategory.electrician
          : ServiceCategory.plumber,
      specialty: json['specialty'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      reviewCount: json['review_count'] as int? ?? reviews.length,
      yearsExperience: json['years_experience'] as int? ?? 3,
      jobsCompleted: json['jobs_completed'] as int? ?? 0,
      isOnline: json['is_online'] as bool? ?? true,
      reviews: reviews,
      completedBookings: json['completed_bookings'] as int? ?? 0,
    );
  }

  String get maskedPhone {
    if (phone.length >= 8) {
      final dashIndex = phone.indexOf('-');
      if (dashIndex != -1) {
        return '${phone.substring(0, dashIndex + 1)}XXXXXXX';
      }
      return '${phone.substring(0, 7)}-XXXXXXX';
    }
    return '+92 300-XXXXXXX';
  }

  String get shortAddress {
    final parts = address.split(',');
    if (parts.length >= 3) {
      return '${parts[0].trim()}, ${parts[2].trim()}';
    }
    return address;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) return 'GF';
    return parts.map((p) => p[0].toUpperCase()).join();
  }
}
