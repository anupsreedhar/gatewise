import 'package:flutter/material.dart';

class GateWiseAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GateWiseAppBar({super.key, required this.title, this.leading});

  final String title;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: leading,
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
