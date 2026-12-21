import '../../auth/domain/user_entity.dart';

enum BookingStatus { pending, accepted, completed, declined }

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
  final String customerId;
  final String providerId;
  final String providerName;
  final String providerPhone;
  final ServiceCategory category;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String customerInitials;
  final String requirement;
  final String timeAgo;
  final DateTime? createdAt;
  BookingStatus status;

  BookingEntity({
    required this.id,
    this.customerId = '',
    required this.providerId,
    required this.providerName,
    this.providerPhone = '',
    required this.category,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.customerInitials,
    required this.requirement,
    required this.timeAgo,
    this.createdAt,
    required this.status,
  });

  String get providerInitials {
    final parts = providerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) return 'GF';
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  String get formattedDate {
    final dt = createdAt?.toLocal();
    if (dt == null) return timeAgo;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  BookingEntity copyWith({
    String? providerName,
    String? providerPhone,
    ServiceCategory? category,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? customerInitials,
    BookingStatus? status,
  }) {
    return BookingEntity(
      id: id,
      customerId: customerId,
      providerId: providerId,
      providerName: providerName ?? this.providerName,
      providerPhone: providerPhone ?? this.providerPhone,
      category: category ?? this.category,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      customerInitials: customerInitials ?? this.customerInitials,
      requirement: requirement,
      timeAgo: timeAgo,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  factory BookingEntity.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        (json['status']?.toString() ?? 'pending').trim().toLowerCase();
    BookingStatus status;
    switch (rawStatus) {
      case 'accepted':
        status = BookingStatus.accepted;
        break;
      case 'completed':
        status = BookingStatus.completed;
        break;
      case 'declined':
      case 'rejected':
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

    Map<String, dynamic>? providerData;
    final rawProvider = json['provider_profiles'];
    if (rawProvider is Map) {
      providerData = Map<String, dynamic>.from(rawProvider);
    } else if (rawProvider is List && rawProvider.isNotEmpty) {
      final first = rawProvider.first;
      if (first is Map) {
        providerData = Map<String, dynamic>.from(first);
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

    final rawCategory =
        (json['category'] ?? providerData?['category'] ?? 'plumber')
            .toString()
            .trim()
            .toLowerCase();

    final createdAtStr = json['created_at']?.toString();
    final parsedCreatedAt =
        createdAtStr != null ? DateTime.tryParse(createdAtStr) : null;

    return BookingEntity(
      id: json['id']?.toString() ?? '',
      customerId:
          json['customer_id']?.toString() ??
          customerProfile?['id']?.toString() ??
          '',
      providerId:
          json['provider_id']?.toString() ??
          providerData?['id']?.toString() ??
          '',
      providerName:
          providerData?['full_name'] as String? ??
          json['provider_name'] as String? ??
          '',
      providerPhone:
          providerData?['phone'] as String? ??
          json['provider_phone'] as String? ??
          '',
      category: rawCategory == 'electrician'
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
      customerInitials: initials.isEmpty ? 'GF' : initials,
      requirement: json['requirement'] as String? ?? '',
      timeAgo: _formatRelativeTime(parsedCreatedAt),
      createdAt: parsedCreatedAt,
      status: status,
    );
  }

  static String _formatRelativeTime(DateTime? dt) {
    if (dt == null) return 'Just now';
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]}';
  }
}
