import 'package:flutter/material.dart';

import 'app_top_bar.dart';

/// Каркас екрана за Layout Contract:
/// [TopBar 56] → [контент, що скролиться, поля 20, відступ зверху 24] → [фіксований футер].
class AppScreenScaffold extends StatelessWidget {
  const AppScreenScaffold({
    super.key,
    this.title,
    this.showBack = true,
    required this.child,
    this.footer,
    this.topPadding = 24,
    this.useCloseIcon = false,
  });

  final String? title; // null — без верхньої панелі (екран входу)
  final bool showBack;
  final Widget child;
  final Widget? footer;
  final double topPadding;
  final bool useCloseIcon; // ✕ замість стрілки (екрани створення/редагування)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (title != null)
              AppTopBar(
                  title: title!,
                  showBack: showBack,
                  useCloseIcon: useCloseIcon),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, topPadding, 20, 24),
                child: child,
              ),
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}
