import '../models/app_models.dart';

/// Centralized in-memory data store and dummy Auth helper for GharFix.
/// Structured cleanly so each method can be replaced by Supabase Auth & queries
/// (`supabase_flutter`) in the next phase without modifying UI screens.
class DummyData {
  // --- Dummy Auth State (Replace with Supabase Auth later) ---
  static bool isLoggedIn = false;
  static String? loggedInEmail;

  /// Validates that email ends with `@gmail.com` (case-insensitive) and
  /// password has at least 4 characters. Returns an error message or null on success.
  static String? loginWithGmail({
    required String email,
    required String password,
  }) {
    final trimmedEmail = email.trim();
    final lowerEmail = trimmedEmail.toLowerCase();
    final atIndex = lowerEmail.indexOf('@');

    if (trimmedEmail.isEmpty ||
        !lowerEmail.endsWith('@gmail.com') ||
        atIndex <= 0) {
      return 'Please enter a valid @gmail.com email address.';
    }

    if (password.trim().length < 4) {
      return 'Password must be at least 4 characters.';
    }

    isLoggedIn = true;
    loggedInEmail = trimmedEmail;
    return null;
  }

  static void logout() {
    isLoggedIn = false;
    loggedInEmail = null;
  }

  // --- Profiles & Directory ---
  static final CustomerProfile currentCustomer = CustomerProfile(
    id: 'cust_1',
    fullName: 'Ahmed Bilal',
    phone: '+92 315-9042188',
    address: 'House #14, Street 6, Sector E-2, Phase 1, Hayatabad, Peshawar',
    city: 'Peshawar',
    photoUrl:
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=85',
    completedBookings: 6,
  );

  static String activeProviderId = 'prov_1';

