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

enum BookingStatus { pending, accepted, declined }

class CustomerProfile {
  String id;
  String fullName;
  String phone;
  String address;
  String city;
  String photoUrl;
  String? localPhotoPath;
  int completedBookings;

  CustomerProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.city,
    required this.photoUrl,
    this.localPhotoPath,
    required this.completedBookings,
  });

  String get shortAddress {
    final parts = address.split(',');
    if (parts.length >= 3) {
      return '${parts[0].trim()}, ${parts[2].trim()}';
    }
    return address;
  }

  String get eyebrowLocation {
    final parts = address.split(',');
    if (parts.length >= 2) {
      return '${parts[parts.length - 2].trim()}, ${parts.last.trim()}';
    }
    return city;
  }
}

class ReviewItem {
  final String id;
  final String reviewerName;
  final int rating;
  final String comment;

  const ReviewItem({
    required this.id,
    required this.reviewerName,
    required this.rating,
    required this.comment,
  });
}

class ServiceProvider {
  final String id;
  String fullName;
  ServiceCategory category;
  String specialty;
  String email;
  String phone;
  String address;
  String city;
  String photoUrl;
  String? localPhotoPath;
  double rating;
  int reviewCount;
  int yearsExperience;
  int jobsCompleted;
  bool isOnline;
  final List<ReviewItem> reviews;

  ServiceProvider({
    required this.id,
    required this.fullName,
    required this.category,
    required this.specialty,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.photoUrl,
    this.localPhotoPath,
    required this.rating,
    required this.reviewCount,
    required this.yearsExperience,
    required this.jobsCompleted,
    this.isOnline = true,
    required this.reviews,
  });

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
}

class BookingRequest {
  final String id;
  final String providerId;
  final String providerName;
  final ServiceCategory category;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String? customerPhotoUrl;
  final String customerInitials;
  final String requirement;
  final String timeAgo;
  BookingStatus status;

  BookingRequest({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.category,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    this.customerPhotoUrl,
    required this.customerInitials,
    required this.requirement,
    required this.timeAgo,
    required this.status,
  });
}
