import 'package:flutter/material.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

/// Screen 06 — Provider Details & Booking Screen (Customer View).
class ProviderDetailScreen extends StatefulWidget {
  final ServiceProvider provider;

  const ProviderDetailScreen({super.key, required this.provider});

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  Future<void> _handleBookProvider() async {
    final requirement = await showBookingRequestSheet(
      context: context,
      provider: widget.provider,
    );
    if (requirement == null || !mounted) return;

    setState(() {
      DummyData.createBookingRequest(
        provider: widget.provider,
        requirement: requirement,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking request sent to ${widget.provider.fullName}. Switch to Service Provider Mode to accept & unlock the cell number.',
          style: AppTheme.body(size: 12, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final booking = DummyData.getCustomerBookingForProvider(provider.id);
    final isUnlocked = DummyData.isProviderUnlockedForCustomer(provider.id);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  SquareIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).pop(),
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
                  CategoryBadge(category: provider.category),
                ],
              ),
              const SizedBox(height: 18),

              // Enlarged Rectangular Photo Box (height: 195, radius: 20)
              Container(
                width: double.infinity,
                height: 195,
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.starAmber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${provider.rating} (${provider.reviewCount} Reviews)',
                              style: AppTheme.body(
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Provider Name & Specialty (No prices anywhere)
              Text(
                provider.fullName,
                style: AppTheme.heading(size: 21),
              ),
              const SizedBox(height: 2),
              Text(
                provider.specialty,
                style: AppTheme.body(
                  size: 11.5,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 14),

              // Conditional Cell Number Privacy Card
              if (isUnlocked)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.acceptedBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.acceptedBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: AppColors.acceptedText,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    'Visible After Provider Accepts Request',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 10.5,
                                      weight: FontWeight.w500,
                                      color: AppColors.acceptedText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              provider.phone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.body(
                                size: 14,
                                weight: FontWeight.w700,
                                color: AppColors.acceptedDarkText,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const StatusBadge(
                        label: 'Unlocked',
                        bgColor: Colors.white,
                        textColor: AppColors.acceptedText,
                      ),
                    ],
                  ),
                )
              else ...[
                DashedBorderBox(
                  borderColor: AppColors.lockedBorder,
                  backgroundColor: AppColors.lockedBg,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 14,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    'Cell Number Hidden Until Accepted',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 10.5,
                                      weight: FontWeight.w500,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              provider.maskedPhone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.body(
                                size: 14,
                                weight: FontWeight.w700,
                                color: AppColors.ink,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const StatusBadge(
                        label: 'Locked',
                        bgColor: AppColors.pendingBg,
                        textColor: AppColors.pendingText,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: booking != null
                      ? 'Send New Booking Request'
                      : 'Book Provider to Unlock Number',
                  onPressed: _handleBookProvider,
                ),
                if (booking != null && booking.status == BookingStatus.pending)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.plumberBg),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Request pending approval. Switch to Service Provider Mode in the drawer to accept it live.',
                              style: AppTheme.body(
                                size: 11,
                                color: AppColors.cobaltDeep,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],

              // Customer Reviews Section
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Customer Reviews (${provider.reviewCount})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTheme.heading(size: 15.5, weight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'See all',
                    style: AppTheme.body(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...provider.reviews.map(
                (review) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ReviewCard(review: review),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
