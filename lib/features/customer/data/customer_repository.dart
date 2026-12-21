import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/domain/user_entity.dart';
import '../domain/booking_entity.dart';

/// Customer-side repository holding dummy providers, search/filter logic,
/// and booking creation. Ready to swap with Supabase queries later.
class CustomerRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<UserEntity>> fetchProviders() async {
    final rows = await _supabase
        .from('profiles')
        .select('*, reviews(*)')
        .eq('role', 'provider');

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

    return BookingEntity.fromJson(row);
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    return await _supabase
        .from('profiles')
        .select('*')
        .eq('id', userId)
        .maybeSingle();
  }

  Future<List<BookingEntity>> fetchCustomerBookings(String customerId) async {
    final rows = await _supabase
        .from('bookings')
        .select('*, provider_profiles:profiles!bookings_provider_id_fkey(*)')
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);

    return (rows as List)
        .whereType<Map>()
        .map((row) => BookingEntity.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  UserEntity getInitialCustomer() {
    return UserEntity(
      id: 'cust_1',
      fullName: 'Ahmed Bilal',
      email: 'ahmed@gmail.com',
      phone: '+92 315-9042188',
      address: 'House #14, Street 6, Sector E-2, Phase 1, Hayatabad, Peshawar',
      city: 'Peshawar',
      photoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=85',
      role: AppMode.customer,
      completedBookings: 6,
    );
  }

  List<UserEntity> getInitialProviders() {
    return [
      UserEntity(
        id: 'prov_1',
        fullName: 'Kamran Khan',
        email: 'kamran.plumber@gmail.com',
        phone: '+92 300-9148273',
        address:
            'Shop #4, Karkhano Market Road, Phase 3 Chowk, Hayatabad, Peshawar',
        city: 'Peshawar',
        photoUrl: 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?auto=format&fit=crop&w=600&q=85',
        role: AppMode.provider,
        category: ServiceCategory.plumber,
        specialty: 'Senior Sanitary & Pipe Specialist',
        rating: 4.9,
        reviewCount: 84,
        yearsExperience: 6,
        jobsCompleted: 112,
        reviews: const [
          ReviewEntity(
            id: 'rev_1',
            reviewerName: 'Usman Tariq',
            rating: 5,
            comment: 'Fixed our kitchen sink leak within 30 minutes. Very polite and clean work.',
          ),
          ReviewEntity(
            id: 'rev_2',
            reviewerName: 'Ayesha Siddiqui',
            rating: 5,
            comment:
                'Arrived right on time after accepting the booking request.',
          ),
        ],
      ),
      UserEntity(
        id: 'prov_2',
        fullName: 'Tariq Mahmood',
        email: 'tariq.electric@gmail.com',
        phone: '+92 333-4829105',
        address: 'Shop #11, Saddar Bazaar, Peshawar',
        city: 'Peshawar',
        photoUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=600&q=85',
        role: AppMode.provider,
        category: ServiceCategory.electrician,
        specialty: 'UPS, Solar & Home Wiring Specialist',
        rating: 4.8,
        reviewCount: 62,
        yearsExperience: 8,
        jobsCompleted: 95,
        reviews: const [
          ReviewEntity(
            id: 'rev_3',
            reviewerName: 'Hamza Yousafzai',
            rating: 5,
            comment: 'Rewired our UPS inverter and main distribution board neatly with zero mess.',
          ),
          ReviewEntity(
            id: 'rev_4',
            reviewerName: 'Sanaullah Khan',
            rating: 5,
            comment: 'Quick fault detection and replaced the faulty circuit breaker safely.',
          ),
        ],
      ),
      UserEntity(
        id: 'prov_3',
        fullName: 'Bilal Afridi',
        email: 'bilal.sanitary@gmail.com',
        phone: '+92 345-8123904',
        address: 'Main University Town Market, Peshawar',
        city: 'Peshawar',
        photoUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=600&q=85',
        role: AppMode.provider,
        category: ServiceCategory.plumber,
        specialty: 'Water Motor & Geyser Installation',
        rating: 4.7,
        reviewCount: 41,
        yearsExperience: 5,
        jobsCompleted: 78,
        reviews: const [
          ReviewEntity(
            id: 'rev_5',
            reviewerName: 'Imran Shah',
            rating: 5,
            comment: 'Installed our instant gas geyser and checked all pipe joints thoroughly.',
          ),
        ],
      ),
      UserEntity(
        id: 'prov_4',
        fullName: 'Zeeshan Qureshi',
        email: 'zeeshan.power@gmail.com',
        phone: '+92 321-7654321',
        address: 'Tehkal Bala, University Road, Peshawar',
        city: 'Peshawar',
        photoUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=600&q=85',
        role: AppMode.provider,
        category: ServiceCategory.electrician,
        specialty: 'AC Wiring & Breaker Panel Expert',
        rating: 4.9,
        reviewCount: 53,
        yearsExperience: 7,
        jobsCompleted: 89,
        reviews: const [
          ReviewEntity(
            id: 'rev_6',
            reviewerName: 'Nadia Gul',
            rating: 5,
            comment: 'Very professional electrician. Fixed two ceiling fans and an AC power socket.',
          ),
        ],
      ),
    ];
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
      providerId: provider.id,
      providerName: provider.fullName,
      category: provider.category,
      customerName: customer.fullName,
      customerPhone: customer.phone,
      customerAddress: customer.address,
      customerPhotoUrl: customer.photoUrl,
      customerLocalPhotoPath: customer.localPhotoPath,
      customerInitials: customer.initials,
      requirement: requirement.trim(),
      timeAgo: 'Just now',
      status: BookingStatus.pending,
    );
  }
}
