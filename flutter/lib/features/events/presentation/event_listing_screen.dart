import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/features/events/data/event_notifier.dart';
import 'package:tipsy/features/events/presentation/event_card.dart';
import 'package:tipsy/widgets/responsive_page.dart';

/// Screen for event section
class EventListingScreen extends ConsumerStatefulWidget {
  const EventListingScreen({super.key});

  @override
  ConsumerState<EventListingScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<EventListingScreen> {
  /// Action for reloading data on screen, used as callback for [ResponsivePage]
  Future<void> pageRefresh() async {
    await ref.read(eventNotifierProvider.notifier).reload();
  }

  @override
  Widget build(BuildContext context) {
    /// Current state of notifier for events
    final eventListingState = ref.watch(eventNotifierProvider);

    return ResponsivePage(
      onRefresh: pageRefresh,
      child: eventListingState.when(
        // Screen for each state of notifier
        error: (err, stack) => Center(child: Text(textAlign: TextAlign.center,
          "Něco se nepovedlo, zkontrolujte své\ninternetové připojení a zkuste to prosím požději.",
        )),
        loading: () => const Center(child: CircularProgressIndicator()),
        data: (data) {
          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              spacing: 10,
              children: [
                // Section title
                Row(
                  children: [
                    Text(
                      "Události",
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Spacer(),
                  ],
                ),
                // Listing of active or upcomming events
                ...data.eventMap.values.map((e) => EventCard(event: e)),
                // Message under listing stating there is no other events
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/beer.svg',
                          width: 30,
                          height: 30,
                          colorFilter: ColorFilter.mode(
                            Theme.of(context).colorScheme.onSurface,
                            BlendMode.srcIn,
                          ),
                        ),
                        Text(
                          "Více událostí už není... \nasi by se mělo něco uspořádat!",
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
