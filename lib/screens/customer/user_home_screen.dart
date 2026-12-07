import 'package:flutter/material.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'provider_detail_screen.dart';

/// Screen 04 — User Home Screen (Customer Mode).
class UserHomeScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final ValueChanged<ServiceCategory?> onExploreProviders;
  final VoidCallback onRefreshParent;

  const UserHomeScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onExploreProviders,
    required this.onRefreshParent,
  });

  @override
  Widget build(BuildContext context) {
    final customer = DummyData.currentCustomer;
    final topProviders = DummyData.providers.take(3).toList();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 108),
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
                const SizedBox(width: 10),
                const Expanded(child: GharFixBrand()),
                const SizedBox(width: 8),
                NetworkAvatar(
                  photoUrl: customer.photoUrl,
                  localPhotoPath: customer.localPhotoPath,
                  initials: 'AB',
                  size: 42,
                  radius: 14,
                ),
              ],
            ),

            const SizedBox(height: 18),
            Text(
              'Hayatabad Phase 1, ${customer.city}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w500,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Need a trusted pro today?',
              style: AppTheme.heading(size: 23),
            ),
            const SizedBox(height: 16),

            // Royal Cobalt Gradient Hero Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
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
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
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
                  const SizedBox(height: 8),
                  Text(
                    'Select a plumber or electrician. Cell numbers unlock automatically once the provider accepts your booking.',
                    style: AppTheme.body(
                      size: 11.5,
                      color: AppColors.plumberBg,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Explore Providers',
                    onPressed: () => onExploreProviders(null),
                  ),
                ],
              ),
            ),

            // Select Service Section
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Select Service',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 12),

            // 2-Column Service Category Grid
            Row(
              children: [
                Expanded(
                  child: _ServiceCategoryCard(
                    icon: Icons.build_outlined,
                    iconBg: AppColors.plumberBg,
                    iconColor: AppColors.plumberText,
                    title: 'Plumbers',
                    subtitle: '18 available nearby',
                    onTap: () => onExploreProviders(ServiceCategory.plumber),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ServiceCategoryCard(
                    icon: Icons.bolt_rounded,
                    iconBg: AppColors.electricianBg,
                    iconColor: AppColors.electricianText,
                    title: 'Electricians',
                    subtitle: '14 available nearby',
                    onTap: () =>
                        onExploreProviders(ServiceCategory.electrician),
                  ),
                ),
              ],
            ),

            // Top Rated Near You Section
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Top Rated Near You',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 12),

            ...topProviders.map((provider) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProviderDetailScreen(provider: provider),
                        ),
                      );
                      onRefreshParent();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          NetworkAvatar(
                            photoUrl: provider.photoUrl,
                            localPhotoPath: provider.localPhotoPath,
                            initials: provider.fullName
                                .substring(0, 2)
                                .toUpperCase(),
                            size: 50,
                            radius: 14,
                            showBorder: true,
                          ),
                          const SizedBox(width: 12),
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
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: AppColors.starAmber,
                                    ),
                                    const SizedBox(width: 3),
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
                          const SizedBox(width: 8),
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
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.heading(size: 14.5, weight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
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
