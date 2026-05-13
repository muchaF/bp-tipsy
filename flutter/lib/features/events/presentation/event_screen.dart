import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/core/launcher_utils.dart';
import 'package:tipsy/features/events/data/event_notifier.dart';
import 'package:tipsy/widgets/circle_button.dart';
import 'package:tipsy/widgets/responsive_page.dart';
import 'package:intl/intl.dart';

/// Screen that displays detailed information about event specified by [eventId].
class EventScreen extends ConsumerWidget {
  /// Identifier of venue which should be displayed
  final int eventId;

  const EventScreen({super.key, required this.eventId});

  /// Action for reloading data on screen, used as callback for [ResponsivePage]
  Future<void> pageRefresh(WidgetRef ref) async {
    await ref.read(eventNotifierProvider.notifier).reload();
  }

  /// Action for clicking star button
  Future<void> favouriteButtonOnPress(WidgetRef ref) async {
    await ref.read(eventNotifierProvider.notifier).toggleFavourite(eventId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Currect state of notifier for event specified by `eventId`
    final event = ref.watch(
      eventNotifierProvider.select((state) => state.value?.eventMap[eventId]),
    );
    // If event could not be loaded
    if (event == null) return CircularProgressIndicator();

    return Scaffold(
      body: ResponsivePage(
        onRefresh: () => pageRefresh(ref),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      "Pro událost není dostupná žádná fotka.",
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Color.fromARGB(255, 221, 221, 221),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Places image on top of placeholder when available
                  if (event.imageUrl != null)
                    Image(
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      image: NetworkImage(event.imageUrl!),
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
              // Row with event name and star button
              Padding(
                padding: EdgeInsetsGeometry.fromLTRB(12, 4, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Event name text widget
                        Expanded(
                          child: Text(
                            event.name,
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              padding: EdgeInsets.all(-10),
                              onPressed: () async {
                                await favouriteButtonOnPress(ref);
                              },
                              // Star button widget
                              icon: event.isFavourite
                                  ? SvgPicture.asset(
                                      'assets/icons/star_full.svg',
                                      width: 30,
                                      height: 30,
                                      colorFilter: ColorFilter.mode(
                                        Theme.of(context).colorScheme.primary,
                                        BlendMode.srcIn,
                                      ),
                                    )
                                  : SvgPicture.asset(
                                      'assets/icons/star.svg',
                                      width: 30,
                                      height: 30,
                                      colorFilter: ColorFilter.mode(
                                        Theme.of(context).colorScheme.onSurface,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                            ),
                            // Like counter
                            Transform.translate(
                              offset: const Offset(
                                0,
                                -8,
                              ), // Pulls text up by 8 pixels
                              child: Text(event.favouriteCount.toString()),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Event start date row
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
                          DateFormat(
                            'dd. MM. HH:mm',
                          ).format(event.startsAt.toLocal()),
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
                          event.locationDescription,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    // Markdown widget for event description.
                    MarkdownBody(
                      data: event.description,
                      styleSheet:
                          MarkdownStyleSheet.fromTheme(
                            Theme.of(context),
                          ).copyWith(
                            h1: Theme.of(context).textTheme.headlineMedium,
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
                          if (event.webUrl != null)
                            Column(
                              children: [
                                CircleButton(
                                  onPressed: () =>
                                      LauncherUtils.openWeb(event.webUrl!),
                                  child: Icon(Icons.web, size: 32),
                                ),
                                Text("Web"),
                              ],
                            ),
                          // if venue has set phone number, display button for opening it in
                          // defualt dialer application
                          if (event.phoneNumber != null)
                            Column(
                              children: [
                                CircleButton(
                                  onPressed: () => LauncherUtils.openDialer(
                                    event.phoneNumber!,
                                  ),
                                  child: Icon(Icons.phone, size: 32),
                                ),
                                Text("Kontakt"),
                              ],
                            ),
                        ],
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
