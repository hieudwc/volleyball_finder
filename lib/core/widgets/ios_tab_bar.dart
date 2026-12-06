import 'package:flutter/material.dart';
import 'package:volleyball_finder/core/theme/app_colors.dart';
import 'package:volleyball_finder/core/theme/app_text_styles.dart';

class IosTabItem {
  const IosTabItem({required this.label, required this.icon, this.activeIcon});

  final String label;
  final IconData icon;
  final IconData? activeIcon;
}

/// Thanh tab dưới kiểu iOS: nền mờ, đường kẻ mảnh, icon + nhãn nhỏ
/// (Figma › Components › System/Tab Bar).
class IosTabBar extends StatelessWidget {
  const IosTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<IosTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // Nền gần đục (94%) thay cho làm mờ thật: nhìn gần như nhau nhưng không
    // phải làm mờ lại toàn bộ nội dung phía sau ở mỗi khung hình.
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.barMaterial,
        border: Border(top: BorderSide(color: AppColors.separator, width: 0.5)),
      ),
      padding: EdgeInsets.only(
        top: 7,
        bottom: bottomInset > 0 ? bottomInset : 8,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: _TabButton(
                item: items[i],
                active: i == currentIndex,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final IosTabItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.secondaryLabel;
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? (item.activeIcon ?? item.icon) : item.icon,
              size: 25,
              color: color,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: AppTextStyles.tabLabel.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
