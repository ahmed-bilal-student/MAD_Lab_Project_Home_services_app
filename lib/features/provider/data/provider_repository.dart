import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/user_entity.dart';
import '../../customer/domain/booking_entity.dart';
import '../domain/provider_stats_entity.dart';

/// Provider-side repository for incoming client requests and provider stats.
/// Ready to be replaced with Supabase queries later.
class ProviderRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<BookingEntity>> fetchIncomingBookings(String providerId) async {
    final rows = await _supabase
        .from('bookings')
        .select('*, customer_profiles:profiles!bookings_customer_id_fkey(*)')
        .eq('provider_id', providerId)
        .order('created_at', ascending: false);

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

  List<BookingEntity> getInitialBookings() {
    return [
      BookingEntity(
        id: 'req_1',
        providerId: 'prov_1',
        providerName: 'Kamran Khan',
        category: ServiceCategory.plumber,
        customerName: 'Ahmed Bilal',
        customerPhone: '+92 315-9042188',
        customerAddress:
            'House #14, Street 6, Sector E-2, Phase 1, Hayatabad, Peshawar',
        customerPhotoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
        customerInitials: 'AB',
        requirement: 'Kitchen sink main drain pipe is leaking badly and water valve needs replacement.',
        timeAgo: '5 mins ago',
        status: BookingStatus.pending,
      ),
      BookingEntity(
        id: 'req_2',
        providerId: 'prov_1',
        providerName: 'Kamran Khan',
        category: ServiceCategory.plumber,
        customerName: 'Salman Nisar',
        customerPhone: '+92 312-7745120',
        customerAddress:
            'Flat 302, Al-Haram Heights, University Road, Peshawar',
        customerPhotoUrl: null,
        customerInitials: 'SN',
        requirement: 'Bathroom water motor pressure switch not working; needs urgent inspection.',
        timeAgo: '18 mins ago',
        status: BookingStatus.pending,
      ),
      BookingEntity(
        id: 'req_3',
        providerId: 'prov_1',
        providerName: 'Kamran Khan',
        category: ServiceCategory.plumber,
        customerName: 'Farhan Ali',
        customerPhone: '+92 301-6629841',
        customerAddress: 'House #8, Street 2, Phase 4, Hayatabad, Peshawar',
        customerPhotoUrl: null,
        customerInitials: 'FA',
        requirement:
            'Overhead water tank float valve replacement and pipe sealing.',
        timeAgo: '2 hrs ago',
        status: BookingStatus.accepted,
      ),
    ];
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
