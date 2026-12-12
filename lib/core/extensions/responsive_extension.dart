import 'package:flutter/widgets.dart';

import '../config/responsive_config.dart';

/// Convenient responsive extensions on numbers (.h, .w, .sp, .r, .ht, .wt).
extension ResponsiveExtension on num {
  double get h => ResponsiveConfig.h(this);

  double get w => ResponsiveConfig.w(this);

  double get sp => ResponsiveConfig.sp(this);

  double get r => ResponsiveConfig.r(this);

  SizedBox get ht => SizedBox(height: ResponsiveConfig.h(this));

  SizedBox get wt => SizedBox(width: ResponsiveConfig.w(this));
}
