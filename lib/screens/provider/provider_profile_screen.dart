import 'package:flutter/material.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'provider_registration_screen.dart';

/// Screen 09 — Provider Profile Screen (Service Provider Mode).
/// Contains NO CNIC fields or verification badges.
class ProviderProfileScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onRefreshParent;
  final VoidCallback onLogout;

  const ProviderProfileScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onRefreshParent,
    required this.onLogout,
  });

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  Future<void> _openEditProfile() async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ProviderRegistrationScreen(),
      ),
    );
    if (updated == true && mounted) {
      setState(() {});
      widget.onRefreshParent();
    }
  }

  void _changeServiceRole(ServiceCategory category) {
    setState(() {
      DummyData.updateProviderCategory(category);
    });
    widget.onRefreshParent();
  }

  @override
  Widget build(BuildContext context) {
    final provider = DummyData.currentProvider;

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
                  onTap: widget.onOpenDrawer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Provider Profile',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.heading(
                      size: 16,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SquareIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit Profile',
                  onTap: _openEditProfile,
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Enlarged Rectangular Photo Box (height: 175)
            Container(
              width: double.infinity,
              height: 175,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProviderBannerImage(
                    localPhotoPath: provider.localPhotoPath,
                    photoUrl: provider.photoUrl,
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        provider.category.label,
                        style: AppTheme.body(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Provider Name & Cell Number
            Text(
              provider.fullName,
              style: AppTheme.heading(size: 21),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 14,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${provider.phone} · ${provider.city}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(size: 12, color: AppColors.muted),
                  ),
                ),
              ],
            ),

            // Active Service Role Switcher
            const SizedBox(height: 16),
            Text(
              'Active Service Role',
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            TradeSelector(
              selected: provider.category,
              showCheck: true,
              onChanged: _changeServiceRole,
            ),

            // 2-Column Stats Row
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              provider.rating.toStringAsFixed(1),
                              style: AppTheme.heading(
                                size: 20,
                                weight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: AppColors.starAmber,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${provider.reviewCount} Total Reviews',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(
                            size: 10.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${provider.jobsCompleted}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.heading(
                            size: 20,
                            weight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Jobs Completed',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(
                            size: 10.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Customer Reviews
            const SizedBox(height: 18),
            Text(
              'Customer Reviews',
              style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...provider.reviews.map(
              (review) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ReviewCard(review: review),
              ),
            ),

            // Logout Option
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onLogout,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        size: 18,
                        color: AppColors.electricianText,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Logout',
                          style: AppTheme.body(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AppColors.electricianText,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.electricianText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
