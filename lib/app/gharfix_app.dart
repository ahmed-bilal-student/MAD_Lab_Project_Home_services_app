import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/config/responsive_config.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_drawer.dart';
import '../features/auth/domain/user_entity.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/customer/presentation/user_home_screen.dart';
import '../features/customer/presentation/user_profile_screen.dart';
import '../features/customer/presentation/user_search_screen.dart';
import '../features/provider/presentation/provider_profile_screen.dart';
import '../features/provider/presentation/provider_requests_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import 'app_state.dart';

class GharFixApp extends StatelessWidget {
  const GharFixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'GharFix',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return LayoutBuilder(
            builder: (layoutContext, constraints) {
              ResponsiveConfig.init(layoutContext);
              return child ?? const SizedBox.shrink();
            },
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}

/// Unified shell hosting Customer Mode (3-tab bottom nav) and Service Provider
/// Mode (2-tab bottom nav) with the shared AppDrawer.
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

  int _customerTabIndex = 0;
  int _providerTabIndex = 0;
  ServiceCategory? _searchCategoryFilter;

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _openSearchWithCategory(ServiceCategory? category) {
    setState(() {
      _searchCategoryFilter = category;
      _customerTabIndex = 1;
    });
  }

  Future<void> _handleLogout() async {
    final appState = context.read<AppState>();
    final currentMode = appState.activeMode;
    await appState.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(initialMode: currentMode),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeMode = context.watch<AppState>().activeMode;
    final isCustomer = activeMode == AppMode.customer;

    Widget bodyScreen;
    if (isCustomer) {
      switch (_customerTabIndex) {
        case 0:
          bodyScreen = UserHomeScreen(
            onOpenDrawer: _openDrawer,
            onExploreProviders: _openSearchWithCategory,
          );
          break;
        case 1:
          bodyScreen = UserSearchScreen(
            onOpenDrawer: _openDrawer,
            selectedCategory: _searchCategoryFilter,
            onCategoryChanged: (category) {
              setState(() => _searchCategoryFilter = category);
            },
          );
          break;
        default:
          bodyScreen = UserProfileScreen(
            onOpenDrawer: _openDrawer,
            onLogout: _handleLogout,
          );
      }
    } else {
      switch (_providerTabIndex) {
        case 0:
          bodyScreen = ProviderRequestsScreen(onOpenDrawer: _openDrawer);
          break;
        default:
          bodyScreen = ProviderProfileScreen(
            onOpenDrawer: _openDrawer,
            onLogout: _handleLogout,
          );
      }
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      extendBody: true,
      drawer: const AppDrawer(),
      body: bodyScreen,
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
          context.read<AppState>().loadInitialData();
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
