import 'package:flutter/material.dart';

import 'data/dummy_data.dart';
import 'models/app_models.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/user_home_screen.dart';
import 'screens/customer/user_profile_screen.dart';
import 'screens/customer/user_search_screen.dart';
import 'screens/provider/provider_profile_screen.dart';
import 'screens/provider/provider_requests_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_drawer.dart';
import 'widgets/common_widgets.dart';

void main() {
  runApp(const GharFixApp());
}

class GharFixApp extends StatelessWidget {
  const GharFixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GharFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppMode initialMode;

  const MainShell({
    super.key,
    this.initialMode = AppMode.customer,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late AppMode _activeMode;
  int _customerTabIndex = 0;
  int _providerTabIndex = 0;
  ServiceCategory? _searchCategoryFilter;

  @override
  void initState() {
    super.initState();
    _activeMode = widget.initialMode;
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _switchMode(AppMode mode) {
    setState(() {
      _activeMode = mode;
      if (mode == AppMode.customer) {
        _customerTabIndex = 0;
      } else {
        _providerTabIndex = 0;
      }
    });
  }

  void _openSearchWithCategory(ServiceCategory? category) {
    setState(() {
      _searchCategoryFilter = category;
      _customerTabIndex = 1;
    });
  }

  void _logout() {
    DummyData.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _refresh() {
    setState(() {});
  }

  Widget _buildActiveScreen() {
    if (_activeMode == AppMode.customer) {
      switch (_customerTabIndex) {
        case 0:
          return UserHomeScreen(
            onOpenDrawer: _openDrawer,
            onExploreProviders: _openSearchWithCategory,
            onRefreshParent: _refresh,
          );
        case 1:
          return UserSearchScreen(
            onOpenDrawer: _openDrawer,
            selectedCategory: _searchCategoryFilter,
            onCategoryChanged: (category) {
              setState(() => _searchCategoryFilter = category);
            },
            onRefreshParent: _refresh,
          );
        default:
          return UserProfileScreen(
            onOpenDrawer: _openDrawer,
            onRefreshParent: _refresh,
            onLogout: _logout,
          );
      }
    } else {
      switch (_providerTabIndex) {
        case 0:
          return ProviderRequestsScreen(
            onOpenDrawer: _openDrawer,
            onRefreshParent: _refresh,
          );
        default:
          return ProviderProfileScreen(
            onOpenDrawer: _openDrawer,
            onRefreshParent: _refresh,
            onLogout: _logout,
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = _activeMode == AppMode.customer;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      extendBody: true,
      drawer: AppDrawer(
        activeMode: _activeMode,
        onSelectMode: _switchMode,
      ),
      body: _buildActiveScreen(),
      bottomNavigationBar: FloatingBottomNav(
        currentIndex: isCustomer ? _customerTabIndex : _providerTabIndex,
        onTap: (index) {
          setState(() {
            if (isCustomer) {
              _customerTabIndex = index;
            } else {
              _providerTabIndex = index;
            }
          });
        },
        items: isCustomer
            ? const [
                FloatingNavItemData(
                  icon: Icons.home_outlined,
                  label: 'Home',
                ),
                FloatingNavItemData(
                  icon: Icons.search_rounded,
                  label: 'Search',
                ),
                FloatingNavItemData(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                ),
              ]
            : const [
                FloatingNavItemData(
                  icon: Icons.assignment_outlined,
                  label: 'Requests',
                ),
                FloatingNavItemData(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                ),
              ],
      ),
    );
  }
}
