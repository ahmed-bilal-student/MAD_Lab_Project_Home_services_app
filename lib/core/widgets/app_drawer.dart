import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_state.dart';
import '../../features/auth/domain/user_entity.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/customer/domain/booking_entity.dart';
import '../extensions/responsive_extension.dart';
import '../theme/app_theme.dart';

/// Shared Navigation Drawer dedicated strictly to "Switch App Mode".
/// Enforces mandatory re-login/sign-up whenever switching to the opposite mode.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Future<void> _handleModeTap(
    BuildContext context, {
    required AppMode currentMode,
    required AppMode targetMode,
  }) async {
    final navigator = Navigator.of(context);
    final appState = context.read<AppState>();
    navigator.pop();
    if (currentMode == targetMode) return;

    await appState.logout();

    final targetLabel = targetMode == AppMode.provider
        ? 'Service Provider Mode'
        : 'Customer Mode';

    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          initialMode: targetMode,
          switchNotice: 'Please log in or sign up to switch to $targetLabel.',
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.activeUser;
    final activeMode = appState.activeMode;

    return Drawer(
      width: 288.w,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drawer Header
              Container(
                padding: EdgeInsets.only(bottom: 16.h),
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
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20.sp,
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
                    14.ht,
                    Row(
                      children: [
                        ProfileAvatar(
                          photoUrl: user.photoUrl,
                          localPhotoPath: user.localPhotoPath,
                          initials: user.initials,
                          size: 42,
                          radius: 14,
                        ),
                        10.wt,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 13,
                                  weight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              2.ht,
                              Text(
                                user.phone,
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
              20.ht,
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18.r),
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
                    10.ht,
                    _ModeOptionCard(
                      icon: Icons.home_outlined,
                      label: 'Customer Mode',
                      isActive: activeMode == AppMode.customer,
                      onTap: () => _handleModeTap(
                        context,
                        currentMode: activeMode,
                        targetMode: AppMode.customer,
                      ),
                    ),
                    8.ht,
                    _ModeOptionCard(
                      icon: Icons.build_outlined,
                      label: 'Service Provider Mode',
                      isActive: activeMode == AppMode.provider,
                      onTap: () => _handleModeTap(
                        context,
                        currentMode: activeMode,
                        targetMode: AppMode.provider,
                      ),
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
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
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
                size: 17.sp,
                color: isActive ? Colors.white : AppColors.ink,
              ),
              8.wt,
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
              6.wt,
              if (isActive)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 14.sp,
                      color: Colors.white,
                    ),
                    3.wt,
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
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 15.sp,
                  color: AppColors.ink,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Shared Core UI Components ---

class GharFixBrand extends StatelessWidget {
  final bool isPro;
  final double fontSize;

  const GharFixBrand({
    super.key,
    this.isPro = false,
    this.fontSize = 21,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Ghar',
                  style: AppTheme.heading(
                    size: fontSize,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                    letterSpacing: -0.6,
                  ),
                ),
                TextSpan(
                  text: 'Fix',
                  style: AppTheme.heading(
                    size: fontSize,
                    weight: FontWeight.w700,
                    color: AppColors.accent,
                    letterSpacing: -0.6,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (isPro) ...[
          6.wt,
          Text(
            'PRO',
            style: AppTheme.heading(
              size: 11,
              weight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ],
    );
  }
}

class SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 20.sp, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? localPhotoPath;
  final String initials;
  final double size;
  final double radius;
  final Color? bgColor;
  final Color? textColor;
  final bool showBorder;

  const ProfileAvatar({
    super.key,
    this.photoUrl,
    this.localPhotoPath,
    required this.initials,
    this.size = 42,
    this.radius = 14,
    this.bgColor,
    this.textColor,
    this.showBorder = false,
  });

  Widget _buildFallback(Color fg) {
    return Center(
      child: Text(
        initials,
        style: AppTheme.heading(
          size: size * 0.34,
          weight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = bgColor ?? AppColors.primarySoft;
    final fg = textColor ?? AppColors.primary;

    Widget imageChild;
    if (localPhotoPath != null &&
        localPhotoPath!.isNotEmpty &&
        File(localPhotoPath!).existsSync()) {
      imageChild = Image.file(
        File(localPhotoPath!),
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.7),
        errorBuilder: (context, error, stackTrace) => _buildFallback(fg),
      );
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      imageChild = Image.network(
        photoUrl!,
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.7),
        errorBuilder: (context, error, stackTrace) => _buildFallback(fg),
      );
    } else {
      imageChild = _buildFallback(fg);
    }

    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius.r),
        border: showBorder ? Border.all(color: AppColors.border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageChild,
    );
  }
}

class ProviderBannerImage extends StatelessWidget {
  final String? localPhotoPath;
  final String photoUrl;

  const ProviderBannerImage({
    super.key,
    required this.localPhotoPath,
    required this.photoUrl,
  });

  Widget _buildFallback() {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(
        Icons.person_rounded,
        size: 64.sp,
        color: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (localPhotoPath != null &&
        localPhotoPath!.isNotEmpty &&
        File(localPhotoPath!).existsSync()) {
      return Image.file(
        File(localPhotoPath!),
        fit: BoxFit.cover,
        alignment: const Alignment(0, -0.7),
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }

    return Image.network(
      photoUrl,
      fit: BoxFit.cover,
      alignment: const Alignment(0, -0.7),
      errorBuilder: (context, error, stackTrace) => _buildFallback(),
    );
  }
}

class CategoryBadge extends StatelessWidget {
  final ServiceCategory category;

  const CategoryBadge({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final isPlumber = category == ServiceCategory.plumber;
    return StatusBadge(
      label: category.label,
      bgColor: isPlumber ? AppColors.plumberBg : AppColors.electricianBg,
      textColor: isPlumber ? AppColors.plumberText : AppColors.electricianText,
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.label,
    required this.bgColor,
    required this.textColor,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7.w,
              height: 7.w,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            5.wt,
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(
              size: 10.5,
              weight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final double minHeight;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.accent,
    this.minHeight = 48,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight.h),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
            textStyle: AppTheme.heading(
              size: 13,
              weight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double minHeight;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.minHeight = 44,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight.h),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.ink,
            side: const BorderSide(color: AppColors.border),
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            textStyle: AppTheme.heading(
              size: 12,
              weight: FontWeight.w600,
              color: AppColors.ink,
              letterSpacing: -0.1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class TradeSelector extends StatelessWidget {
  final ServiceCategory selected;
  final ValueChanged<ServiceCategory> onChanged;
  final bool showCheck;

  const TradeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.showCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPlumber = selected == ServiceCategory.plumber;
    return Row(
      children: [
        Expanded(
          child: _TradeOptionTile(
            icon: Icons.build_outlined,
            label: 'Plumber',
            isSelected: isPlumber,
            selectedBg: AppColors.plumberBg,
            selectedBorder: AppColors.primary,
            selectedText: AppColors.plumberText,
            showCheck: showCheck,
            onTap: () => onChanged(ServiceCategory.plumber),
          ),
        ),
        8.wt,
        Expanded(
          child: _TradeOptionTile(
            icon: Icons.bolt_rounded,
            label: 'Electrician',
            isSelected: !isPlumber,
            selectedBg: AppColors.electricianBg,
            selectedBorder: AppColors.accent,
            selectedText: AppColors.electricianText,
            showCheck: showCheck,
            onTap: () => onChanged(ServiceCategory.electrician),
          ),
        ),
      ],
    );
  }
}

class _TradeOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color selectedBg;
  final Color selectedBorder;
  final Color selectedText;
  final bool showCheck;
  final VoidCallback onTap;

  const _TradeOptionTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.selectedBg,
    required this.selectedBorder,
    required this.selectedText,
    required this.showCheck,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isSelected ? selectedText : AppColors.muted;
    return Material(
      color: isSelected ? selectedBg : AppColors.background,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? selectedBorder : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15.sp, color: fg),
              5.wt,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.heading(
                    size: 12,
                    weight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (showCheck && isSelected) ...[
                4.wt,
                Icon(Icons.check_rounded, size: 14.sp, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final ReviewEntity review;

  const ReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(
                    size: 12,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
              8.wt,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  review.rating,
                  (_) => Icon(
                    Icons.star_rounded,
                    size: 14.sp,
                    color: AppColors.starAmber,
                  ),
                ),
              ),
            ],
          ),
          5.ht,
          Text(
            review.comment,
            style: AppTheme.body(
              size: 11.5,
              color: AppColors.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class DashedBorderBox extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final Color backgroundColor;
  final double radius;
  final EdgeInsetsGeometry padding;

  const DashedBorderBox({
    super.key,
    required this.child,
    required this.borderColor,
    required this.backgroundColor,
    this.radius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(
        color: borderColor,
        radius: radius.r,
        strokeWidth: 1.4,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius.r),
        ),
        child: child,
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  _DashedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class FloatingNavItemData {
  final IconData icon;
  final String label;

  const FloatingNavItemData({required this.icon, required this.label});
}

class FloatingBottomNav extends StatelessWidget {
  final List<FloatingNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.fromLTRB(14.w, 0, 14.w, 12.h),
        height: 68.h,
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.10),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isActive = index == currentIndex;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == items.length - 1 ? 0 : 6.w,
                ),
                child: Material(
                  color: isActive ? AppColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(14.r),
                  child: InkWell(
                    onTap: () => onTap(index),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 21.sp,
                          color: isActive ? AppColors.primary : AppColors.muted,
                        ),
                        3.ht,
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.heading(
                            size: 11,
                            weight:
                                isActive ? FontWeight.w700 : FontWeight.w600,
                            color:
                                isActive ? AppColors.primary : AppColors.muted,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
