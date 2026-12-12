import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import '../../auth/presentation/provider_signup_screen.dart';

/// Service Provider Profile Screen — Enlarged rectangular photo (175.h) with
/// gallery photo update, Plumber/Electrician toggle, stats, reviews, and Logout.
/// Strictly NO "CNIC Verified" text.
class ProviderProfileScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onLogout;

  const ProviderProfileScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onLogout,
  });

  Future<void> _pickProviderPhoto(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null || !context.mounted) return;
      context.read<AppState>().updateProviderPhoto(file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Provider portrait updated.',
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open photo gallery.',
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.electricianText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final provider = appState.currentProvider;
    final stats = appState.currentProviderStats;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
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
                8.wt,
                SquareIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit Profile',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const ProviderSignupScreen(isEditing: true),
                      ),
                    );
                  },
                ),
              ],
            ),
            18.ht,

            // Enlarged Rectangular Photo Box (175.h)
            Container(
              width: double.infinity,
              height: 175.h,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(20.r),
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
                    top: 12.h,
                    right: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        stats.activeCategory.label,
                        style: AppTheme.body(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12.h,
                    right: 12.w,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(10.r),
                      child: InkWell(
                        onTap: () => _pickProviderPhoto(context),
                        borderRadius: BorderRadius.circular(10.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.photo_camera_outlined,
                                size: 14.sp,
                                color: AppColors.ink,
                              ),
                              5.wt,
                              Text(
                                'Edit Photo',
                                style: AppTheme.body(
                                  size: 10.5,
                                  weight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            14.ht,

            // Provider Name & Cell Number (NO "CNIC Verified")
            Text(
              provider.fullName,
              style: AppTheme.heading(size: 21),
            ),
            4.ht,
            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  size: 14.sp,
                  color: AppColors.muted,
                ),
                5.wt,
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
            16.ht,
            Text(
              'Active Service Role',
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            6.ht,
            TradeSelector(
              selected: stats.activeCategory,
              showCheck: true,
              onChanged: (category) {
                context.read<AppState>().updateProviderCategory(category);
              },
            ),

            // 2-Column Stats Row
            14.ht,
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              stats.rating.toStringAsFixed(1),
                              style: AppTheme.heading(
                                size: 20,
                                weight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            4.wt,
                            Icon(
                              Icons.star_rounded,
                              size: 18.sp,
                              color: AppColors.starAmber,
                            ),
                          ],
                        ),
                        2.ht,
                        Text(
                          '${stats.totalReviews} Total Reviews',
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
                10.wt,
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stats.jobsCompleted}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.heading(
                            size: 20,
                            weight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        2.ht,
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
            18.ht,
            Text(
              'Customer Reviews',
              style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
            ),
            12.ht,
            ...provider.reviews.map(
              (review) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: ReviewCard(review: review),
              ),
            ),

            // Logout Option
            8.ht,
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onLogout,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 14.h,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        size: 18.sp,
                        color: AppColors.electricianText,
                      ),
                      8.wt,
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
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18.sp,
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
