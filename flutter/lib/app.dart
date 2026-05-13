import 'package:flutter/material.dart';
import 'package:tipsy/core/global_notice_handler.dart';
import 'package:tipsy/core/global_notice_notifier.dart';
import 'package:tipsy/features/events/presentation/event_listing_screen.dart';
import 'widgets/navbar.dart';
import 'features/map/presentation/map_screen.dart';
import 'features/profile/presentation/profile_gate.dart';

import 'theme/app_theme.dart';

/// Notifier for app theme, changing its values triggers app rerender
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

/// Root widget of the application
/// Configures the [MaterialApp]
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Wrapped in ValueListenableBuilder, to detect [themeNotifier] changes 
    // and rerender UI
    return ValueListenableBuilder(
      valueListenable: themeNotifier,
      builder: (_, currentMode, _) {
        return MaterialApp(
          title: "Tipsy",
          scaffoldMessengerKey: snackbarKey, // Used in [GlobalNoticeHandler]
          themeMode: currentMode, 
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          debugShowCheckedModeBanner: false,

          // Handler for global noticies to ensure visibility on all screens
          builder: (context, child) {
            return GlobalNoticeHandler(child: child!);
          },

          home: const RootScreen(),
        );
      },
    );
  }
}

/// Menages pages and navigation between them
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  // index for currently active page (0 = events, 1 = map, 2 = profil)
  int currentPageIndex = 1;
  // Controller for transitions between pages
  final PageController _pageController = PageController(initialPage: 1);

  @override
  void dispose() {
    _pageController.dispose(); // manual disposal to prevent memory leaks.
    super.dispose();
  }

  /// Method for changing pages, triggered by [NavBar]
  void changeScreen(int index) {
    setState(() {
      currentPageIndex = index;
    });
    _pageController.animateToPage(
      index,
      // duration of transition between pages
      duration: const Duration(milliseconds: 200),
      curve: Curves.linear,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pages are wrapped in GestureDetector to detect user interactions
    // (used for hiding keyboard when clicking on non-interactive widget on page)
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        resizeToAvoidBottomInset: false,

        bottomNavigationBar: NavBar(
          currentPageIndex: currentPageIndex,
          onSelect: changeScreen,
        ),
        body: SafeArea(
          /// SafeArea to add padding for notches
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              // unfocuses when changing pages
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() {
                currentPageIndex = index;
              });
            },
            // List of main pages.
            children: <Widget>[
              EventListingScreen(),
              MapScreen(),
              ProfileGate(),
            ],
          ),
        ),
      ),
    );
  }
}
