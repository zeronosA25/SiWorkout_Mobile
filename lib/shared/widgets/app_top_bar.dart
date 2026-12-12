import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// App bar reusable dengan dukungan tombol kembali dan aksi.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    required this.title,
    this.actions,
    this.showBack = false,
    this.bottom,
    this.centerTitle = false,
    super.key,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBack;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;

  @override
  Size get preferredSize {
    return Size.fromHeight(64 + (bottom?.preferredSize.height ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: actions,
      bottom: bottom,
      centerTitle: centerTitle,
      automaticallyImplyLeading: showBack,
      toolbarHeight: 64,
      titleSpacing: AppSpacing.lg,
    );
  }
}
