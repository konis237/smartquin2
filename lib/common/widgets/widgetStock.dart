import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class cardStock extends StatelessWidget {
  final String title;
  final IconData iconData;
  final String description;
  final String buttonDescription;
  final Function onTap;
  final Color color;
  const cardStock({
    super.key,
    required this.title,
    required this.description,
    required this.buttonDescription,
    required this.onTap,
    required this.color,
    required this.iconData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: EdgeInsets.all(10),
      child: ShadButton.outline(
        backgroundColor: color.withOpacity(0.8),
        onPressed: () => onTap(),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text(buttonDescription),
      ),
    );
  }
}
