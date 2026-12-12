import 'package:flutter/widgets.dart';

/// MediaQuery-based responsive scaling engine anchored to a 375x812 design frame.
class ResponsiveConfig {
  static const double baseWidth = 375.0;
  static const double baseHeight = 812.0;

  static double screenWidth = baseWidth;
  static double screenHeight = baseHeight;
  static double _scaleW = 1.0;
  static double _scaleH = 1.0;
  static double _scaleText = 1.0;

  static void init(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width <= 0 || size.height <= 0) return;

    screenWidth = size.width;
    screenHeight = size.height;
    _scaleW = (screenWidth / baseWidth).clamp(0.85, 1.25);
    _scaleH = (screenHeight / baseHeight).clamp(0.85, 1.25);
    _scaleText = _scaleW.clamp(0.90, 1.15);
  }

  static double w(num value) => value.toDouble() * _scaleW;

  static double h(num value) => value.toDouble() * _scaleH;

  static double sp(num value) => value.toDouble() * _scaleText;

  static double r(num value) =>
      value.toDouble() * (_scaleW < _scaleH ? _scaleW : _scaleH);
}
