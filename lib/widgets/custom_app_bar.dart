import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(60.0);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: TextStyle(color: Colors.black)),
      backgroundColor: Colors.grey.shade50,
      elevation: 0,
      actions: [
        IconButton(icon: Icon(Icons.notifications_outlined, color: Colors.black), onPressed: () {}),
        IconButton(icon: Icon(Icons.settings_outlined, color: Colors.black), onPressed: () {}),
      ],
    );
  }
}