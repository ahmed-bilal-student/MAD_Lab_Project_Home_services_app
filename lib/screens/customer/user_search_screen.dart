import 'package:flutter/material.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'provider_detail_screen.dart';

/// Screen 05 — User Search Screen (Customer Mode).
class UserSearchScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final ServiceCategory? selectedCategory;
  final ValueChanged<ServiceCategory?> onCategoryChanged;
  final VoidCallback onRefreshParent;

  const UserSearchScreen({
    super.key,
    required this.onOpenDrawer,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onRefreshParent,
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

  Future<void> _bookProvider(ServiceProvider provider) async {
    final requirement = await showBookingRequestSheet(
      context: context,
      provider: provider,
    );
    if (requirement == null || !mounted) return;

    setState(() {
      DummyData.createBookingRequest(
        provider: provider,
        requirement: requirement,
      );
    });
    widget.onRefreshParent();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking request sent to ${provider.fullName}. Switch to Provider Mode to accept.',
          style: AppTheme.body(size: 12, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = DummyData.filterProviders(
      category: widget.selectedCategory,
      query: _query,
    );
    final totalCount = DummyData.providers.length;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 108),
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
            const SizedBox(height: 16),

            // Search Input Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 8),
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
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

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
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Plumbers',
                    isActive:
                        widget.selectedCategory == ServiceCategory.plumber,
                    onTap: () =>
                        widget.onCategoryChanged(ServiceCategory.plumber),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Electricians',
                    isActive:
                        widget.selectedCategory == ServiceCategory.electrician,
                    onTap: () =>
                        widget.onCategoryChanged(ServiceCategory.electrician),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Results List
            if (results.isEmpty)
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
                      Icons.search_off_rounded,
                      size: 36,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No matching providers found',
                      style: AppTheme.heading(size: 15),
                    ),
                    const SizedBox(height: 4),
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
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            NetworkAvatar(
                              photoUrl: provider.photoUrl,
                              localPhotoPath: provider.localPhotoPath,
                              initials: provider.fullName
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
                                    provider.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      size: 13.5,
                                      weight: FontWeight.w600,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: AppColors.starAmber,
                                      ),
                                      const SizedBox(width: 3),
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
                            const SizedBox(width: 6),
                            CategoryBadge(category: provider.category),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: 'View Details',
                                onPressed: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ProviderDetailScreen(
                                        provider: provider,
                                      ),
                                    ),
                                  );
                                  widget.onRefreshParent();
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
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
