import 'package:flutter/material.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../provider/provider_registration_screen.dart';
import 'customer_registration_screen.dart';
import 'provider_detail_screen.dart';

/// Screen 07 — User Profile Screen (Customer Mode).
class UserProfileScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onRefreshParent;
  final VoidCallback onLogout;

  const UserProfileScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onRefreshParent,
    required this.onLogout,
  });

  Future<void> _openCustomerRegistration(BuildContext context) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const CustomerRegistrationScreen(),
      ),
    );
    if (updated == true) {
      onRefreshParent();
    }
  }

  Future<void> _openProviderRegistration(BuildContext context) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ProviderRegistrationScreen(),
      ),
    );
    if (updated == true) {
      onRefreshParent();
    }
  }

  void _showBookingHistorySheet(BuildContext context) {
    final bookings = DummyData.getCustomerBookings();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Booking History', style: AppTheme.heading(size: 18)),
                const SizedBox(height: 12),
                if (bookings.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No booking requests yet.',
                      style: AppTheme.body(size: 12.5, color: AppColors.muted),
                    ),
                  )
                else
                  ...bookings.map((req) {
                    final isAccepted = req.status == BookingStatus.accepted;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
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
                                const SizedBox(height: 3),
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
                          const SizedBox(width: 8),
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
    final customer = DummyData.currentCustomer;
    final activeBooking = DummyData.getActiveCustomerBooking();
    final activeProvider = activeBooking != null
        ? DummyData.getProviderById(activeBooking.providerId)
        : null;
    final acceptedCount = DummyData.acceptedCustomerRequestCount;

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
                SquareIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit Profile',
                  onTap: () => _openCustomerRegistration(context),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Profile Hero
            Center(
              child: Column(
                children: [
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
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
                    child: NetworkAvatar(
                      photoUrl: customer.photoUrl,
                      localPhotoPath: customer.localPhotoPath,
                      initials: 'AB',
                      size: 86,
                      radius: 23,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    customer.fullName,
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(size: 22),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${customer.phone} · ${customer.city}',
                    textAlign: TextAlign.center,
                    style: AppTheme.body(size: 11.5, color: AppColors.muted),
                  ),
                  if (DummyData.loggedInEmail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      DummyData.loggedInEmail!,
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 11, color: AppColors.primary),
                    ),
                  ],
                ],
              ),
            ),

            // 2-Column Stats Row
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value:
                        customer.completedBookings.toString().padLeft(2, '0'),
                    label: 'Completed bookings',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    value: acceptedCount.toString().padLeft(2, '0'),
                    label: 'Accepted request',
                  ),
                ),
              ],
            ),

            // Active Booking Card
            const SizedBox(height: 18),
            Text(
              'Active Booking',
              style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            if (activeBooking != null && activeProvider != null)
              Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProviderDetailScreen(provider: activeProvider),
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
                          photoUrl: activeProvider.photoUrl,
                          localPhotoPath: activeProvider.localPhotoPath,
                          initials: activeProvider.fullName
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
                                '${activeProvider.fullName} (${activeProvider.category.label})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 13,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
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
                        const SizedBox(width: 8),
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
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'No active booking right now. Explore plumbers or electricians to book.',
                  style: AppTheme.body(size: 12, color: AppColors.muted),
                ),
              ),

            // Profile Action Rows
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _ProfileListRow(
                    title: 'Saved Address',
                    trailingText: customer.shortAddress,
                    onTap: () => _openCustomerRegistration(context),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileListRow(
                    title: 'Booking History',
                    onTap: () => _showBookingHistorySheet(context),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileListRow(
                    title: 'Edit Customer Registration',
                    onTap: () => _openCustomerRegistration(context),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _ProfileListRow(
                    title: 'Register as Service Provider',
                    onTap: () => _openProviderRegistration(context),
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
            value,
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
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Row(
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 17, color: effectiveColor),
              const SizedBox(width: 8),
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
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  trailingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 11.5, color: AppColors.muted),
                ),
              ),
            ],
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: titleColor ?? AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
