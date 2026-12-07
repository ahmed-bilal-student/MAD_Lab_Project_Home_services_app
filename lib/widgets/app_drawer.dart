import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Shared Navigation Drawer (Screen 01 in gharfix_unified_app_v8.html).
/// Dedicated strictly to switching between Customer Mode and Service Provider Mode.
class AppDrawer extends StatelessWidget {
  final AppMode activeMode;
  final ValueChanged<AppMode> onSelectMode;

  const AppDrawer({
    super.key,
    required this.activeMode,
    required this.onSelectMode,
  });

  @override
  Widget build(BuildContext context) {
    final customer = DummyData.currentCustomer;

    return Drawer(
      width: 288,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drawer Header
              Container(
                padding: const EdgeInsets.only(bottom: 16),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(child: GharFixBrand()),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.muted,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        NetworkAvatar(
                          photoUrl: customer.photoUrl,
                          localPhotoPath: customer.localPhotoPath,
                          initials: 'AB',
                          size: 42,
                          radius: 14,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customer.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 13,
                                  weight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                customer.phone,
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
                      ],
                    ),
                  ],
                ),
              ),

              // Only Section: Switch App Mode
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SWITCH APP MODE',
                      style: AppTheme.body(
                        size: 10,
                        weight: FontWeight.w700,
                        color: AppColors.muted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _ModeOptionCard(
                      icon: Icons.home_outlined,
                      label: 'Customer Mode',
                      isActive: activeMode == AppMode.customer,
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelectMode(AppMode.customer);
                      },
                    ),
                    const SizedBox(height: 8),
                    _ModeOptionCard(
                      icon: Icons.build_outlined,
                      label: 'Service Provider Mode',
                      isActive: activeMode == AppMode.provider,
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelectMode(AppMode.provider);
                      },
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

class _ModeOptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ModeOptionCard({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? Colors.transparent : AppColors.border,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 17,
                color: isActive ? Colors.white : AppColors.ink,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.heading(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: isActive ? Colors.white : AppColors.ink,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              if (isActive)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Active',
                      style: AppTheme.heading(
                        size: 11,
                        weight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                )
              else
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: AppColors.ink,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
