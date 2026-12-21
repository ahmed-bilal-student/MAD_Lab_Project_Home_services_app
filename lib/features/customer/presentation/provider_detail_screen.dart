import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import '../domain/booking_entity.dart';

/// Opens the safe booking modal bottom sheet as its own StatefulWidget.
Future<String?> showBookingRequestSheet({
  required BuildContext context,
  required UserEntity provider,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => _BookingRequestSheet(provider: provider),
  );
}

/// Opens the safe review modal bottom sheet for customers with an accepted booking.
Future<({int rating, String comment})?> showWriteReviewSheet({
  required BuildContext context,
  required UserEntity provider,
}) {
  return showModalBottomSheet<({int rating, String comment})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => _WriteReviewSheet(provider: provider),
  );
}

/// Provider Details & Booking Screen.
class ProviderDetailScreen extends StatelessWidget {
  final String providerId;

  const ProviderDetailScreen({super.key, required this.providerId});

  Future<void> _handleBookProvider(
    BuildContext context,
    UserEntity provider,
  ) async {
    final requirement = await showBookingRequestSheet(
      context: context,
      provider: provider,
    );
    if (requirement == null || !context.mounted) return;

    context.read<AppState>().createBookingRequest(
      provider: provider,
      requirement: requirement,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking request sent! Please wait for the provider to accept your request to unlock their phone number.',
          style: AppTheme.body(size: 12, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleWriteReview(
    BuildContext context,
    UserEntity provider,
  ) async {
    final result = await showWriteReviewSheet(
      context: context,
      provider: provider,
    );
    if (result == null || !context.mounted) return;

    final error = await context.read<AppState>().addProviderReview(
      providerId: provider.id,
      rating: result.rating,
      comment: result.comment,
    );

    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error,
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.electricianText,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Thank you! Your ${result.rating}-star review for ${provider.fullName} has been posted.',
          style: AppTheme.body(size: 12, color: Colors.white),
        ),
        backgroundColor: AppColors.acceptedText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final provider =
        appState.getProviderById(providerId) ?? appState.currentProvider;
    final booking = appState.getCustomerBookingForProvider(provider.id);
    final isUnlocked = appState.isProviderUnlockedForCustomer(provider.id);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, bottomInset + 28.h),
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
                  CategoryBadge(category: provider.category),
                ],
              ),
              18.ht,

