import 'package:flutter/material.dart';

/// Shared layout primitives used by every Rushd surface.
///
/// The breakpoints describe available content width rather than a particular
/// device. This keeps the same rules working in split-screen tablet layouts,
/// browser resize, RTL, and desktop web.
class RushdResponsive extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;

  const RushdResponsive({
    super.key,
    required this.child,
    this.maxWidth = 1180,
    this.padding,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width < 480
        ? 16.0
        : width < 900
        ? 24.0
        : 40.0;
    final content = Padding(
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
    return scrollable ? SingleChildScrollView(child: content) : content;
  }
}

class RushdResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final double breakpoint;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  const RushdResponsiveRow({
    super.key,
    required this.children,
    this.breakpoint = 720,
    this.gap = 20,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < breakpoint;
      if (compact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _withGap(Axis.vertical),
        );
      }
      return Row(
        crossAxisAlignment: crossAxisAlignment,
        children:
            children
                .map((child) => Expanded(child: child))
                .expand((child) => [child, SizedBox(width: gap)])
                .toList()
              ..removeLast(),
      );
    },
  );

  List<Widget> _withGap(Axis axis) =>
      children
          .expand(
            (child) => [
              child,
              SizedBox(
                height: axis == Axis.vertical ? gap : 0,
                width: axis == Axis.horizontal ? gap : 0,
              ),
            ],
          )
          .toList()
        ..removeLast();
}

Widget rushdAdaptiveImage(String asset, {double desktopWidth = 180}) =>
    LayoutBuilder(
      builder: (context, constraints) => Image.asset(
        asset,
        width: (constraints.maxWidth * .42).clamp(110.0, desktopWidth),
        fit: BoxFit.contain,
      ),
    );
