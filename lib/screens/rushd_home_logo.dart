import 'package:flutter/material.dart';

import '../models/app_settings.dart';

/// The Rushd logo always opens the public home page, without signing out.
class RushdHomeLogo extends StatelessWidget {
  final double width;
  final ImageErrorWidgetBuilder? errorBuilder;

  const RushdHomeLogo({
    super.key,
    required this.width,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppSettings.instance.tr('Home'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            if (ModalRoute.of(context)?.settings.name == '/home') return;
            Navigator.of(context).pushNamed('/home');
          },
          child: Image.asset(
            'assets/images/rushd_log.png',
            width: width,
            errorBuilder: errorBuilder,
          ),
        ),
      ),
    );
  }
}
