import 'package:flutter/material.dart';

import '../../../core/constants/constant_imports.dart';

class BrandHeader extends StatelessWidget {
  final String? avatarLetter;
  final VoidCallback? onBellTap;

  const BrandHeader({super.key, this.avatarLetter, this.onBellTap});

  @override
  Widget build(BuildContext context) {
    final letter = (avatarLetter == null || avatarLetter!.trim().isEmpty)
        ? 'U'
        : avatarLetter!.trim()[0].toUpperCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.px20,
        Dimensions.px8,
        Dimensions.px12,
        Dimensions.px4,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: Dimensions.px18,
            backgroundColor: ColorConstants.dootxFieldBg,
            child: Text(
              letter,
              style: AppTextStyles.boldText(
                fontSize: Dimensions.px14,
                color: ColorConstants.dootxDarkText,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              StringConstants.appTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Dimensions.px20,
                fontWeight: FontWeight.w800,
                color: ColorConstants.dootxDarkText,
              ),
            ),
          ),
          IconButton(
            onPressed: onBellTap ?? () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: ColorConstants.dootxDarkText,
            ),
          ),
        ],
      ),
    );
  }
}

class ShellHeader extends StatelessWidget {
  final String userName;
  final String? subtitle;
  final VoidCallback? onBellTap;

  const ShellHeader({
    super.key,
    required this.userName,
    this.subtitle,
    this.onBellTap,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final first =
        userName.trim().isEmpty ? 'there' : userName.trim().split(' ').first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandHeader(avatarLetter: first, onBellTap: onBellTap),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.px20,
            Dimensions.px4,
            Dimensions.px20,
            Dimensions.px8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting, $first',
                style: AppTextStyles.boldText(
                  fontSize: Dimensions.px20,
                  color: ColorConstants.dootxDarkText,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: Dimensions.px4),
                Text(
                  subtitle!,
                  style: AppTextStyles.regularText(
                    fontSize: Dimensions.px13,
                    color: ColorConstants.dootxTextGray,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class AppBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<({IconData icon, String label})> items;
  final int? centerIndex;

  const AppBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
    required this.items,
    this.centerIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ColorConstants.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: Dimensions.px8, bottom: Dimensions.px10),
      child: Row(
        children: List.generate(items.length, (i) {
          final selected = i == index;
          final isCenter = centerIndex == i;
          if (isCenter) {
            return Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: Dimensions.px48,
                      height: Dimensions.px48,
                      decoration: const BoxDecoration(
                        color: ColorConstants.dootxOrange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: ColorConstants.white),
                    ),
                    const SizedBox(height: Dimensions.px4),
                    Text(
                      items[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.mediumText(
                        fontSize: Dimensions.px11,
                        color: selected
                            ? ColorConstants.dootxOrange
                            : ColorConstants.dootxTextGray,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[i].icon,
                    color: selected
                        ? ColorConstants.dootxOrange
                        : ColorConstants.dootxMutedGray,
                  ),
                  const SizedBox(height: Dimensions.px4),
                  Text(
                    items[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mediumText(
                      fontSize: Dimensions.px11,
                      color: selected
                          ? ColorConstants.dootxOrange
                          : ColorConstants.dootxTextGray,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
