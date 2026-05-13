import 'package:flutter/material.dart';
import 'package:tipsy/features/offer/presentation/offer_card.dart';
import 'package:tipsy/features/venue/data/venue_model.dart';
import 'package:tipsy/features/venue/presentation/venue_screen.dart';

// Widget used for displaying preview about venue aftering
// clicking pin on Map.
class VenuePreview extends StatelessWidget {
  // Callback for closing the widget
  final void Function() collapseCard;

  // Venue data which will be displayed in preview
  final Venue? venue;

  const VenuePreview({
    super.key,
    required this.collapseCard,
    required this.venue,
  });

  @override
  Widget build(BuildContext context) {
    // Whole preview is wrapped in GestureDetector, which opens
    // VenueScreen when clicked
    return GestureDetector(
      onTap: venue == null
          ? null
          : () {
              // for closing keyboard
              FocusManager.instance.primaryFocus?.unfocus();
              // push VenueScreen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VenueScreen(venueId: venue!.id),
                ),
              );
            },

      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(40),
            topLeft: Radius.circular(40),
          ), // rounded corners
        ),
        child: venue == null
            ? Center(child: Text("Detail podniku nelze načíst."))
            : Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start, // align childrens to the left
                children: [
                  Padding(
                    padding: const EdgeInsetsGeometry.directional(
                      start: 25,
                      top: 10,
                      end: 10,
                      bottom: 0,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          // Text widget with name of the venue
                          child: Text(
                            venue!.name,
                            style: Theme.of(context).textTheme.displayLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Button for closing the preview
                        IconButton(
                          onPressed: () {
                            collapseCard();
                          },
                          icon: Icon(Icons.close, size: 32),
                        ),
                      ],
                    ),
                  ),
                  // Cupon widget.
                  OfferCard(offer: venue!.offer),
                  Spacer(flex: 1),
                  Padding(
                    padding: const EdgeInsetsGeometry.directional(
                      start: 25,
                      top: 0,
                      end: 10,
                      bottom: 5,
                    ),
                    // Venue address
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Adresa podniku:",
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          venue!.address,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                      ],
                    ),
                  ),

                  // Opening hours for today
                  Padding(
                    padding: const EdgeInsetsGeometry.directional(
                      start: 25,
                      top: 0,
                      end: 10,
                      bottom: 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment
                          .start, // horizontal alignment (left)
                      children: [
                        Text(
                          "Provozní doba dnes:",
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        // if current status could not be decided
                        if (venue!.relevantOpeningHours == null)
                          Text(
                            "Neuvedeno",
                            style: Theme.of(context).textTheme.displayMedium,
                          )
                        // if currently closed
                        else if (venue!.relevantOpeningHours!.isClosed)
                          Text(
                            "Zavřeno",
                            style: Theme.of(context).textTheme.displayMedium,
                          )
                        // opening - closing hours if currently opened
                        else
                          Text(
                            "${venue!.relevantOpeningHours!.openingHour!} - ${venue!.relevantOpeningHours!.closingHour!}",
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                      ],
                    ),
                  ),
                  Spacer(flex: 2),
                ],
              ),
      ),
    );
  }
}
