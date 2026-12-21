import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import 'provider_detail_screen.dart';

/// Customer Home Screen — Live Supabase Plumbers & Electricians counts +
/// Top Rated Near You.
class UserHomeScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final ValueChanged<ServiceCategory?> onExploreProviders;

  const UserHomeScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onExploreProviders,
  });

  String _availabilityLabel(int count) {
    if (count == 0) return 'None available yet';
    return '$count available nearby';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final customer = appState.currentCustomer;
    final plumberCount = appState.plumberCount;
    final electricianCount = appState.electricianCount;

    final sortedProviders = List<UserEntity>.from(appState.providers)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final topProviders = sortedProviders.take(3).toList();

    final locationLine = customer.shortAddress.isNotEmpty
        ? customer.shortAddress
        : (customer.city.isNotEmpty ? customer.city : 'Welcome to GharFix');

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => context.read<AppState>().loadInitialData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 108.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  SquareIconButton(
                    icon: Icons.menu_rounded,
                    tooltip: 'Open Menu',
                    onTap: onOpenDrawer,
                  ),
                  10.wt,
                  const Expanded(child: GharFixBrand()),
                  8.wt,
                  ProfileAvatar(
                    initials: customer.initials,
                    size: 42,
                    radius: 14,
                  ),
                ],
              ),

              18.ht,
              Text(
                locationLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(
                  size: 11.5,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              4.ht,
              Text(
                'Need a trusted pro today?',
                style: AppTheme.heading(size: 23),
              ),
              16.ht,

              // Royal Cobalt Gradient Hero Banner
              Container(
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22.r),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.cobaltDeep],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Trusted Home Repairs',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.heading(
                              size: 15.5,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        8.wt,
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'Customer Mode',
                            style: AppTheme.body(
                              size: 10,
                              weight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    8.ht,
                    Text(
                      'Select a plumber or electrician. Cell numbers unlock automatically once the provider accepts your booking.',
                      style: AppTheme.body(
                        size: 11.5,
                        color: AppColors.plumberBg,
                        height: 1.5,
                      ),
                    ),
                    14.ht,
                    PrimaryButton(
                      label: 'Explore Providers',
                      onPressed: () => onExploreProviders(null),
                    ),
                  ],
                ),
              ),

              // Select Service Section
              20.ht,
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select Service',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTheme.heading(size: 15.5, weight: FontWeight.w600),
                    ),
                  ),
                  8.wt,
                  GestureDetector(
                    onTap: () => onExploreProviders(null),
                    child: Text(
                      'Browse all',
                      style: AppTheme.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              12.ht,

              // 2-Column Service Category Grid (Live Supabase Counts)
              Row(
                children: [
                  Expanded(
                    child: _ServiceCategoryCard(
                      icon: Icons.build_outlined,
                      iconBg: AppColors.plumberBg,
                      iconColor: AppColors.plumberText,
                      title: 'Plumbers',
                      subtitle: _availabilityLabel(plumberCount),
                      onTap: () => onExploreProviders(ServiceCategory.plumber),
                    ),
                  ),
                  12.wt,
                  Expanded(
                    child: _ServiceCategoryCard(
                      icon: Icons.bolt_rounded,
                      iconBg: AppColors.electricianBg,
                      iconColor: AppColors.electricianText,
                      title: 'Electricians',
                      subtitle: _availabilityLabel(electricianCount),
                      onTap: () =>
                          onExploreProviders(ServiceCategory.electrician),
                    ),
                  ),
                ],
              ),

              // Top Rated Near You Section (Strictly Live Supabase Providers)
              20.ht,
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Top Rated Near You',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTheme.heading(size: 15.5, weight: FontWeight.w600),
                    ),
                  ),
                  8.wt,
                  GestureDetector(
                    onTap: () => onExploreProviders(null),
                    child: Text(
                      'View details',
                      style: AppTheme.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              12.ht,

              if (topProviders.isEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.engineering_rounded,
                        size: 32.sp,
                        color: AppColors.muted,
                      ),
                      8.ht,
                      Text(
                        'No service providers registered yet',
                        style: AppTheme.heading(size: 14.5),
                      ),
                      4.ht,
                      Text(
                        'Pull down to refresh once plumbers or electricians join.',
                        textAlign: TextAlign.center,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                )
              else
                ...topProviders.map((provider) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18.r),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ProviderDetailScreen(providerId: provider.id),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              ProfileAvatar(
                                initials: provider.initials,
                                size: 50,
                                radius: 14,
                                showBorder: true,
                              ),
                              12.wt,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      provider.fullName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body(
                                        size: 13.5,
                                        weight: FontWeight.w600,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    3.ht,
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.star_rounded,
                                          size: 14.sp,
                                          color: AppColors.starAmber,
                                        ),
                                        3.wt,
                                        Expanded(
                                          child: Text(
                                            '${provider.rating} (${provider.reviewCount} reviews)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.body(
                                              size: 11.5,
                                              color: AppColors.muted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              8.wt,
                              CategoryBadge(category: provider.category),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceCategoryCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ServiceCategoryCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, size: 22.sp, color: iconColor),
              ),
              10.ht,
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.heading(size: 14.5, weight: FontWeight.w700),
              ),
              2.ht,
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
