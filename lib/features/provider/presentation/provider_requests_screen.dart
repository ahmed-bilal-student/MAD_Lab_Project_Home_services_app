import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import '../../customer/domain/booking_entity.dart';

/// Service Provider Home Screen — Pending/Accepted client requests.
class ProviderRequestsScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;

  const ProviderRequestsScreen({super.key, required this.onOpenDrawer});

  @override
  State<ProviderRequestsScreen> createState() => _ProviderRequestsScreenState();
}

class _ProviderRequestsScreenState extends State<ProviderRequestsScreen> {
  BookingStatus _selectedFilter = BookingStatus.pending;

  void _updateStatus(BookingEntity request, BookingStatus newStatus) {
    context.read<AppState>().updateBookingStatus(request.id, newStatus);

    final message = newStatus == BookingStatus.accepted
        ? 'Request from ${request.customerName} accepted. Your cell number is now unlocked for this customer.'
        : 'Request from ${request.customerName} declined.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTheme.body(size: 12, color: Colors.white),
        ),
        backgroundColor: newStatus == BookingStatus.accepted
            ? AppColors.acceptedText
            : AppColors.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final provider = appState.currentProvider;
    final pendingList = appState.getProviderRequests(BookingStatus.pending);
    final acceptedList = appState.getProviderRequests(BookingStatus.accepted);
    final visibleList =
        _selectedFilter == BookingStatus.pending ? pendingList : acceptedList;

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
                  onTap: widget.onOpenDrawer,
                ),
                10.wt,
                const Expanded(child: GharFixBrand(isPro: true)),
                8.wt,
                const StatusBadge(
                  label: 'Online',
                  bgColor: AppColors.acceptedBg,
                  textColor: AppColors.acceptedText,
                  showDot: true,
                ),
              ],
            ),

            18.ht,
            Text(
              'Service Provider Mode · ${provider.fullName}',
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
              'Client Requests',
              style: AppTheme.heading(size: 23),
            ),
            14.ht,

            // Filter Chips: Pending & Accepted
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _StatusFilterChip(
                    label: 'Pending (${pendingList.length})',
                    isActive: _selectedFilter == BookingStatus.pending,
                    onTap: () =>
                        setState(() => _selectedFilter = BookingStatus.pending),
                  ),
                  8.wt,
                  _StatusFilterChip(
                    label: 'Accepted (${acceptedList.length})',
                    isActive: _selectedFilter == BookingStatus.accepted,
                    onTap: () => setState(
                      () => _selectedFilter = BookingStatus.accepted,
                    ),
                  ),
                ],
              ),
            ),
            16.ht,

            // Requests List
            if (visibleList.isEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 36.sp,
                      color: AppColors.muted,
                    ),
                    8.ht,
                    Text(
                      _selectedFilter == BookingStatus.pending
                          ? 'No pending requests'
                          : 'No accepted requests yet',
                      style: AppTheme.heading(size: 15),
                    ),
                    4.ht,
                    Text(
                      'New customer bookings will appear here immediately.',
                      style: AppTheme.body(size: 12, color: AppColors.muted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...visibleList.map((request) {
                final isPending = request.status == BookingStatus.pending;
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          children: [
                            ProfileAvatar(
                              photoUrl: request.customerPhotoUrl,
                              localPhotoPath: request.customerLocalPhotoPath,
                              initials: request.customerInitials,
                              size: 42,
                              radius: 14,
                              bgColor: request.customerPhotoUrl == null
                                  ? AppColors.accentSoft
                                  : AppColors.primarySoft,
                              textColor: request.customerPhotoUrl == null
                                  ? AppColors.accent
                                  : AppColors.primary,
                            ),
                            12.wt,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    request.customerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 13.5,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  2.ht,
                                  Text(
                                    '${request.timeAgo} · ${request.category.requestLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 11,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            8.wt,
                            StatusBadge(
                              label: isPending ? 'New' : 'Accepted',
                              bgColor: isPending
                                  ? AppColors.pendingBg
                                  : AppColors.acceptedBg,
                              textColor: isPending
                                  ? AppColors.pendingText
                                  : AppColors.acceptedText,
                            ),
                          ],
                        ),

                        // Client Requirement Box
                        10.ht,
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: AppColors.plumberBg),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.build_outlined,
                                    size: 14.sp,
                                    color: AppColors.primary,
                                  ),
                                  5.wt,
                                  Expanded(
                                    child: Text(
                                      'Client Requirement',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body(
                                        size: 10.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              4.ht,
                              Text(
                                request.requirement,
                                style: AppTheme.body(
                                  size: 11.5,
                                  color: AppColors.ink,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Client Address Box
                        8.ht,
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 14.sp,
                                    color: AppColors.muted,
                                  ),
                                  5.wt,
                                  Expanded(
                                    child: Text(
                                      'Client Address',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body(
                                        size: 10.5,
                                        weight: FontWeight.w600,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              4.ht,
                              Text(
                                request.customerAddress,
                                style: AppTheme.body(
                                  size: 11.5,
                                  color: AppColors.ink,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Action Buttons or Accepted Info
                        12.ht,
                        if (isPending)
                          Row(
                            children: [
                              Expanded(
                                flex: 10,
                                child: SecondaryButton(
                                  label: 'Decline',
                                  onPressed: () => _updateStatus(
                                    request,
                                    BookingStatus.declined,
                                  ),
                                ),
                              ),
                              8.wt,
                              Expanded(
                                flex: 13,
                                child: PrimaryButton(
                                  label: 'Accept Request',
                                  minHeight: 44,
                                  onPressed: () => _updateStatus(
                                    request,
                                    BookingStatus.accepted,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.acceptedBg,
                              borderRadius: BorderRadius.circular(12.r),
                              border:
                                  Border.all(color: AppColors.acceptedBorder),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 15.sp,
                                  color: AppColors.acceptedText,
                                ),
                                6.wt,
                                Expanded(
                                  child: Text(
                                    'Contact Unlocked · ${request.customerPhone}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 11.5,
                                      weight: FontWeight.w600,
                                      color: AppColors.acceptedDarkText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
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

class _StatusFilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _StatusFilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.body(
              size: 11.5,
              weight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? Colors.white : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
