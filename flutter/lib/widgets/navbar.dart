import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

/// Nagivation bar located at the bottom of the screen. 
/// 
/// It indicates currently selected page and could be used for switching 
/// between them.
class NavBar extends StatelessWidget {
  /// The index of the currently active page
  final int currentPageIndex;

  /// Callback triggered by selecting new page.
  final ValueChanged<int> onSelect;

  const NavBar({
    super.key,
    required this.currentPageIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // color used for icon and label representing currently active page
    final normalColor = Theme.of(context).colorScheme.onSurface;
    // color used for rest of the icons and labels
    final selectedColor = Theme.of(context).colorScheme.primary;

    return Container(
    // Drop down shadow  
    decoration: BoxDecoration(
      boxShadow: [
       BoxShadow(
          blurStyle: BlurStyle.normal, 
          color: Colors.black,
          blurRadius: 4,
          spreadRadius: 0, 
          offset: const Offset(0, -1), 
        ),
      ],
    ),
    child: NavigationBarTheme(
      // NarBar style
      data: NavigationBarThemeData(
          indicatorColor: Colors.transparent,

          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
            // style of label for currently active page
            if (states.contains(WidgetState.selected)) {
              return TextStyle(
                color: Theme.of(context).colorScheme.primary, 
                fontWeight: FontWeight.bold,
              );
            }
            // default style of labels
            return TextStyle(color: Theme.of(context).colorScheme.onSurface);
          }),
        ),
      child: NavigationBar(
        indicatorColor: Colors.transparent,
        // Passing reference to callback
        onDestinationSelected: onSelect,
        selectedIndex: currentPageIndex,
        // List of navigation items where each item is pair of icon and label
        destinations: <Widget>[
          NavigationDestination(
            icon: navbarIcon('assets/icons/event_section.svg', normalColor),
            selectedIcon: navbarIcon('assets/icons/event_section.svg', selectedColor),
            label: 'Události',
          ),
          NavigationDestination(
            icon: navbarIcon('assets/icons/map_section.svg', normalColor),
            selectedIcon: navbarIcon('assets/icons/map_section.svg', selectedColor),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: navbarIcon('assets/icons/profile_section.svg', normalColor),
            selectedIcon: navbarIcon('assets/icons/profile_section.svg', selectedColor),
            label: 'Profil',
          ),
        ],
      ),
    ));
  }

  // Helper method for icons in navbar
  Widget navbarIcon(String asset, Color color) {
    return SvgPicture.asset(
      asset,
      width: 30,
      height: 30,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
