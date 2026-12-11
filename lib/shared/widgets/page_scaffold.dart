import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';

/// Page frame that adapts to the window.
///
/// Narrow: a normal app bar. Wide: the shell already provides the navigation
/// and top bar, so the page shows its own heading row and keeps content to a
/// readable width.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.appBarOnlyActions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget body;

  /// Shown on every layout.
  final List<Widget> actions;

  /// Shown only in the narrow app bar, e.g. controls that the wide top bar
  /// already provides.
  final List<Widget> appBarOnlyActions;

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isWideNav(context)) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [...appBarOnlyActions, ...actions],
        ),
        body: SafeArea(top: false, child: body),
      );
    }

    return Material(
      color: AppColors.background,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppTextStyles.h1),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(subtitle!, style: AppTextStyles.caption),
                          ],
                        ],
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
