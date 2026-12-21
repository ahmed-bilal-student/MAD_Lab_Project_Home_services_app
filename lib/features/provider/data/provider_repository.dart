import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/user_entity.dart';
import '../../customer/domain/booking_entity.dart';
import '../domain/provider_stats_entity.dart';

/// Provider-side repository for incoming client requests and provider stats.
class ProviderRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<BookingEntity>> fetchIncomingBookings(String providerId) async {
    dynamic rows;
    try {
      rows = await _supabase
          .from('bookings')
          .select('*, customer_profiles:profiles!bookings_customer_id_fkey(*)')
          .eq('provider_id', providerId)
          .order('created_at', ascending: false);
    } catch (_) {
      rows = await _supabase
          .from('bookings')
          .select('*')
          .eq('provider_id', providerId)
          .order('created_at', ascending: false);
    }

    return (rows as List)
        .whereType<Map>()
        .map((row) => BookingEntity.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> updateBookingStatus(
    String bookingId,
    BookingStatus status,
  ) async {
    await _supabase
        .from('bookings')
        .update({'status': status.name})
        .eq('id', bookingId);
  }

  List<BookingEntity> filterByStatus(
    List<BookingEntity> allBookings,
    BookingStatus status,
  ) {
    return allBookings.where((req) => req.status == status).toList();
  }

  ProviderStatsEntity buildStats(UserEntity provider) {
    return ProviderStatsEntity(
      rating: provider.rating,
      totalReviews: provider.reviewCount,
      jobsCompleted: provider.jobsCompleted,
      activeCategory: provider.category,
      isOnline: provider.isOnline,
    );
  }
}
