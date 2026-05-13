import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/core/launcher_utils.dart';
import 'package:tipsy/features/offer/presentation/offer_card.dart';
import 'package:tipsy/features/venue/data/opening_hours_model.dart';
import 'package:tipsy/features/venue/data/venue_notifier.dart';
import 'package:tipsy/widgets/circle_button.dart';
import 'package:tipsy/widgets/responsive_page.dart';
import 'package:intl/intl.dart';

/// Screen that displays detailed information about venue specified by [venueId].
class VenueScreen extends ConsumerWidget {
  /// Identifier of venue which should be displayed
  final int venueId;

  const VenueScreen({super.key, required this.venueId});

  /// Action for reloading data on screen, used as callback for [ResponsivePage]
  Future<void> pageRefresh(WidgetRef ref) async {
    await ref.read(venueNotifierProvider(venueId).notifier).reload();
  }

  /// Action for clicking star button
  Future<void> favouriteButtonOnPress(WidgetRef ref) async {
    await ref.read(venueNotifierProvider(venueId).notifier).toggleFavourite();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// Current state of notifier for specific venue
    final venueScreenState = ref.watch(venueNotifierProvider(venueId));

    return Scaffold(
      body: ResponsivePage(
        onRefresh: () => pageRefresh(ref), // reload callback
        child: SafeArea(
          child: venueScreenState.when(
            // Screen for each state of notifier
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(
              child: Text(
                textAlign: TextAlign.center,
                "Něco se nepovedlo, zkontrolujte své\ninternetové připojení a zkuste to prosím požději.",
              ),
            ),
            data: (data) {
              if (data == null) {
                return Center(
                  child: Text(
                    textAlign: TextAlign.center,
                    "Něco se nepovedlo, zkontrolujte své\ninternetové připojení a zkuste to prosím požději.",
                  ),
                );
                // state in which data are fetched and parsed correctly
              } else {
                return Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // align children to the left
                  children: [
                    // Image with back button
                    Stack(
                      children: [
                        // Image placeholder visible only when image is not available
                        Container(
                          width: double.infinity,
                          height: 250,
                          alignment: Alignment.center, // Centers the child text
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(color: Color.fromARGB(200, 20, 20, 20)),
                              BoxShadow(
                                color: Color.fromARGB(255, 50, 50, 50),
                                spreadRadius: -10.0,
                                blurRadius: 15.0,
                              ),
                            ],
                          ),
                          // Image placeholder info
                          child: Text(
                            "Pro podnik není dostupná žádná fotka.",
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  color: Color.fromARGB(255, 221, 221, 221),
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        // Places image on top of placeholder when available
                        if (data.imageUrl != null)
                          Image(
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover,
                            image: NetworkImage(data.imageUrl!),
                          ),
                        // Back button positioned in the top left corner
                        Positioned(
                          left: 10,
                          top: 10,
                          child: CircleButton(
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                                FocusManager.instance.primaryFocus?.unfocus();
                              }
                            },
                            child: Icon(Icons.arrow_back_ios_new, size: 32),
                          ),
                        ),
                      ],
                    ),
                    // Row with venue name and star button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            // Venue name text widget
                            child: Text(
                              data.name,
                              style: Theme.of(context).textTheme.displayLarge,
                            ),
                          ),
                          // Star button widget
                          IconButton(
                            onPressed: () async {
                              await favouriteButtonOnPress(ref);
                            },
                            padding: EdgeInsets.all(-8),
                            icon: data.isFavourite
                                ? SvgPicture.asset(
                                    'assets/icons/star_full.svg',
                                    width: 35,
                                    height: 35,
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(context).colorScheme.primary,
                                      BlendMode.srcIn,
                                    ),
                                  )
                                : SvgPicture.asset(
                                    'assets/icons/star.svg',
                                    width: 35,
                                    height: 35,
                                    colorFilter: ColorFilter.mode(
                                      Theme.of(context).colorScheme.onSurface,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    // Cupon widget
                    OfferCard(offer: data.offer, onPressDialog: true),
                    // Venue info section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16.0,
                        16.0,
                        16.0,
                        16.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment
                            .start, // align children to the left
                        spacing: 5,
                        children: [
                          // Open status row.
                          Row(
                            children: [
                              SvgPicture.asset(
                                'assets/icons/clock.svg',
                                width: 20,
                                height: 20,
                                colorFilter: ColorFilter.mode(
                                  Theme.of(context).colorScheme.onSurface,
                                  BlendMode.srcIn,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                data.isOpen == null
                                    ? "Neuvedeno"
                                    : data.isOpen! == true
                                    ? "Právě otevřeno"
                                    : "Momentálně zavřeno",
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                          // Address name row.
                          Row(
                            children: [
                              SizedBox(width: 2),
                              SvgPicture.asset(
                                'assets/icons/location.svg',
                                width: 20,
                                height: 20,
                                colorFilter: ColorFilter.mode(
                                  Theme.of(context).colorScheme.onSurface,
                                  BlendMode.srcIn,
                                ),
                              ),
                              SizedBox(width: 14),
                              Text(
                                data.address,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                          // Opening hours.
                          if (data.openingHoursMap.isNotEmpty) ...[
                            Text(
                              "Provozní doba",
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            OpeningHoursWidget(
                              openingHours: data.openingHoursMap,
                            ),
                          ],
                          SizedBox(height: 12),
                          // Markdown widget for venue description.
                          if (data.description != null)
                            MarkdownBody(
                              data: data.description!,
                              styleSheet:
                                  MarkdownStyleSheet.fromTheme(
                                    Theme.of(context),
                                  ).copyWith(
                                    h1: Theme.of(
                                      context,
                                    ).textTheme.headlineMedium,
                                    p: Theme.of(context).textTheme.bodyMedium,
                                  ),
                            ),
                        ],
                      ),
                    ),
                    // Spacer to move rest of the widgets to the botton of the page
                    // if content isnt high enough
                    Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        widthFactor: MediaQuery.of(context).size.width,
                        // Column of button for opening external resources.
                        child: Column(
                          spacing: 10,
                          children: [
                            Row(
                              spacing: 30,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // if venue has set web url, display button for opening it
                                // in default browser
                                if (data.webUrl != null)
                                  Column(
                                    children: [
                                      CircleButton(
                                        onPressed: () =>
                                            LauncherUtils.openWeb(data.webUrl!),
                                        child: Icon(Icons.web, size: 32),
                                      ),
                                      Text("Web"),
                                    ],
                                  ),
                                // if venue has set phone number, display button for opening it in
                                // defualt dialer application
                                if (data.phoneNumber != null)
                                  Column(
                                    children: [
                                      CircleButton(
                                        onPressed: () =>
                                            LauncherUtils.openDialer(
                                              data.phoneNumber!,
                                            ),
                                        child: Icon(Icons.phone, size: 32),
                                      ),
                                      Text("Kontakt"),
                                    ],
                                  ),
                              ],
                            ),
                            // Text widget stating last mofification of informations about venue
                            if (data.lastModification != null)
                              Text(
                                "(Naposledy aktualizováno ${DateFormat('dd.MM.yyyy').format(data.lastModification!)})",
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

/// Helper widget displaying opening hours rows for each day.
class OpeningHoursWidget extends StatelessWidget {
  /// Opening hours mapped by day in week.
  final Map<int, OpeningHours> openingHours;

  /// Map for display names of each week day.
  static const List<String> weekdayNames = [
    "Pondělí",
    "Uterý",
    "Středa",
    "Čtvrtek",
    "Pátek",
    "Sobota",
    "Neděle",
  ];

  const OpeningHoursWidget({super.key, required this.openingHours});

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Column(
      children: [
        ...openingHours.entries.map((hours) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                width: screenWidth * .4,
                child: Text(weekdayNames[hours.value.dayOfWeek - 1]),
              ),
              // If its closed whole day.
              if (hours.value.isClosed)
                SizedBox(width: screenWidth * .5, child: Text("Zavřeno"))
              else ...[
                // Opening hour.
                SizedBox(
                  width: screenWidth * .25,
                  child: Text(hours.value.openingHour!),
                ),
                // Closing hour.
                SizedBox(
                  width: screenWidth * .25,
                  child: Text(hours.value.closingHour!),
                ),
              ],
            ],
          );
        }),
      ],
    );
  }
}
