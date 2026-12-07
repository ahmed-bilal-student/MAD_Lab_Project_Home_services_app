import 'dart:io';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_theme.dart';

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
        Text.rich(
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
        if (isPro) ...[
          const SizedBox(width: 6),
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
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 20, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

class NetworkAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? localPhotoPath;
  final String initials;
  final double size;
  final double radius;
  final Color? bgColor;
  final Color? textColor;
  final bool showBorder;

  const NetworkAvatar({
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
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: showBorder ? Border.all(color: AppColors.border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageChild,
    );
  }
}

/// Renders either the locally picked gallery image or the default network portrait
/// inside enlarged rectangular cards.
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
      child: const Icon(
        Icons.person_rounded,
        size: 64,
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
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
        constraints: BoxConstraints(minHeight: minHeight),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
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
        constraints: BoxConstraints(minHeight: minHeight),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.ink,
            side: const BorderSide(color: AppColors.border),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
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
        const SizedBox(width: 8),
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
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? selectedBorder : AppColors.border,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 5),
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
                const SizedBox(width: 4),
                Icon(Icons.check_rounded, size: 14, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final ReviewItem review;

  const ReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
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
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  review.rating,
                  (_) => const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: AppColors.starAmber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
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
        radius: radius,
        strokeWidth: 1.4,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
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
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        height: 68,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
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
                  right: index == items.length - 1 ? 0 : 6,
                ),
                child: Material(
                  color: isActive ? AppColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => onTap(index),
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 21,
                          color: isActive ? AppColors.primary : AppColors.muted,
                        ),
                        const SizedBox(height: 3),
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

/// Safely opens the booking request bottom sheet as its own StatefulWidget
/// so TextEditingController is disposed only when the sheet route finishes closing.
Future<String?> showBookingRequestSheet({
  required BuildContext context,
  required ServiceProvider provider,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BookingRequestSheet(provider: provider),
  );
}

class _BookingRequestSheet extends StatefulWidget {
  final ServiceProvider provider;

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
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 24),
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
            const SizedBox(height: 16),
            Row(
              children: [
                NetworkAvatar(
                  photoUrl: provider.photoUrl,
                  localPhotoPath: provider.localPhotoPath,
                  initials: provider.fullName.substring(0, 2).toUpperCase(),
                  size: 44,
                  radius: 14,
                  showBorder: true,
                ),
                const SizedBox(width: 12),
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
                      const SizedBox(height: 2),
                      Text(
                        'Describe your issue to send a request',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CategoryBadge(category: provider.category),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Problem Requirement',
              style: AppTheme.body(
                size: 11.5,
                weight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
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
            const SizedBox(height: 14),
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
