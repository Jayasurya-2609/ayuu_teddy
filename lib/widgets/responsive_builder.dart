import 'package:flutter/material.dart';

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.breakpoint = 900,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= 1200 && desktop != null) {
          return desktop!;
        }
        if (width >= breakpoint && tablet != null) {
          return tablet!;
        }
        return mobile;
      },
    );
  }
}











