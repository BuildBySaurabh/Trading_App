import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Layout breakpoints, in logical pixels.
abstract final class Breakpoints {
  /// From this width the bottom bar is replaced by a navigation rail.
  static const double wideNav = 720;

  /// The rail needs some height for its destinations. A phone held sideways is
  /// wide but short, so it keeps the bottom bar.
  static const double wideNavMinHeight = 520;

  /// From this width the rail is expanded with labels beside the icons.
  static const double sidebar = 1100;

  /// Page content never grows wider than this.
  static const double maxContent = 1440;

  /// Market content at least this wide shows the detail panel beside the table.
  static const double marketTwoPane = 980;

  static const double _railWidth = 85;
  static const double _extendedRailWidth = 213;

  static bool isWideNav(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= wideNav && size.height >= wideNavMinHeight;
  }

  static bool isSidebarExtended(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= sidebar;

  /// Whether the Market page has room for the detail panel beside the table.
  static bool marketHasDetailPanel(BuildContext context) {
    if (!isWideNav(context)) return false;
    final width = MediaQuery.sizeOf(context).width;
    final rail = isSidebarExtended(context) ? _extendedRailWidth : _railWidth;
    return math.min(width - rail, maxContent) >= marketTwoPane;
  }
}
