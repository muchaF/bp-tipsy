import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/features/venue/data/venue_model.dart';
import 'package:tipsy/features/venue/presentation/venue_screen.dart';

// Venue card for favourite venue listing on user profile page.
class VenueCard extends StatelessWidget {
  // Venue which will be represented by the card
  final Venue venue;

  const VenueCard({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    // String indicating current open status of venue
    String isOpenString = "Neuvedeno";
    if (venue.isOpen != null) {
      isOpenString = (venue.isOpen!) ? "Otevřeno" : "Zavřeno";
    }
    // Offer color is using Primary color when is usable or
    // grey if already used or unusable
    Color offerColor = Colors.grey;
    if (venue.offer?.usable == true && venue.offer?.usedAt == null) {
      offerColor = Theme.of(context).colorScheme.primary;
    }

    return GestureDetector(
      // when card is tapped it opens VenueScreen with details.
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VenueScreen(venueId: venue.id),
          ),
        );
      },
      child: Container(
        height: 70,
        // Line at the bottom of the card, for thier separation
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey, width: 1.0)),
        ),
        child: Row(
          children: [
            // Venue name
            Expanded(
              flex: 4,
              child: Text(
                venue.name,
                style: Theme.of(context).textTheme.displayMedium,
              ),
            ),
            // Text describing open status 
            Expanded(
              flex: 3,
              child: Center(
                child: Text(
                  isOpenString,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            // Cupon icon if venue currently has offer.
            Expanded(
              flex: 1,
              child: (venue.offer == null)
                  ? SizedBox.shrink()
                  : Stack(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/cupon_full.svg',
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(
                            offerColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        SvgPicture.asset(
                          'assets/icons/cupon.svg',
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(
                            Colors.black,
                            BlendMode.srcIn,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
