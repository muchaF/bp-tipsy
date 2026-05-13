import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/core/clock_service.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';
import 'package:tipsy/features/profile/data/user_model.dart';
import 'package:tipsy/features/profile/presentation/payment_button.dart';
import 'package:tipsy/features/settings/settings_screen.dart';
import 'package:tipsy/features/venue/presentation/venue_card.dart';
import 'package:tipsy/widgets/responsive_page.dart';

/// Screen that displays user profile
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _pageRefresh() async {
    await ref.read(profileNotifierProvider.notifier).reload();
  }

  /// Action for Google pay button
  void _onGooglePayResult(dynamic paymentResult) {
    ref.read(profileNotifierProvider.notifier).premiumPayment(paymentResult);
  }

  /// Action for Apple pay button
  void _onApplePayResult(dynamic paymentResult) {
    ref.read(profileNotifierProvider.notifier).premiumPayment(paymentResult);
  }

  @override
  void initState() {
    super.initState();
    // Fetch users favourite venues
    Future.microtask(() {
      ref.read(profileNotifierProvider.notifier).fetchFavouriteVenues();
    });
  }

  @override
  Widget build(BuildContext context) {
    /// Current state of notifier for user profile
    final profileState = ref.watch(profileNotifierProvider);

    return ResponsivePage(
      onRefresh: _pageRefresh,
      child: profileState.when(
        // Screen for each state of notifier
        loading: () => const CircularProgressIndicator(),
        error: (err, stack) => Text(
          "Něco se nepovedlo, zkontrolujte prosím své\ninternetové připojení a zkuste to prosím požději.",
        ),
        data: (profileState) {
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                Row(
                  children: [
                    // Screen title
                    Text(
                      "Můj účet",
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Spacer(),
                    // Button for opening `SettingsScreen`
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                SettingsScreen(loggedUser: true),
                          ),
                        );
                      },
                      icon: Icon(Icons.reorder, size: 32),
                    ),
                  ],
                ),
                SizedBox(height: 40),
                // Current status of user account
                accountStateCard(profileState.user!),
                SizedBox(height: 40),

                // Listing for users favourite venues
                // Section icon and title
                Row(
                  spacing: 5,
                  children: [
                    SizedBox(width: 3),
                    SvgPicture.asset(
                      'assets/icons/star_full.svg',
                      width: 32,
                      height: 32,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    Text(
                      "Oblíbené podniky",
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                // Card for each venue
                ...profileState.favouriteVenueList.map(
                  (e) => VenueCard(venue: e),
                ),
                // If user has no favourite venue
                if (profileState.favouriteVenueList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      "Zatím nemáte žádný podnik označený jako oblíbený.",
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Widget for displaying current premium status and an option
  /// to upgrade or extend it.
  Widget accountStateCard(User user) {
    bool hasPremium = user.hasPremium;
    int? premiumDaysLeft;
    // Formated premium price.
    String premiumPrice = user.premiumPrice % 1 == 0
        ? user.premiumPrice.toInt().toString()
        : user.premiumPrice.toStringAsFixed(2);
    // Remaining premium days for the user.
    if (user.premiumUntil != null) {
      premiumDaysLeft = user.premiumUntil!
          .difference(ClockService().now)
          .inDays;
    }
    return Container(
      width: MediaQuery.of(context).size.width * .85,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 16),
          // Current state
          if (hasPremium) ...[
            Text(
              "Premium účet",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              "Zbývá $premiumDaysLeft dní",
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ] else
            Text(
              "Běžný účet",
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          SizedBox(height: 8),
          // Current primum activation price for the user.
          if (hasPremium)
            Text(
              "Prodloužit o 30 dnů za $premiumPrice kč",
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            )
          else
            Text(
              "Aktivovat premium na 30 dnů za $premiumPrice kč",
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          // Payment button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: PaymentButton(
              onApplePayResult: _onApplePayResult,
              onGooglePayResult: _onGooglePayResult,
            ),
          ),
        ],
      ),
    );
  }
}
