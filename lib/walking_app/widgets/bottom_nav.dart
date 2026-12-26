import 'package:material_ui/material_ui.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import 'common.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<NavDestination> kNavDestinations = <NavDestination>[
  NavDestination(
    label: 'Map',
    icon: Icons.location_on_rounded,
    selectedIcon: Icons.location_on_rounded,
  ),
  NavDestination(
    label: 'Leaderboard',
    icon: Icons.bar_chart_rounded,
    selectedIcon: Icons.bar_chart_rounded,
  ),
  NavDestination(
    label: 'Chats',
    icon: Icons.chat_bubble_rounded,
    selectedIcon: Icons.chat_bubble_rounded,
  ),
  NavDestination(
    label: 'Shop',
    icon: Icons.storefront_rounded,
    selectedIcon: Icons.storefront_rounded,
  ),
];

/// Floating white pill with four tabs, shared by every page.
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.selected,
    required this.unreadChats,
    required this.onSelect,
    this.height = 62,
  });

  final int selected;
  final int unreadChats;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1B1D2A).withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < kNavDestinations.length; i++)
            Expanded(
              child: _NavItem(
                key: ValueKey<String>('nav-${kNavDestinations[i].label}'),
                destination: kNavDestinations[i],
                selected: selected == i,
                unread: i == 2 ? unreadChats : 0,
                onTap: () {
                  if (selected == i) return;
                  Haptics.tap();
                  onSelect(i);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.unread,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? Palette.ink : const Color(0xFF8E919C);
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFF0F0F4) : Colors.transparent,
              borderRadius: BorderRadius.circular(26),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 30,
                  height: 25,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Positioned.fill(
                        child: Icon(
                          destination.icon,
                          size: 24,
                          color: color,
                        ),
                      ),
                      if (unread > 0)
                        Positioned(
                          right: -3,
                          top: -5,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: const BoxDecoration(
                              color: Color(0xFFFF5A2A),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$unread',
                              style: appText(10.5, 800, color: Colors.white, height: 1.1),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                  style: appText(
                    11.5,
                    selected ? 800 : 600,
                    color: color,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small circular press wrapper re-used in headers.
class HeaderCircleButton extends StatelessWidget {
  const HeaderCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: () {
        Haptics.tap();
        onTap();
      },
      semanticLabel: semanticLabel,
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: Palette.field, shape: BoxShape.circle),
        child: Icon(icon, size: 23, color: Palette.ink),
      ),
    );
  }
}
