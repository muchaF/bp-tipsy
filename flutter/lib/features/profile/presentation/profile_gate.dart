import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';
import 'package:tipsy/features/profile/presentation/login_screen.dart';
import 'package:tipsy/features/profile/presentation/profile_screen.dart';

/// Main screen for profile page, which decides if
/// [LoginScreen] or [ProfileScreen] should be displayed.
class ProfileGate extends ConsumerWidget {
  const ProfileGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// Current state of notifier for user profile.
    final profileState = ref.watch(profileNotifierProvider);

    return profileState.when(
      skipLoadingOnRefresh: false,
      // Screen for each state of notifier.
      data: (data) {
        // If user is not logged in
        if (data.user == null) {
          return LoginScreen();
        // User is logged in
        } else {
          return ProfileScreen();
        }
      },
      error: (err, stack) => Center(
        child: Text(
          "Něco se nepovedlo, zkontrolujte prosím své\ninternetové připojení a zkuste to prosím požději.",
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}
