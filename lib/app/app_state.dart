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
/// simple, Supabase-ready place.
class AppState extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final CustomerRepository _customerRepository = CustomerRepository();
  final ProviderRepository _providerRepository = ProviderRepository();

  AppMode _activeMode = AppMode.customer;
  bool _isLoggedIn = false;
  String? _loggedInEmail;

  late UserEntity _currentCustomer;
  late List<UserEntity> _providers;
  late List<BookingEntity> _bookings;
  late UserEntity _fallbackProvider;
  String _activeProviderId = 'prov_1';

  AppState() {
    _currentCustomer = _customerRepository.getInitialCustomer();
    _providers = _customerRepository.getInitialProviders();
    _fallbackProvider = _providers.first;
    _bookings = _providerRepository.getInitialBookings();
    unawaited(loadInitialData());
  }

  Future<void> loadInitialData() async {
    try {
      final fetchedProviders = await _customerRepository.fetchProviders();
      if (fetchedProviders.isNotEmpty) {
        _providers = fetchedProviders;
      }

      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        final profile = await _customerRepository.fetchProfile(userId);
        if (profile != null) {
          if (profile['role'] == 'provider') {
            _activeProviderId = userId;
            _activeMode = AppMode.provider;
            final liveProvider = UserEntity.fromJson(profile);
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
        final providerId =
            Supabase.instance.client.auth.currentUser?.id ?? _activeProviderId;
        _bookings = await _providerRepository.fetchIncomingBookings(providerId);
      } else if (userId != null) {
        _bookings = await _customerRepository.fetchCustomerBookings(userId);
      }
      notifyListeners();
    } catch (error) {
      debugPrint('Supabase data loading failed: $error');
    }
  }

  // --- Getters ---

  AppMode get activeMode => _activeMode;
  bool get isLoggedIn => _isLoggedIn;
  String? get loggedInEmail => _loggedInEmail;
  UserEntity get currentCustomer => _currentCustomer;
  List<UserEntity> get providers => List.unmodifiable(_providers);
  List<BookingEntity> get bookings => List.unmodifiable(_bookings);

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

  BookingEntity? getCustomerBookingForProvider(String providerId) {
    for (final req in _bookings) {
      if (req.providerId == providerId &&
          req.customerName == _currentCustomer.fullName &&
          req.status != BookingStatus.declined) {
        return req;
      }
    }
    return null;
  }

  bool isProviderUnlockedForCustomer(String providerId) {
    final req = getCustomerBookingForProvider(providerId);
    return req != null && req.status == BookingStatus.accepted;
  }

  List<BookingEntity> getCustomerBookings() {
    return _bookings
        .where(
          (req) =>
              req.customerName == _currentCustomer.fullName &&
              req.status != BookingStatus.declined,
        )
        .toList();
  }

  BookingEntity? getActiveCustomerBooking() {
    final list = getCustomerBookings();
    if (list.isEmpty) return null;
    for (final req in list) {
      if (req.status == BookingStatus.accepted) return req;
    }
    return list.first;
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
      photoPath: user.localPhotoPath,
    );
  }

  Future<void> restoreSession(SessionData session) async {
    final restoredMode = session.role == 'provider'
        ? AppMode.provider
        : AppMode.customer;
    _activeMode = restoredMode;
    _isLoggedIn = true;
    _loggedInEmail = session.email;

    if (restoredMode == AppMode.customer) {
      await updateCustomerProfile(
        fullName: session.name.isNotEmpty
            ? session.name
            : _currentCustomer.fullName,
        email: session.email,
        phone: session.phone.isNotEmpty
            ? session.phone
            : _currentCustomer.phone,
        address: session.address.isNotEmpty
            ? session.address
            : _currentCustomer.address,
        localPhotoPath: session.photoPath,
      );
    } else {
      final provider = currentProvider;
      await updateProviderProfile(
        category: provider.category,
        fullName: session.name.isNotEmpty ? session.name : provider.fullName,
        email: session.email,
        phone: session.phone.isNotEmpty ? session.phone : provider.phone,
        address: session.address.isNotEmpty
            ? session.address
            : provider.address,
        localPhotoPath: session.photoPath,
      );
    }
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
    activeUser.email = trimmedEmail;
    await _persistActiveSession();
    await loadInitialData();
    notifyListeners();
    return null;
  }

  Future<String?> registerCustomer({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String address,
    String? localPhotoPath,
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

    await updateCustomerProfile(
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
      localPhotoPath: localPhotoPath,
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
    String? localPhotoPath,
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

    final newProviderId = Supabase.instance.client.auth.currentUser?.id;
    if (newProviderId != null) {
      _activeProviderId = newProviderId;
    }
    _activeMode = AppMode.provider;

    final liveProvider = UserEntity(
      id: newProviderId ?? _activeProviderId,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: '',
      photoUrl: '',
      role: AppMode.provider,
      category: category,
      localPhotoPath: localPhotoPath,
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

    await updateProviderProfile(
      category: category,
      fullName: fullName,
      email: email,
      phone: phone,
      address: address,
      localPhotoPath: localPhotoPath,
    );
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
    notifyListeners();
  }

  // --- Customer & Provider Mutations ---

  Future<void> createBookingRequest({
    required UserEntity provider,
    required String requirement,
  }) async {
    final trimmed = requirement.trim();
    if (trimmed.isEmpty) return;

    _bookings.removeWhere(
      (r) =>
          r.providerId == provider.id &&
          r.customerName == _currentCustomer.fullName &&
          r.status != BookingStatus.accepted,
    );

    _bookings.insert(
      0,
      _customerRepository.buildBooking(
        customer: _currentCustomer,
        provider: provider,
        requirement: trimmed,
      ),
    );
    notifyListeners();

    try {
      final customerId =
          Supabase.instance.client.auth.currentUser?.id ?? _currentCustomer.id;
      await _customerRepository.createBooking(
        customerId: customerId,
        provider: provider,
        requirement: trimmed,
      );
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

  void addProviderReview({
    required String providerId,
    required int rating,
    required String comment,
  }) {
    final trimmed = comment.trim();
    if (trimmed.isEmpty) return;

    final provider = getProviderById(providerId);
    if (provider == null) return;

    final clampedRating = rating.clamp(1, 5);
    final previousTotal = provider.rating * provider.reviewCount;
    final newCount = provider.reviewCount + 1;
    final newAverage = (previousTotal + clampedRating) / newCount;

    provider.reviewCount = newCount;
    provider.rating = double.parse(newAverage.toStringAsFixed(1));
    provider.reviews.insert(
      0,
      ReviewEntity(
        id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
        reviewerName: _currentCustomer.fullName,
        rating: clampedRating,
        comment: trimmed,
      ),
    );
    notifyListeners();
  }

  void updateCustomerPhoto(String path) {
    _currentCustomer.localPhotoPath = path;
    notifyListeners();
  }

  Future<void> updateCustomerProfile({
    required String fullName,
    String? email,
    required String phone,
    required String address,
    String? localPhotoPath,
  }) async {
    final oldName = _currentCustomer.fullName;
    _currentCustomer.fullName = fullName.trim();
    if (email != null && email.trim().isNotEmpty) {
      _currentCustomer.email = email.trim();
    }
    _currentCustomer.phone = phone.trim();
    _currentCustomer.address = address.trim();
    if (localPhotoPath != null && localPhotoPath.isNotEmpty) {
      _currentCustomer.localPhotoPath = localPhotoPath;
    }

    for (var i = 0; i < _bookings.length; i++) {
      final req = _bookings[i];
      if (req.customerName == oldName) {
        _bookings[i] = BookingEntity(
          id: req.id,
          providerId: req.providerId,
          providerName: req.providerName,
          category: req.category,
          customerName: _currentCustomer.fullName,
          customerPhone: _currentCustomer.phone,
          customerAddress: _currentCustomer.address,
          customerPhotoUrl: _currentCustomer.photoUrl,
          customerLocalPhotoPath: _currentCustomer.localPhotoPath,
          customerInitials: _currentCustomer.initials,
          requirement: req.requirement,
          timeAgo: req.timeAgo,
          status: req.status,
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

  void updateProviderPhoto(String path) {
    currentProvider.localPhotoPath = path;
    notifyListeners();
  }

  Future<void> updateProviderProfile({
    required ServiceCategory category,
    required String fullName,
    required String email,
    required String phone,
    required String address,
    String? localPhotoPath,
  }) async {
    final provider = currentProvider;
    provider.category = category;
    provider.fullName = fullName.trim();
    provider.email = email.trim();
    provider.phone = phone.trim();
    provider.address = address.trim();
    if (localPhotoPath != null && localPhotoPath.isNotEmpty) {
      provider.localPhotoPath = localPhotoPath;
    }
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

  void updateProviderCategory(ServiceCategory category) {
    currentProvider.category = category;
    notifyListeners();
  }
}
