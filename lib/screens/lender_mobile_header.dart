import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import 'rushd_home_logo.dart';

/// Consistent navigation for phone-sized lender screens. Desktop/tablet
/// headers remain owned by their original screens.
class LenderMobileHeader extends StatelessWidget {
  const LenderMobileHeader({
    super.key,
    required this.activeIndex,
    required this.trailing,
    this.onHome,
    this.onManage,
    this.onReview,
    this.showNavigation = true,
  });

  final int activeIndex;
  final Widget trailing;
  final VoidCallback? onHome;
  final VoidCallback? onManage;
  final VoidCallback? onReview;
  final bool showNavigation;

  @override
  Widget build(BuildContext context) {
    final labels = ['Home', 'Manage Offers', 'Review Requests'];
    final actions = [onHome, onManage, onReview];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              const RushdHomeLogo(width: 110),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailing,
                ),
              ),
            ],
          ),
          if (showNavigation) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == activeIndex,
                      button: true,
                      child: InkWell(
                        onTap: actions[i],
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 10,
                          ),
                          child: Column(
                            children: [
                              AppText(
                                labels[i],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: i == activeIndex
                                      ? Colors.lightBlue
                                      : Colors.white60,
                                  fontSize: 12,
                                  fontWeight: i == activeIndex
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 25,
                                height: 2,
                                color: i == activeIndex
                                    ? Colors.lightBlue
                                    : Colors.transparent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
