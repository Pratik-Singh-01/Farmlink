import 'package:flutter/material.dart';

import '../core/theme.dart';

class BottomItem {
  const BottomItem(this.icon, this.label, {this.badge = 0, this.selectedIcon});
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final int badge;
}

/// Clean bottom navigation: hairline top border, a soft pill behind the active icon.
class FarmlinkBottomBar extends StatelessWidget {
  const FarmlinkBottomBar({super.key, required this.items, required this.index, required this.onTap});
  final List<BottomItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: FL.surface,
        border: Border(top: BorderSide(color: FL.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                          decoration: BoxDecoration(
                            color: i == index ? FL.listings : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Badge(
                            isLabelVisible: items[i].badge > 0,
                            label: Text('${items[i].badge}'),
                            backgroundColor: FL.decline,
                            child: Icon(
                              i == index ? (items[i].selectedIcon ?? items[i].icon) : items[i].icon,
                              size: 23,
                              color: i == index ? FL.greenDark : FL.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                            color: i == index ? FL.ink : FL.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
