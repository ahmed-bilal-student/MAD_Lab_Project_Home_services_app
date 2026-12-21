import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/services/session_service.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/domain/user_entity.dart';
import '../features/customer/data/customer_repository.dart';
import '../features/customer/domain/booking_entity.dart';
import '../features/provider/data/provider_repository.dart';
import '../features/provider/domain/provider_stats_entity.dart';

/// Single shared ChangeNotifier state for GharFix.
/// Keeps auth session, active role, profiles, providers, and bookings in one
/// simple, Supabase-backed place.
class AppState extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final CustomerRepository _customerRepository = CustomerRepository();
  final ProviderRepository _providerRepository = ProviderRepository();

  AppMode _activeMode = AppMode.customer;
  bool _isLoggedIn = false;
  bool _isLoadingData = false;
  String? _loggedInEmail;

  UserEntity _currentCustomer = UserEntity.empty(role: AppMode.customer);
  List<UserEntity> _providers = [];
  List<BookingEntity> _bookings = [];
  UserEntity _fallbackProvider = UserEntity.empty(role: AppMode.provider);
  String _activeProviderId = '';

  AppState() {
    unawaited(loadInitialData());
  }

  Future<void> loadInitialData() async {
    _isLoadingData = true;
    try {
      final fetchedProviders = await _customerRepository.fetchProviders();
      _providers = fetchedProviders;

      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        final profile = await _customerRepository.fetchProfile(userId);
        if (profile != null) {
          final roleStr =
              (profile['role']?.toString() ?? '').trim().toLowerCase();
          if (roleStr == 'provider') {
            _activeProviderId = userId;
            _activeMode = AppMode.provider;
            final liveProvider = UserEntity.fromJson(profile);
            _fallbackProvider = liveProvider;
            final existingIndex = _providers.indexWhere(
              (provider) => provider.id == userId,
            );
            if (existingIndex >= 0) {
              _providers[existingIndex] = liveProvider;
            } else {
              _providers.insert(0, liveProvider);
            }
          } else {
            _activeMode = AppMode.customer;
            _currentCustomer = UserEntity.fromJson(profile);
          }
        }
      }

      if (_activeMode == AppMode.provider) {
        final providerId = userId ?? _activeProviderId;
        if (providerId.isNotEmpty) {
          _bookings = await _providerRepository.fetchIncomingBookings(
            providerId,
          );
        } else {
          _bookings = [];
        }
      } else if (userId != null) {
        final fetchedBookings = await _customerRepository.fetchCustomerBookings(
          userId,
        );
        // Ensure each booking has provider details even if a join returned partial data.
        _bookings = fetchedBookings.map((booking) {
          final matchedProvider = getProviderById(booking.providerId);
          if (matchedProvider == null) return booking;
          return booking.copyWith(
            providerName: booking.providerName.isNotEmpty
                ? booking.providerName
                : matchedProvider.fullName,
            providerPhone: booking.providerPhone.isNotEmpty
                ? booking.providerPhone
                : matchedProvider.phone,
            category: matchedProvider.category,
          );
        }).toList();
      } else {
        _bookings = [];
      }
    } catch (error) {
      debugPrint('Supabase data loading failed: $error');
    } finally {
      _isLoadingData = false;
      notifyListeners();
    }
  }

  // --- Getters ---

  AppMode get activeMode => _activeMode;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoadingData => _isLoadingData;
  String? get loggedInEmail => _loggedInEmail;
  UserEntity get currentCustomer => _currentCustomer;
  List<UserEntity> get providers => List.unmodifiable(_providers);
  List<BookingEntity> get bookings => List.unmodifiable(_bookings);

  int get plumberCount =>
      _providers.where((p) => p.category == ServiceCategory.plumber).length;

  int get electricianCount =>
      _providers.where((p) => p.category == ServiceCategory.electrician).length;

  UserEntity get currentProvider {
    if (_providers.isEmpty) return _fallbackProvider;

    for (final provider in _providers) {
      if (provider.id == _activeProviderId) return provider;
    }

    for (final provider in _providers) {
      if (provider.role == AppMode.provider) return provider;
    }

    return _fallbackProvider;
  }

  UserEntity get activeUser =>
      _activeMode == AppMode.customer ? _currentCustomer : currentProvider;

  ProviderStatsEntity get currentProviderStats =>
      _providerRepository.buildStats(currentProvider);

  UserEntity? getProviderById(String id) {
    for (final provider in _providers) {
      if (provider.id == id) return provider;
    }
    return null;
  }

  List<UserEntity> filterProviders({
    ServiceCategory? category,
    String query = '',
  }) {
    return _customerRepository.filterProviders(
      allProviders: _providers,
      category: category,
      query: query,
    );
  }

  String get _activeCustomerId =>
      Supabase.instance.client.auth.currentUser?.id ?? _currentCustomer.id;

  /// All bookings belonging to the logged-in customer (pending, accepted,
  /// completed, declined), ordered newest first.
  List<BookingEntity> getCustomerBookings() {
    final currentId = _activeCustomerId;
    return _bookings.where((req) {
      if (req.customerId.isNotEmpty && currentId.isNotEmpty) {
        return req.customerId == currentId;
      }
      return _activeMode == AppMode.customer ||
          req.customerName == _currentCustomer.fullName;
    }).toList();
  }

  /// Active bookings shown in the Active Booking section (pending & accepted).
  List<BookingEntity> get activeCustomerBookings {
    return getCustomerBookings()
        .where(
          (req) =>
              req.status == BookingStatus.pending ||
              req.status == BookingStatus.accepted,
        )
        .toList();
  }

  /// Past/processed bookings shown in the Booking History section
  /// (accepted, completed, declined).
  List<BookingEntity> get customerBookingHistory {
    return getCustomerBookings()
        .where(
          (req) =>
              req.status == BookingStatus.accepted ||
              req.status == BookingStatus.completed ||
              req.status == BookingStatus.declined,
        )
        .toList();
  }

  BookingEntity? getCustomerBookingForProvider(String providerId) {
    final customerBookings = getCustomerBookings()
        .where(
          (req) =>
              req.providerId == providerId &&
              req.status != BookingStatus.declined,
        )
        .toList();
    if (customerBookings.isEmpty) return null;
    for (final req in customerBookings) {
      if (req.status == BookingStatus.accepted) return req;
    }
    for (final req in customerBookings) {
      if (req.status == BookingStatus.pending) return req;
    }
    return customerBookings.first;
  }

  bool isProviderUnlockedForCustomer(String providerId) {
    return getCustomerBookings().any(
      (req) =>
          req.providerId == providerId &&
          (req.status == BookingStatus.accepted ||
              req.status == BookingStatus.completed),
    );
  }

  int get completedCustomerBookingCount {
    return getCustomerBookings()
        .where((req) => req.status == BookingStatus.completed)
        .length;
  }

  int get acceptedCustomerRequestCount {
    return getCustomerBookings()
        .where((req) => req.status == BookingStatus.accepted)
        .length;
  }

  List<BookingEntity> getProviderRequests(BookingStatus status) {
    return _providerRepository.filterByStatus(_bookings, status);
  }

  // --- Auth Actions ---

  Future<void> _persistActiveSession() async {
    final user = activeUser;
    await SessionService.saveSession(
      email: _loggedInEmail ?? user.email,
      role: _activeMode == AppMode.provider ? 'provider' : 'customer',
      name: user.fullName,
      phone: user.phone,
      address: user.address,
    );
  }

  Future<void> restoreSession(SessionData session) async {
    final restoredMode = session.role == 'provider'
        ? AppMode.provider
        : AppMode.customer;
    _activeMode = restoredMode;
    _isLoggedIn = true;
    _loggedInEmail = session.email;
    await loadInitialData();
  }

  Future<String?> login({
    required String email,
    required String password,
    required AppMode targetMode,
  }) async {
    final error = await _authRepository.login(email: email, password: password);
    if (error != null) return error;

    final trimmedEmail = email.trim();
    _isLoggedIn = true;
    _loggedInEmail = trimmedEmail;
    _activeMode = targetMode;
    await loadInitialData();
    await _persistActiveSession();
    notifyListeners();
    return null;
  }

  Future<String?> registerCustomer({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String address,
  }) async {
    final error = await _authRepository.signUp(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      address: address,
      role: 'customer',
    );
    if (error != null) return error;

    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    _currentCustomer = UserEntity(
      id: userId,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: '',
      role: AppMode.customer,
    );
    _isLoggedIn = true;
    _loggedInEmail = email.trim();
    _activeMode = AppMode.customer;
    await _persistActiveSession();
    await loadInitialData();
    notifyListeners();
    return null;
  }

  Future<String?> registerProvider({
    required ServiceCategory category,
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String address,
  }) async {
    final error = await _authRepository.signUp(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      address: address,
      role: 'provider',
      category: category.name,
    );
    if (error != null) return error;

    final newProviderId = Supabase.instance.client.auth.currentUser?.id ?? '';
    if (newProviderId.isNotEmpty) {
      _activeProviderId = newProviderId;
    }
    _activeMode = AppMode.provider;

    final liveProvider = UserEntity(
      id: newProviderId,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: '',
      role: AppMode.provider,
      category: category,
    );
    final existingIndex = _providers.indexWhere(
      (provider) => provider.id == liveProvider.id,
    );
    if (existingIndex >= 0) {
      _providers[existingIndex] = liveProvider;
    } else {
      _providers.insert(0, liveProvider);
    }
    _fallbackProvider = liveProvider;

    _isLoggedIn = true;
    _loggedInEmail = email.trim();
    _activeMode = AppMode.provider;
    await _persistActiveSession();
    await loadInitialData();
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _isLoggedIn = false;
    _loggedInEmail = null;
    _bookings = [];
    notifyListeners();
  }

  // --- Customer & Provider Mutations ---

  Future<void> createBookingRequest({
    required UserEntity provider,
    required String requirement,
  }) async {
    final trimmed = requirement.trim();
    if (trimmed.isEmpty) return;

    final optimisticBooking = _customerRepository.buildBooking(
      customer: _currentCustomer,
      provider: provider,
      requirement: trimmed,
    );
    _bookings.insert(0, optimisticBooking);
    notifyListeners();

    try {
      final customerId = _activeCustomerId;
      await _customerRepository.createBooking(
        customerId: customerId,
        provider: provider,
        requirement: trimmed,
      );
      await loadInitialData();
    } catch (error) {
      debugPrint('Booking creation failed: $error');
    }
  }

  Future<void> updateBookingStatus(
    String requestId,
    BookingStatus status,
  ) async {
    for (final req in _bookings) {
      if (req.id == requestId) {
        req.status = status;
        break;
      }
    }
    notifyListeners();

    try {
      await _providerRepository.updateBookingStatus(requestId, status);
    } catch (error) {
      debugPrint('Booking status update failed: $error');
    }
  }

  Future<String?> addProviderReview({
    required String providerId,
    required int rating,
    required String comment,
  }) async {
    final trimmed = comment.trim();
    if (trimmed.isEmpty) return 'Please write a review comment.';

    final provider = getProviderById(providerId);
    if (provider == null) return 'Provider not found.';

    final clampedRating = rating.clamp(1, 5);
    final reviewerName = _currentCustomer.fullName.trim().isNotEmpty
        ? _currentCustomer.fullName.trim()
        : 'Customer';

    try {
      final savedReview = await _customerRepository.addReview(
        providerId: providerId,
        reviewerName: reviewerName,
        rating: clampedRating,
        comment: trimmed,
      );

      provider.reviews.insert(0, savedReview);
      provider.reviewCount = provider.reviews.length;
      final total = provider.reviews.fold<int>(0, (sum, r) => sum + r.rating);
      provider.rating = double.parse(
        (total / provider.reviews.length).toStringAsFixed(1),
      );
      notifyListeners();

      await loadInitialData();
      return null;
    } catch (error) {
      debugPrint('Review submission failed: $error');
      return 'Could not save review. Please check Supabase permissions and try again.';
    }
  }

  Future<void> updateCustomerProfile({
    required String fullName,
    String? email,
    required String phone,
    required String address,
  }) async {
    final oldName = _currentCustomer.fullName;
    _currentCustomer.fullName = fullName.trim();
    if (email != null && email.trim().isNotEmpty) {
      _currentCustomer.email = email.trim();
    }
    _currentCustomer.phone = phone.trim();
    _currentCustomer.address = address.trim();

    for (var i = 0; i < _bookings.length; i++) {
      final req = _bookings[i];
      if (req.customerName == oldName) {
        _bookings[i] = req.copyWith(
          customerName: _currentCustomer.fullName,
          customerPhone: _currentCustomer.phone,
          customerAddress: _currentCustomer.address,
          customerInitials: _currentCustomer.initials,
        );
      }
    }
    try {
      await _authRepository.updateProfile(
        fullName: _currentCustomer.fullName,
        email: _currentCustomer.email,
        phone: _currentCustomer.phone,
        address: _currentCustomer.address,
        role: 'customer',
        category: _currentCustomer.category.name,
      );
    } catch (error) {
      debugPrint('Customer profile update failed: $error');
    }
    notifyListeners();
  }

  Future<void> updateProviderProfile({
    required ServiceCategory category,
    required String fullName,
    required String email,
    required String phone,
    required String address,
  }) async {
    final provider = currentProvider;
    provider.category = category;
    provider.fullName = fullName.trim();
    provider.email = email.trim();
    provider.phone = phone.trim();
    provider.address = address.trim();
    try {
      await _authRepository.updateProfile(
        fullName: provider.fullName,
        email: provider.email,
        phone: provider.phone,
        address: provider.address,
        role: 'provider',
        category: provider.category.name,
      );
    } catch (error) {
      debugPrint('Provider profile update failed: $error');
    }
    notifyListeners();
  }

  Future<void> updateProviderCategory(ServiceCategory category) async {
    final provider = currentProvider;
    provider.category = category;
    notifyListeners();
    try {
      await _authRepository.updateProfile(
        fullName: provider.fullName,
        email: provider.email,
        phone: provider.phone,
        address: provider.address,
        role: 'provider',
        category: provider.category.name,
      );
    } catch (error) {
      debugPrint('Provider category update failed: $error');
    }
  }
}
