import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/app.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';
import 'package:tipsy/features/settings/change_email_screen.dart';
import 'package:tipsy/features/settings/change_password_screen.dart';

/// Screen with app settings
/// Allows the user to:
/// - change theme
/// - manage account settings
/// - logout
class SettingsScreen extends ConsumerStatefulWidget {
  /// Wheter account related actions should be visible
  final bool loggedUser;

  const SettingsScreen({super.key, this.loggedUser = false});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Action for logout button
  Future<void> _logout() async {
    await ref.read(profileNotifierProvider.notifier).logout();

    /// Checks if settings screen is still visible (not closed)
    if (!mounted) return;

    /// Leave settings screen
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// Swithing app to the dark theme
  void _setDarkTheme() {
    themeNotifier.value = ThemeMode.dark;
  }

  /// Swithing app to the light theme
  void _setLightTheme() {
    themeNotifier.value = ThemeMode.light;
  }

  /// Opens [ChangePasswordScreen]
  void _passwordChangeOnTap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChangePasswordScreen()),
    );
  }

  /// Opens [ChangeEmailScreen]
  void _emailChangeOnTap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChangeEmailScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  // Button for leaving the settings screen
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new),
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                        FocusManager.instance.primaryFocus?.unfocus();
                      }
                    },
                  ),
                  // Screen title
                  Text(
                    "Nastavení",
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                ],
              ),
              // First section for graphic settings
              Text("Vzhled", style: Theme.of(context).textTheme.headlineMedium),
              // Button for swithing app themes
              if (themeNotifier.value == ThemeMode.light)
                _buttonRow(
                  onTap: _setDarkTheme,
                  child: Text(
                    "Zvolit tmavý režim",
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              if (themeNotifier.value == ThemeMode.dark)
                _buttonRow(
                  onTap: _setLightTheme,
                  child: Text(
                    "Zvolit světlý režim",
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              // Second section for managing users account
              // visible only when `loggedUser` is `true`
              if (widget.loggedUser) ...[
                SizedBox(height: 5),
                Text(
                  "Správa účtu",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                // Button for changing email
                _buttonRow(
                  onTap: _emailChangeOnTap,
                  child: Text(
                    "Změnit email",
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                // Button for changing password
                _buttonRow(
                  onTap: _passwordChangeOnTap,
                  child: Text(
                    "Změnit heslo",
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                // Button for logging out
                _buttonRow(
                  onTap: _logout,
                  child: Text(
                    "Odhlásit se",
                    style: Theme.of(
                      context,
                    ).textTheme.displaySmall!.copyWith(color: Colors.redAccent),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Reusable settings option row that triggers [onTap] when tapped.
  Widget _buttonRow({
    required GestureTapCallback onTap,
    required Widget child,
  }) {
    return Column(
      spacing: 10,
      children: [
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Row(children: [SizedBox(width: 0), child]),
        ),

        /// Button line for separating options
        Container(decoration: BoxDecoration(color: Colors.grey), height: 1),
      ],
    );
  }
}
