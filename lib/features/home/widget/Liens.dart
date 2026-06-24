import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LiensDashbord extends StatelessWidget {
  final Function onTap;
  final String title;
  final bool selected;
  final IconData leading;
  const LiensDashbord(
      {super.key,
      required this.onTap,
      required this.title,
      required this.selected,
      required this.leading});

  @override
  Widget build(BuildContext context) {
    return !selected
        ? Padding(
            padding: const EdgeInsets.all(2.0),
            child: ShadButton(
              height: 30,
              mainAxisAlignment: MainAxisAlignment.start,
              padding: EdgeInsets.zero,
              hoverBackgroundColor: AppColors.backgroundCard.withOpacity(0.2),
              backgroundColor: Colors.transparent,
              onPressed: () => onTap(),
              child: Row(
                children: [
                  const SizedBox(width: 15),
                  Icon(
                    leading,
                    color: AppColors.textsecondary,
                    size: 15,
                  ),
                  const SizedBox(width: 15),
                  Text(
                    title,
                    style: TextStyle(
                        color: AppColors.textsecondary, fontWeight: FontWeight.w400, fontSize: 12),
                  ),
                ],
              ),
            ),
          )
        : ShadButton(
            shadows: [
              BoxShadow(
                color: AppColors.slate400.withOpacity(0.1),
                blurRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
            height: 30,
            mainAxisAlignment: MainAxisAlignment.start,
            padding: EdgeInsets.zero,
            hoverBackgroundColor: AppColors.backgroundCard.withOpacity(0.2),
            backgroundColor: AppColors.backgroundCard.withOpacity(0.2),
            onPressed: () => onTap(),
            child: Row(
              children: [
                const SizedBox(width: 15),
                Icon(
                  leading,
                  color: AppColors.textHeading.withOpacity(0.4),
                  size: 15,
                ),
                const SizedBox(width: 15),
                Text(
                  title,
                  style: TextStyle(color: AppColors.textHeading, fontSize: 13),
                ),
              ],
            ),
          );
  }
}

class LiensDashbord2 extends StatelessWidget {
  final Function onTap;
  final String title;
  final IconData leading;
  const LiensDashbord2(
      {super.key, required this.onTap, required this.title, required this.leading});

  @override
  Widget build(BuildContext context) {
    return ShadButton(
      height: 42,
      mainAxisAlignment: MainAxisAlignment.start,
      padding: EdgeInsets.zero,
      hoverBackgroundColor: AppColors.slate100.withOpacity(0.7),
      backgroundColor: Colors.transparent,
      onPressed: () => onTap(),
      child: Row(
        children: [
          const SizedBox(width: 15),
          Icon(
            leading,
            color: AppColors.slate400,
            size: 20,
          ),
          const SizedBox(width: 15),
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                    color: AppColors.slate400,
                    overflow: TextOverflow.clip,
                    fontWeight: FontWeight.w400,
                    fontSize: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
