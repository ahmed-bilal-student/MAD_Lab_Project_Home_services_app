import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import '../../auth/presentation/customer_signup_screen.dart';
import '../domain/booking_entity.dart';
import 'provider_detail_screen.dart';

/// Customer Profile Screen — Initials avatar, live Supabase booking stats,
/// Active Booking cards (pending & accepted with unlocked phone), inline
/// Booking History, saved address, and Logout.
class UserProfileScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onLogout;

  const UserProfileScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final customer = appState.currentCustomer;
    final activeBookings = appState.activeCustomerBookings;
    final historyBookings = appState.customerBookingHistory;
    final completedCount = appState.completedCustomerBookingCount;
    final acceptedCount = appState.acceptedCustomerRequestCount;

    final phoneAndCity = customer.city.isNotEmpty
        ? '${customer.phone} · ${customer.city}'
        : customer.phone;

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

              // Profile Hero with Crisp Initials Badge
              Center(
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26.r),
                        border: Border.all(
                          color: AppColors.plumberBg,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ProfileAvatar(
                        initials: customer.initials,
                        size: 84,
                        radius: 24,
                        bgColor: AppColors.primarySoft,
                        textColor: AppColors.primary,
                      ),
                    ),
                    12.ht,
                    Text(
                      customer.fullName.isNotEmpty
                          ? customer.fullName
                          : 'Customer',
                      textAlign: TextAlign.center,
                      style: AppTheme.heading(size: 22),
                    ),
                    if (phoneAndCity.isNotEmpty) ...[
                      4.ht,
                      Text(
                        phoneAndCity,
                        textAlign: TextAlign.center,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted),
                      ),
                    ],
                    if (appState.loggedInEmail != null ||
                        customer.email.isNotEmpty) ...[
                      2.ht,
                      Text(
                        appState.loggedInEmail ?? customer.email,
                        textAlign: TextAlign.center,
                        style: AppTheme.body(size: 11, color: AppColors.primary),
                      ),
                    ],
                  ],
                ),
              ),

              // 2-Column Live Stats Row
              16.ht,
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value: completedCount.toString().padLeft(2, '0'),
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

              // Active Booking Section (Pending & Accepted)
              18.ht,
              Text(
                'Active Booking',
                style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
              ),
              10.ht,
              if (activeBookings.isNotEmpty)
                ...activeBookings.map((booking) {
                  final provider = appState.getProviderById(booking.providerId);
                  final providerName = provider?.fullName.isNotEmpty == true
                      ? provider!.fullName
                      : (booking.providerName.isNotEmpty
                          ? booking.providerName
                          : 'Service Provider');
                  final providerCategory =
                      provider?.category ?? booking.category;
                  final providerPhone = booking.providerPhone.isNotEmpty
                      ? booking.providerPhone
                      : (provider?.phone ?? '');
                  final initials = provider?.initials ?? booking.providerInitials;
                  final isAccepted = booking.status == BookingStatus.accepted;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18.r),
                        onTap: () {
                          if (booking.providerId.isEmpty) return;
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProviderDetailScreen(
                                providerId: booking.providerId,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: isAccepted
                                  ? AppColors.acceptedBorder
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              ProfileAvatar(
                                initials: initials,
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
                                      '$providerName (${providerCategory.label})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body(
                                        size: 13,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                    4.ht,
                                    if (isAccepted)
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.phone_rounded,
                                            size: 14.sp,
                                            color: AppColors.acceptedText,
                                          ),
                                          5.wt,
                                          Expanded(
                                            child: Text(
                                              providerPhone.isNotEmpty
                                                  ? providerPhone
                                                  : 'Phone unlocked',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTheme.body(
                                                size: 12,
                                                weight: FontWeight.w700,
                                                color: AppColors.acceptedText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    else
                                      Text(
                                        'Cell hidden until accepted',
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
                        ),
                      ),
                    ),
                  );
                })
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

              // Booking History Section (Accepted, Completed & Declined)
              18.ht,
              Text(
                'Booking History',
                style: AppTheme.heading(size: 15.5, weight: FontWeight.w600),
              ),
              10.ht,
              if (historyBookings.isEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'No past bookings yet.',
                    style: AppTheme.body(size: 12, color: AppColors.muted),
                  ),
                )
              else
                ...historyBookings.map((booking) {
                  final provider = appState.getProviderById(booking.providerId);
                  final providerName = provider?.fullName.isNotEmpty == true
                      ? provider!.fullName
                      : (booking.providerName.isNotEmpty
                          ? booking.providerName
                          : 'Service Provider');
                  final providerCategory =
                      provider?.category ?? booking.category;
                  final providerPhone = booking.providerPhone.isNotEmpty
                      ? booking.providerPhone
                      : (provider?.phone ?? '');
                  final initials = provider?.initials ?? booking.providerInitials;
                  final showPhone =
                      booking.status == BookingStatus.accepted ||
                      booking.status == BookingStatus.completed;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: _BookingHistoryCard(
                      initials: initials,
                      providerName: providerName,
                      tradeLabel: providerCategory.label,
                      dateLabel: booking.formattedDate,
                      requirement: booking.requirement,
                      status: booking.status,
                      phone: showPhone ? providerPhone : null,
                      onTap: booking.providerId.isEmpty
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ProviderDetailScreen(
                                    providerId: booking.providerId,
                                  ),
                                ),
                              );
                            },
                    ),
                  );
                }),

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
                      trailingText: customer.shortAddress.isNotEmpty
                          ? customer.shortAddress
                          : 'Add address',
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
      ),
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  final String initials;
  final String providerName;
  final String tradeLabel;
  final String dateLabel;
  final String requirement;
  final BookingStatus status;
  final String? phone;
  final VoidCallback? onTap;

  const _BookingHistoryCard({
    required this.initials,
    required this.providerName,
    required this.tradeLabel,
    required this.dateLabel,
    required this.requirement,
    required this.status,
    required this.phone,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (status) {
      BookingStatus.accepted => (
          'Accepted',
          AppColors.acceptedBg,
          AppColors.acceptedText,
        ),
      BookingStatus.completed => (
          'Completed',
          AppColors.plumberBg,
          AppColors.plumberText,
        ),
      BookingStatus.declined => (
          'Declined',
          const Color(0xFFFEE2E2),
          const Color(0xFFB91C1C),
        ),
      BookingStatus.pending => (
          'Pending',
          AppColors.pendingBg,
          AppColors.pendingText,
        ),
    };

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProfileAvatar(
                    initials: initials,
                    size: 44,
                    radius: 12,
                    showBorder: true,
                  ),
                  10.wt,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$providerName ($tradeLabel)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(
                            size: 13,
                            weight: FontWeight.w600,
                          ),
                        ),
                        2.ht,
                        Text(
                          dateLabel,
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
                  8.wt,
                  StatusBadge(label: label, bgColor: bg, textColor: fg),
                ],
              ),
              if (requirement.isNotEmpty) ...[
                8.ht,
                Text(
                  requirement,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(
                    size: 11.5,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
              if (phone != null && phone!.isNotEmpty) ...[
                8.ht,
                Row(
                  children: [
                    Icon(
                      Icons.phone_rounded,
                      size: 14.sp,
                      color: AppColors.acceptedText,
                    ),
                    5.wt,
                    Expanded(
                      child: Text(
                        phone!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: AppColors.acceptedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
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