  static final List<ServiceProvider> providers = [
    ServiceProvider(
      id: 'prov_1',
      fullName: 'Kamran Khan',
      category: ServiceCategory.plumber,
      specialty: 'Senior Sanitary & Pipe Specialist',
      email: 'kamran.plumber@gmail.com',
      phone: '+92 300-9148273',
      address:
          'Shop #4, Karkhano Market Road, Phase 3 Chowk, Hayatabad, Peshawar',
      city: 'Peshawar',
      photoUrl:
          'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?auto=format&fit=crop&w=600&q=85',
      rating: 4.9,
      reviewCount: 84,
      yearsExperience: 6,
      jobsCompleted: 112,
      reviews: const [
        ReviewItem(
          id: 'rev_1',
          reviewerName: 'Usman Tariq',
          rating: 5,
          comment:
              'Fixed our kitchen sink leak within 30 minutes. Very polite and clean work.',
        ),
        ReviewItem(
          id: 'rev_2',
          reviewerName: 'Ayesha Siddiqui',
          rating: 5,
          comment: 'Arrived right on time after accepting the booking request.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'prov_2',
      fullName: 'Tariq Mahmood',
      category: ServiceCategory.electrician,
      specialty: 'UPS, Solar & Home Wiring Specialist',
      email: 'tariq.electric@gmail.com',
      phone: '+92 333-4829105',
      address: 'Shop #11, Saddar Bazaar, Peshawar',
      city: 'Peshawar',
      photoUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=600&q=85',
      rating: 4.8,
      reviewCount: 62,
      yearsExperience: 8,
      jobsCompleted: 95,
      reviews: const [
        ReviewItem(
          id: 'rev_3',
          reviewerName: 'Hamza Yousafzai',
          rating: 5,
          comment:
              'Rewired our UPS inverter and main distribution board neatly with zero mess.',
        ),
        ReviewItem(
          id: 'rev_4',
          reviewerName: 'Sanaullah Khan',
          rating: 5,
          comment:
              'Quick fault detection and replaced the faulty circuit breaker safely.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'prov_3',
      fullName: 'Bilal Afridi',
      category: ServiceCategory.plumber,
      specialty: 'Water Motor & Geyser Installation',
      email: 'bilal.sanitary@gmail.com',
      phone: '+92 345-8123904',
      address: 'Main University Town Market, Peshawar',
      city: 'Peshawar',
      photoUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=600&q=85',
      rating: 4.7,
      reviewCount: 41,
      yearsExperience: 5,
      jobsCompleted: 78,
      reviews: const [
        ReviewItem(
          id: 'rev_5',
          reviewerName: 'Imran Shah',
          rating: 5,
          comment:
              'Installed our instant gas geyser and checked all pipe joints thoroughly.',
        ),
      ],
    ),
    ServiceProvider(
      id: 'prov_4',
      fullName: 'Zeeshan Qureshi',
      category: ServiceCategory.electrician,
      specialty: 'AC Wiring & Breaker Panel Expert',
      email: 'zeeshan.power@gmail.com',
      phone: '+92 321-7654321',
      address: 'Tehkal Bala, University Road, Peshawar',
      city: 'Peshawar',
      photoUrl:
          'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=600&q=85',
      rating: 4.9,
      reviewCount: 53,
      yearsExperience: 7,
      jobsCompleted: 89,
      reviews: const [
        ReviewItem(
          id: 'rev_6',
          reviewerName: 'Nadia Gul',
          rating: 5,
          comment:
              'Very professional electrician. Fixed two ceiling fans and an AC power socket.',
        ),
      ],
    ),
  ];

  static final List<BookingRequest> bookingRequests = [
    BookingRequest(
      id: 'req_1',
      providerId: 'prov_1',
      providerName: 'Kamran Khan',
      category: ServiceCategory.plumber,
      customerName: 'Ahmed Bilal',
      customerPhone: '+92 315-9042188',
      customerAddress:
          'House #14, Street 6, Sector E-2, Phase 1, Hayatabad, Peshawar',
      customerPhotoUrl:
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
      customerInitials: 'AB',
      requirement:
          'Kitchen sink main drain pipe is leaking badly and water valve needs replacement.',
      timeAgo: '5 mins ago',
      status: BookingStatus.pending,
    ),
    BookingRequest(
      id: 'req_2',
      providerId: 'prov_1',
      providerName: 'Kamran Khan',
      category: ServiceCategory.plumber,
      customerName: 'Salman Nisar',
      customerPhone: '+92 312-7745120',
      customerAddress: 'Flat 302, Al-Haram Heights, University Road, Peshawar',
      customerPhotoUrl: null,
      customerInitials: 'SN',
      requirement:
          'Bathroom water motor pressure switch not working; needs urgent inspection.',
      timeAgo: '18 mins ago',
      status: BookingStatus.pending,
    ),
    BookingRequest(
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

  // --- Queries & Helpers ---

  static ServiceProvider get currentProvider {
    return providers.firstWhere(
      (p) => p.id == activeProviderId,
      orElse: () => providers.first,
    );
  }

  static ServiceProvider? getProviderById(String id) {
    for (final provider in providers) {
      if (provider.id == id) return provider;
    }
    return null;
  }

  static List<ServiceProvider> filterProviders({
    ServiceCategory? category,
    String query = '',
  }) {
    final cleanQuery = query.trim().toLowerCase();
    return providers.where((p) {
      final matchesCategory = category == null || p.category == category;
      final matchesQuery =
          cleanQuery.isEmpty ||
          p.fullName.toLowerCase().contains(cleanQuery) ||
          p.specialty.toLowerCase().contains(cleanQuery) ||
          p.category.label.toLowerCase().contains(cleanQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  static int countByCategory(ServiceCategory category) {
    return providers.where((p) => p.category == category).length;
  }

  static BookingRequest? getCustomerBookingForProvider(String providerId) {
    for (final req in bookingRequests) {
      if (req.providerId == providerId &&
          req.customerName == currentCustomer.fullName &&
          req.status != BookingStatus.declined) {
        return req;
      }
    }
    return null;
  }

  static bool isProviderUnlockedForCustomer(String providerId) {
    final req = getCustomerBookingForProvider(providerId);
    return req != null && req.status == BookingStatus.accepted;
  }

  static List<BookingRequest> getCustomerBookings() {
    return bookingRequests
        .where(
          (req) =>
              req.customerName == currentCustomer.fullName &&
              req.status != BookingStatus.declined,
        )
        .toList();
  }

  static BookingRequest? getActiveCustomerBooking() {
    final list = getCustomerBookings();
    if (list.isEmpty) return null;
    for (final req in list) {
      if (req.status == BookingStatus.accepted) return req;
    }
    return list.first;
  }

  static int get acceptedCustomerRequestCount {
    return getCustomerBookings()
        .where((req) => req.status == BookingStatus.accepted)
        .length;
  }

  static List<BookingRequest> getProviderRequests(BookingStatus status) {
    return bookingRequests.where((req) => req.status == status).toList();
  }

  // --- Mutations ---

  static void createBookingRequest({
    required ServiceProvider provider,
    required String requirement,
  }) {
    final trimmed = requirement.trim();
    if (trimmed.isEmpty) return;

    final initials = currentCustomer.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    bookingRequests.removeWhere(
      (r) =>
          r.providerId == provider.id &&
          r.customerName == currentCustomer.fullName &&
          r.status != BookingStatus.accepted,
    );

    bookingRequests.insert(
      0,
      BookingRequest(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        providerId: provider.id,
        providerName: provider.fullName,
        category: provider.category,
        customerName: currentCustomer.fullName,
        customerPhone: currentCustomer.phone,
        customerAddress: currentCustomer.address,
        customerPhotoUrl: currentCustomer.photoUrl,
        customerInitials: initials.isEmpty ? 'GF' : initials,
        requirement: trimmed,
        timeAgo: 'Just now',
        status: BookingStatus.pending,
      ),
    );
  }

  static void updateBookingStatus(String requestId, BookingStatus status) {
    for (final req in bookingRequests) {
      if (req.id == requestId) {
        req.status = status;
        break;
      }
    }
  }

  static void updateCustomerProfile({
    required String fullName,
    required String phone,
    required String address,
  }) {
    final oldName = currentCustomer.fullName;
    currentCustomer.fullName = fullName.trim();
    currentCustomer.phone = phone.trim();
    currentCustomer.address = address.trim();

    for (var i = 0; i < bookingRequests.length; i++) {
      final req = bookingRequests[i];
      if (req.customerName == oldName) {
        bookingRequests[i] = BookingRequest(
          id: req.id,
          providerId: req.providerId,
          providerName: req.providerName,
          category: req.category,
          customerName: currentCustomer.fullName,
          customerPhone: currentCustomer.phone,
          customerAddress: currentCustomer.address,
          customerPhotoUrl: req.customerPhotoUrl,
          customerInitials: req.customerInitials,
          requirement: req.requirement,
          timeAgo: req.timeAgo,
          status: req.status,
        );
      }
    }
  }

  static void updateProviderProfile({
    required ServiceCategory category,
    required String fullName,
    required String email,
    required String phone,
    required String address,
    String? localPhotoPath,
  }) {
    final provider = currentProvider;
    provider.category = category;
    provider.fullName = fullName.trim();
    provider.email = email.trim();
    provider.phone = phone.trim();
    provider.address = address.trim();
    if (localPhotoPath != null && localPhotoPath.isNotEmpty) {
      provider.localPhotoPath = localPhotoPath;
    }
  }

  static void updateProviderCategory(ServiceCategory category) {
    currentProvider.category = category;
  }
}
