import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/user_entity.dart';
import '../domain/booking_entity.dart';

/// Customer-side repository backed strictly by live Supabase queries.
class CustomerRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<UserEntity>> fetchProviders() async {
    dynamic rows;
    try {
      rows = await _supabase
          .from('profiles')
          .select('*, reviews(*)')
          .eq('role', 'provider');
    } catch (_) {
      rows = await _supabase.from('profiles').select('*').eq('role', 'provider');
    }

    return (rows as List)
        .whereType<Map>()
        .map((row) => UserEntity.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<BookingEntity> createBooking({
    required String customerId,
    required UserEntity provider,
    required String requirement,
  }) async {
    final row = await _supabase
        .from('bookings')
        .insert({
          'customer_id': customerId,
          'provider_id': provider.id,
          'category': provider.category.name,
          'requirement': requirement.trim(),
          'status': 'pending',
        })
        .select()
        .single();

    return BookingEntity.fromJson(Map<String, dynamic>.from(row)).copyWith(
      providerName: provider.fullName,
      providerPhone: provider.phone,
      category: provider.category,
    );
  }

  Future<ReviewEntity> addReview({
    required String providerId,
    required String reviewerName,
    required int rating,
    required String comment,
  }) async {
    final row = await _supabase
        .from('reviews')
        .insert({
          'provider_id': providerId,
          'reviewer_name': reviewerName.trim().isNotEmpty
              ? reviewerName.trim()
              : 'Customer',
          'rating': rating.clamp(1, 5),
          'comment': comment.trim(),
        })
        .select()
        .single();

    return ReviewEntity.fromJson(Map<String, dynamic>.from(row));
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    try {
      return await _supabase
          .from('profiles')
          .select('*, reviews(*)')
          .eq('id', userId)
          .maybeSingle();
    } catch (_) {
      return await _supabase
          .from('profiles')
          .select('*')
          .eq('id', userId)
          .maybeSingle();
    }
  }

  /// Fetches ALL bookings for the logged-in customer (pending, accepted,
  /// completed, declined), ordered newest first, with provider profile details.
  Future<List<BookingEntity>> fetchCustomerBookings(String customerId) async {
    dynamic rows;
    try {
      rows = await _supabase
          .from('bookings')
          .select(
            '*, provider_profiles:profiles!bookings_provider_id_fkey(id, full_name, category, phone)',
          )
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);
    } catch (_) {
      rows = await _supabase
          .from('bookings')
          .select('*')
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);
    }

    return (rows as List)
        .whereType<Map>()
        .map((row) => BookingEntity.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  List<UserEntity> filterProviders({
    required List<UserEntity> allProviders,
    ServiceCategory? category,
    String query = '',
  }) {
    final cleanQuery = query.trim().toLowerCase();
    return allProviders.where((p) {
      final matchesCategory = category == null || p.category == category;
      final matchesQuery =
          cleanQuery.isEmpty ||
          p.fullName.toLowerCase().contains(cleanQuery) ||
          p.specialty.toLowerCase().contains(cleanQuery) ||
          p.category.label.toLowerCase().contains(cleanQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  BookingEntity buildBooking({
    required UserEntity customer,
    required UserEntity provider,
    required String requirement,
  }) {
    return BookingEntity(
      id: 'req_${DateTime.now().millisecondsSinceEpoch}',
      customerId: customer.id,
      providerId: provider.id,
      providerName: provider.fullName,
      providerPhone: provider.phone,
      category: provider.category,
      customerName: customer.fullName,
      customerPhone: customer.phone,
      customerAddress: customer.address,
      customerInitials: customer.initials,
      requirement: requirement.trim(),
      timeAgo: 'Just now',
      createdAt: DateTime.now(),
      status: BookingStatus.pending,
    );
  }
}