              // Provider Initials Hero Banner (165.h, 20.r corners)
              Container(
                width: double.infinity,
                height: 165.h,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProviderBannerImage(
                      initials: provider.initials,
                      icon: Icons.engineering_rounded,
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 14.sp,
                              color: AppColors.starAmber,
                            ),
                            4.wt,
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
              14.ht,

              // Provider Name & Specialty (No prices anywhere)
              Text(
                provider.fullName,
                style: AppTheme.heading(size: 21),
              ),
              2.ht,
              Text(
                provider.specialty,
                style: AppTheme.body(
                  size: 11.5,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              14.ht,

              // Conditional Cell Number Privacy Card
              if (isUnlocked)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 13.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.acceptedBg,
                    borderRadius: BorderRadius.circular(14.r),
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
                                Icon(
                                  Icons.check_rounded,
                                  size: 14.sp,
                                  color: AppColors.acceptedText,
                                ),
                                5.wt,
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
                            4.ht,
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
                      8.wt,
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
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 14.sp,
                                  color: AppColors.muted,
                                ),
                                5.wt,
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
                            4.ht,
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
                      8.wt,
                      const StatusBadge(
                        label: 'Locked',
                        bgColor: AppColors.pendingBg,
                        textColor: AppColors.pendingText,
                      ),
                    ],
                  ),
                ),
                12.ht,
                PrimaryButton(
                  label: booking != null
                      ? 'Send New Booking Request'
                      : 'Book Provider to Unlock Number',
                  onPressed: () => _handleBookProvider(context, provider),
                ),
                if (booking != null && booking.status == BookingStatus.pending)
                  Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: AppColors.plumberBg),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16.sp,
                            color: AppColors.primary,
                          ),
                          8.wt,
                          Expanded(
                            child: Text(
                              'Request pending approval. Please wait for the provider to accept your request to unlock their phone number.',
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
              20.ht,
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
                  8.wt,
                  if (isUnlocked)
                    Material(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(10.r),
                      child: InkWell(
                        onTap: () => _handleWriteReview(context, provider),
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
                                Icons.rate_review_outlined,
                                size: 14.sp,
                                color: AppColors.primary,
                              ),
                              5.wt,
                              Text(
                                'Write Review',
                                style: AppTheme.body(
                                  size: 11.5,
                                  weight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    const StatusBadge(
                      label: 'Verified only',
                      bgColor: AppColors.lockedBg,
                      textColor: AppColors.muted,
                    ),
                ],
              ),
              if (!isUnlocked) ...[
                8.ht,
                Text(
                  'You can rate and review ${provider.fullName} once your booking request is accepted.',
                  style: AppTheme.body(
                    size: 11,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
              12.ht,
              ...provider.reviews.map(
                (review) => Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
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

/// Dedicated StatefulWidget for the booking bottom sheet.
/// Owns its TextEditingController in initState/dispose so Navigator.pop never
/// triggers a '_dependents.isEmpty' assertion crash.
class _BookingRequestSheet extends StatefulWidget {
  final UserEntity provider;

  const _BookingRequestSheet({required this.provider});

  @override
  State<_BookingRequestSheet> createState() => _BookingRequestSheetState();
}

class _BookingRequestSheetState extends State<_BookingRequestSheet> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _errorText = 'Please describe your issue first.');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, bottomInset + 24.h),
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
            16.ht,
            Row(
              children: [
                ProfileAvatar(
                  initials: provider.initials,
                  size: 44,
                  radius: 14,
                  showBorder: true,
                ),
                12.wt,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Book ${provider.fullName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.heading(size: 17),
                      ),
                      2.ht,
                      Text(
                        'Describe your issue to send a request',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                8.wt,
                CategoryBadge(category: provider.category),
              ],
            ),
            16.ht,
            Text(
              'Problem Requirement',
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            6.ht,
            TextField(
              controller: _controller,
              maxLines: 3,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                hintText: provider.category == ServiceCategory.plumber
                    ? 'e.g., Kitchen sink drain pipe is leaking and needs a new valve.'
                    : 'e.g., UPS wiring issue and main circuit breaker keeps tripping.',
                errorText: _errorText,
              ),
            ),
            14.ht,
            PrimaryButton(
              label: 'Send Booking Request',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dedicated StatefulWidget for the Write a Review bottom sheet.
/// Owns its TextEditingController in initState/dispose for safe dismissal.
class _WriteReviewSheet extends StatefulWidget {
  final UserEntity provider;

  const _WriteReviewSheet({required this.provider});

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  late final TextEditingController _commentController;
  int _selectedRating = 5;
  String? _errorText;

  static const List<String> _ratingLabels = [
    'Poor',
    'Fair',
    'Good',
    'Very Good',
    'Excellent',
  ];

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      setState(() => _errorText = 'Please write a short review comment.');
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop((rating: _selectedRating, comment: comment));
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, bottomInset + 22.h),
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
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
            ),
            16.ht,
            Row(
              children: [
                ProfileAvatar(
                  initials: provider.initials,
                  size: 44,
                  radius: 14,
                  showBorder: true,
                ),
                12.wt,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rate ${provider.fullName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.heading(size: 17),
                      ),
                      2.ht,
                      Text(
                        'Share your experience with other homeowners',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            18.ht,
            Text(
              'Your Rating',
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            8.ht,
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      final isFilled = starValue <= _selectedRating;
                      return IconButton(
                        onPressed: () {
                          setState(() => _selectedRating = starValue);
                        },
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        constraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 38,
                        ),
                        icon: Icon(
                          isFilled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 30.sp,
                          color: isFilled
                              ? AppColors.starAmber
                              : AppColors.lockedBorder,
                        ),
                      );
                    }),
                  ),
                  2.ht,
                  Text(
                    '$_selectedRating / 5 · ${_ratingLabels[_selectedRating - 1]}',
                    style: AppTheme.body(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            14.ht,
            Text(
              'Review Comment',
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            6.ht,
            TextField(
              controller: _commentController,
              maxLines: 3,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                hintText:
                    'e.g., Arrived on time, fixed the issue cleanly, and was very professional.',
                errorText: _errorText,
              ),
            ),
            16.ht,
            PrimaryButton(
              label: 'Submit Review',
              backgroundColor: AppColors.accent,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
