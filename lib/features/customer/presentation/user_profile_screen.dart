import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import '../../auth/presentation/customer_signup_screen.dart';
import '../domain/booking_entity.dart';
import 'provider_detail_screen.dart';

/// Customer Profile Screen — Photo with Edit Photo gallery picker, stats,
/// Active Booking card, saved address, booking history, and Logout.
class UserProfileScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onLogout;

  const UserProfileScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onLogout,
  });

  Future<void> _editCustomerPhoto(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null || !context.mounted) return;
      context.read<AppState>().updateCustomerPhoto(file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Profile photo updated.',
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

  void _showBookingHistorySheet(BuildContext context) {
    final bookings = context.read<AppState>().getCustomerBookings();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                14.ht,
                Text('Booking History', style: AppTheme.heading(size: 18)),
                12.ht,
                if (bookings.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      'No booking requests yet.',
                      style: AppTheme.body(size: 12.5, color: AppColors.muted),
                    ),
                  )
                else
                  ...bookings.map((req) {
                    final isAccepted = req.status == BookingStatus.accepted;
                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${req.providerName} (${req.category.label})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.body(
                                    size: 12.5,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                3.ht,
                                Text(
                                  req.requirement,
                                  style: AppTheme.body(
                                    size: 11,
                                    color: AppColors.muted,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          8.wt,
                          StatusBadge(
                            label: isAccepted ? 'Accepted' : 'Pending',
                            bgColor: isAccepted
                                ? AppColors.acceptedBg
                                : AppColors.pendingBg,
                            textColor: isAccepted
                                ? AppColors.acceptedText
                                : AppColors.pendingText,
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final customer = appState.currentCustomer;
    final activeBooking = appState.getActiveCustomerBooking();
    final activeProvider = activeBooking != null
        ? appState.getProviderById(activeBooking.providerId)
        : null;
    final acceptedCount = appState.acceptedCustomerRequestCount;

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
                const Expanded(child: GharFixBrand()),
                8.wt,
                SquareIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit Profile',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const CustomerSignupScreen(isEditing: true),
                      ),
                    );
                  },
                ),
              ],
            ),

            18.ht,

            // Profile Hero with Edit Photo button
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88.w,
                    height: 88.w,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26.r),
                      border: Border.all(
                        color: AppColors.primarySoft,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ProfileAvatar(
                      photoUrl: customer.photoUrl,
                      localPhotoPath: customer.localPhotoPath,
                      initials: customer.initials,
                      size: 88,
                      radius: 23,
                    ),
                  ),
                  10.ht,
                  TextButton.icon(
                    onPressed: () => _editCustomerPhoto(context),
                    icon: Icon(
                      Icons.photo_camera_outlined,
                      size: 15.sp,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'Edit Photo',
                      style: AppTheme.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primarySoft,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  10.ht,
                  Text(
                    customer.fullName,
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(size: 22),
                  ),
                  4.ht,
                  Text(
                    '${customer.phone} · ${customer.city}',
                    textAlign: TextAlign.center,
                    style: AppTheme.body(size: 11.5, color: AppColors.muted),
                  ),
                  if (appState.loggedInEmail != null) ...[
                    2.ht,
                    Text(
                      appState.loggedInEmail!,
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 11, color: AppColors.primary),
                    ),
                  ],
                ],
              ),
            ),

            // 2-Column Stats Row
            16.ht,
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value:
                        customer.completedBookings.toString().padLeft(2, '0'),
                    label: 'Completed bookings',
                  ),
                ),
                10.wt,
                Expanded(
                  child: _StatCard(
                    value: acceptedCount.toString().padLeft(2, '0'),
                    label: 'Accepted request',
                  ),
                ),
              ],
            ),

            // Active Booking Card
            18.ht,
            Text(
              'Active Booking',
              style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
            ),
            10.ht,
            if (activeBooking != null && activeProvider != null)
              Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18.r),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProviderDetailScreen(
                          providerId: activeProvider.id,
                        ),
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
                          photoUrl: activeProvider.photoUrl,
                          localPhotoPath: activeProvider.localPhotoPath,
                          initials: activeProvider.initials,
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
                                '${activeProvider.fullName} (${activeProvider.category.label})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 13,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              3.ht,
                              Text(
                                activeBooking.status == BookingStatus.accepted
                                    ? 'Cell: ${activeProvider.phone}'
                                    : 'Cell hidden until accepted',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 11.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        8.wt,
                        StatusBadge(
                          label: activeBooking.status == BookingStatus.accepted
                              ? 'Accepted'
                              : 'Pending',
                          bgColor:
                              activeBooking.status == BookingStatus.accepted
                                  ? AppColors.acceptedBg
                                  : AppColors.pendingBg,
                          textColor:
                              activeBooking.status == BookingStatus.accepted
                                  ? AppColors.acceptedText
                                  : AppColors.pendingText,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'No active booking right now. Explore plumbers or electricians to book.',
                  style: AppTheme.body(size: 12, color: AppColors.muted),
                ),
              ),

            // Profile Action Rows
            14.ht,
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _ProfileListRow(
                    title: 'Saved Address',
                    trailingText: customer.shortAddress,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const CustomerSignupScreen(isEditing: true),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileListRow(
                    title: 'Booking History',
                    onTap: () => _showBookingHistorySheet(context),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileListRow(
                    title: 'Logout',
                    titleColor: AppColors.electricianText,
                    leadingIcon: Icons.logout_rounded,
                    onTap: onLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            value,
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
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _ProfileListRow extends StatelessWidget {
  final String title;
  final String? trailingText;
  final Color? titleColor;
  final IconData? leadingIcon;
  final VoidCallback onTap;

  const _ProfileListRow({
    required this.title,
    this.trailingText,
    this.titleColor,
    this.leadingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = titleColor ?? AppColors.ink;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 52.h),
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
        child: Row(
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 17.sp, color: effectiveColor),
              8.wt,
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(
                  size: 12.5,
                  weight: FontWeight.w500,
                  color: effectiveColor,
                ),
              ),
            ),
            if (trailingText != null) ...[
              8.wt,
              Flexible(
                child: Text(
                  trailingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 11.5, color: AppColors.muted),
                ),
              ),
            ],
            4.wt,
            Icon(
              Icons.chevron_right_rounded,
              size: 18.sp,
              color: titleColor ?? AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
