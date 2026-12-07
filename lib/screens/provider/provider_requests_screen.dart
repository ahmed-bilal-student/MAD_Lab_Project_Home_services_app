import 'package:flutter/material.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

/// Screen 08 — Provider Requests / Home Screen (Service Provider Mode).
class ProviderRequestsScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onRefreshParent;

  const ProviderRequestsScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onRefreshParent,
  });

  @override
  State<ProviderRequestsScreen> createState() => _ProviderRequestsScreenState();
}

class _ProviderRequestsScreenState extends State<ProviderRequestsScreen> {
  BookingStatus _selectedFilter = BookingStatus.pending;

  void _updateStatus(BookingRequest request, BookingStatus newStatus) {
    setState(() {
      DummyData.updateBookingStatus(request.id, newStatus);
    });
    widget.onRefreshParent();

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
    final provider = DummyData.currentProvider;
    final pendingList = DummyData.getProviderRequests(BookingStatus.pending);
    final acceptedList = DummyData.getProviderRequests(BookingStatus.accepted);
    final visibleList =
        _selectedFilter == BookingStatus.pending ? pendingList : acceptedList;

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
                const Expanded(child: GharFixBrand(isPro: true)),
                const SizedBox(width: 8),
                const StatusBadge(
                  label: 'Online',
                  bgColor: AppColors.acceptedBg,
                  textColor: AppColors.acceptedText,
                  showDot: true,
                ),
              ],
            ),

            const SizedBox(height: 18),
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
            const SizedBox(height: 4),
            Text(
              'Client Requests',
              style: AppTheme.heading(size: 23),
            ),
            const SizedBox(height: 14),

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
                  const SizedBox(width: 8),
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
            const SizedBox(height: 16),

            // Requests List
            if (visibleList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.inbox_outlined,
                      size: 36,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedFilter == BookingStatus.pending
                          ? 'No pending requests'
                          : 'No accepted requests yet',
                      style: AppTheme.heading(size: 15),
                    ),
                    const SizedBox(height: 4),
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
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          children: [
                            NetworkAvatar(
                              photoUrl: request.customerPhotoUrl,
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
                            const SizedBox(width: 12),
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
                                  const SizedBox(height: 2),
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
                            const SizedBox(width: 8),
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
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.plumberBg),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.build_outlined,
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 5),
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
                              const SizedBox(height: 4),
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
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: AppColors.muted,
                                  ),
                                  const SizedBox(width: 5),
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
                              const SizedBox(height: 4),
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
                        const SizedBox(height: 12),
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
                              const SizedBox(width: 8),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.acceptedBg,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: AppColors.acceptedBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.phone_outlined,
                                  size: 15,
                                  color: AppColors.acceptedText,
                                ),
                                const SizedBox(width: 6),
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
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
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
