import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/features/map/data/map_notifier.dart';
import 'package:tipsy/features/map/presentation/map_search_bar.dart';
import 'package:tipsy/features/map/presentation/map_widget.dart';
import 'package:tipsy/features/venue/presentation/venue_preview.dart';
import 'package:tipsy/widgets/circle_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


// Screen for map section
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reference to mapStateNotifier
    final mapNotifier = ref.read(mapStateNotifierProvider.notifier);

    return Stack(
      children: <Widget>[
        // Map is on the bottom of the stack
        const MapWidget(),

        // Search bar on the top 
        Positioned(
          left: 8,
          right: 8,
          top: 8,
          child: MapSearchBar(),
        ),

        // Button for centering camera on device location
        // it venue preview is open, it moves with it to stay visible
        Consumer(
          builder: (context, ref, child) {
            final isVisible = ref.watch(
              mapStateNotifierProvider.select((s) => s.venuePreview),
            );

            return AnimatedPositioned(
              bottom: isVisible ? 300 : 0,
              right: 0,
              duration: Duration(milliseconds: 150),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleButton(
                  size: 52,
                  onPressed: () async {
                    mapNotifier.setCenterOnDevice(true);
                  }, 
                  child: SvgPicture.asset(
                              'assets/icons/focus_map.svg',
                              width: 30,
                              height: 30,
                              colorFilter: ColorFilter.mode(
                                Theme.of(context).colorScheme.onSurface,
                                BlendMode.srcIn,
                              ),
                            ),
                  ),
              )
            );
          },
        ),

        // When map pin is clicked, corresponding venue preview rolls up 
        // with animation from the bottom
        Consumer(
          builder: (context, ref, child) {
            // To check if venue preview is visible
            final isVisible = ref.watch(
              mapStateNotifierProvider.select((s) => s.venuePreview),
            );
            // To check for changes in desired venue for preview 
            // (Clicking diffrerent pin)
            final selectedVenue = ref.watch(
              mapStateNotifierProvider.select((s) => s.focusedVenue),
            );
            return AnimatedPositioned(
              bottom: isVisible ? 0 : -300,
              left: 0,
              right: 0,
              height: 300,
              duration: Duration(milliseconds: 150),
              child: VenuePreview(
                collapseCard: mapNotifier.hideVenueCard,
                venue: selectedVenue,
              ),
            );
          },
        ),
      ],
    );
  }
}
