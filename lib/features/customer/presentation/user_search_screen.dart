import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/domain/user_entity.dart';
import 'provider_detail_screen.dart';

/// Customer Search Screen — Live search bar + All / Plumbers / Electricians chips.
class UserSearchScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final ServiceCategory? selectedCategory;
  final ValueChanged<ServiceCategory?> onCategoryChanged;

  const UserSearchScreen({
    super.key,
    required this.onOpenDrawer,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  State<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _bookProvider(UserEntity provider) async {
    final requirement = await showBookingRequestSheet(
      context: context,
      provider: provider,
    );
    if (requirement == null || !mounted) return;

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

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final results = appState.filterProviders(
      category: widget.selectedCategory,
      query: _query,
    );
    final totalCount = appState.providers.length;
    final plumberCount = appState.plumberCount;
    final electricianCount = appState.electricianCount;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => context.read<AppState>().loadInitialData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, bottomInset + 108.h),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find specialists',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                          size: 11,
                          weight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                      Text(
                        'Search',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.heading(size: 21),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            16.ht,

            // Search Input Box
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 18.sp,
                    color: AppColors.muted,
                  ),
                  8.wt,
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: AppTheme.body(size: 12.5),
                      decoration: const InputDecoration(
                        hintText: 'Kitchen sink leak or UPS wiring',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(
                        Icons.close_rounded,
                        size: 16.sp,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            14.ht,

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipButton(
                    label: 'All ($totalCount)',
                    isActive: widget.selectedCategory == null,
                    onTap: () => widget.onCategoryChanged(null),
                  ),
                  8.wt,
                  _FilterChipButton(
                    label: 'Plumbers ($plumberCount)',
                    isActive:
                        widget.selectedCategory == ServiceCategory.plumber,
                    onTap: () =>
                        widget.onCategoryChanged(ServiceCategory.plumber),
                  ),
                  8.wt,
                  _FilterChipButton(
                    label: 'Electricians ($electricianCount)',
                    isActive:
                        widget.selectedCategory == ServiceCategory.electrician,
                    onTap: () =>
                        widget.onCategoryChanged(ServiceCategory.electrician),
                  ),
                ],
              ),
            ),
            16.ht,

            // Results List
            if (results.isEmpty)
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
                      Icons.search_off_rounded,
                      size: 36.sp,
                      color: AppColors.muted,
                    ),
                    8.ht,
                    Text(
                      'No matching providers found',
                      style: AppTheme.heading(size: 15),
                    ),
                    4.ht,
                    Text(
                      'Try searching by name, plumber, or electrician.',
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              )
            else
              ...results.map((provider) {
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
                      children: [
                        Row(
                          children: [
                            ProfileAvatar(
                              initials: provider.initials,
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
                                    provider.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 13.5,
                                      weight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  3.ht,
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        size: 14.sp,
                                        color: AppColors.starAmber,
                                      ),
                                      3.wt,
                                      Expanded(
                                        child: Text(
                                          '${provider.rating} (${provider.reviewCount} reviews) · ${provider.yearsExperience} yrs exp',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.body(
                                            size: 11,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            6.wt,
                            CategoryBadge(category: provider.category),
                          ],
                        ),
                        12.ht,
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: 'View Details',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ProviderDetailScreen(
                                        providerId: provider.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            8.wt,
                            Expanded(
                              child: PrimaryButton(
                                label: 'Request Book',
                                minHeight: 44,
                                onPressed: () => _bookProvider(provider),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChipButton({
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
