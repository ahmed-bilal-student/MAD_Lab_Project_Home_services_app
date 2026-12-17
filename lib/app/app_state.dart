import 'package:flutter/foundation.dart';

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
  final String _activeProviderId = 'prov_1';

  AppState() {
    _currentCustomer = _customerRepository.getInitialCustomer();
    _providers = _customerRepository.getInitialProviders();
    _bookings = _providerRepository.getInitialBookings();
  }

  // --- Getters ---

  AppMode get activeMode => _activeMode;
  bool get isLoggedIn => _isLoggedIn;
  String? get loggedInEmail => _loggedInEmail;
  UserEntity get currentCustomer => _currentCustomer;
  List<UserEntity> get providers => List.unmodifiable(_providers);
  List<BookingEntity> get bookings => List.unmodifiable(_bookings);

  UserEntity get currentProvider {
    return _providers.firstWhere(
      (p) => p.id == _activeProviderId,
      orElse: () => _providers.first,
    );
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

  void restoreSession(SessionData session) {
    final restoredMode = session.role == 'provider'
        ? AppMode.provider
        : AppMode.customer;
    _activeMode = restoredMode;
    _isLoggedIn = true;
    _loggedInEmail = session.email;

    if (restoredMode == AppMode.customer) {
      updateCustomerProfile(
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
      updateProviderProfile(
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
  }

  Future<String?> login({
    required String email,
    required String password,
    required AppMode targetMode,
  }) async {
    final error = await _authRepository.login(
      email: email,
      password: password,
    );
    if (error != null) return error;

    final trimmedEmail = email.trim();
    _isLoggedIn = true;
    _loggedInEmail = trimmedEmail;
    _activeMode = targetMode;
    activeUser.email = trimmedEmail;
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
    String? localPhotoPath,
  }) async {
    final error = await _authRepository.signUp(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      address: address,
    );
    if (error != null) return error;

    updateCustomerProfile(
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
    );
    if (error != null) return error;

    updateProviderProfile(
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

  void createBookingRequest({
    required UserEntity provider,
    required String requirement,
  }) {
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
  }

  void updateBookingStatus(String requestId, BookingStatus status) {
    for (final req in _bookings) {
      if (req.id == requestId) {
        req.status = status;
        break;
      }
    }
    notifyListeners();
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

  void updateCustomerProfile({
    required String fullName,
    String? email,
    required String phone,
    required String address,
    String? localPhotoPath,
  }) {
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
    notifyListeners();
  }

  void updateProviderPhoto(String path) {
    currentProvider.localPhotoPath = path;
    notifyListeners();
  }

  void updateProviderProfile({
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
    notifyListeners();
  }

  void updateProviderCategory(ServiceCategory category) {
    currentProvider.category = category;
    notifyListeners();
  }
}
