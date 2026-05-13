import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:tipsy/features/venue/data/venue_model.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Map pin representing venue on the [MapWidget]
class VenuePin extends StatelessWidget {
  // Venue data for deciding elements of the pin
  final Venue venue;

  const VenuePin({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    // Pin color is grey, when open status could not be decided
    // otherwise green when open or red when closed
    Color pinColor = Colors.grey;
    if (venue.isOpen != null) {
      pinColor = venue.isOpen! ? Colors.green : Colors.red;
    }
    // Offer color is using Primary color when is usable or 
    // grey if already used or unusable
    Color offerColor = Colors.grey;
    if (venue.offer != null) {
      if (venue.offer!.usable) offerColor = Theme.of(context).colorScheme.primary;
      if (venue.offer!.usedAt != null) offerColor = Colors.grey;
    }

    return Transform.translate(
      // Pin is offset to align bottom edge of pin symbol with center of this widget
      // to corrently represent geographic position of venue on the map
      offset: const Offset(0, -30),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // drop down shadow effect for the pin
          Transform.translate(
            offset: const Offset(0, 2),
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6), // blur
              child: SvgPicture.asset(
                'assets/icons/venue_pin_full.svg',
                width: 64,
                height: 64,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: .9),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          // Background circle
          Positioned(
            top: 8,
            child: Icon(
              Icons.circle,
              size: 56,
              // color is blend of pinColor and white color in ratio 2:8
              color: Color.lerp(pinColor, Colors.white, 0.8),
            ),
          ),
          // Pin icon
          SvgPicture.asset(
            'assets/icons/venue_pin.svg',
            width: 60,
            height: 60,
            colorFilter: ColorFilter.mode(pinColor, BlendMode.srcIn),
          ),
          // if user has this venue marked as favourite
          if (venue.isFavourite)
            // Star icon
            Positioned(
              bottom: 17,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/star_full.svg',
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(Theme.of(context).colorScheme.primary, BlendMode.srcIn),
                  ),
                  // The Main Icon
                  SvgPicture.asset(
                    'assets/icons/star.svg',
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
                  ),
                ],
              ),
            ),
          // if any offer currently exists for venue
          if (venue.offer != null)
            // Venue icon
            Positioned(
              top: 0,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Stack(
                alignment: Alignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/cupon_full.svg',
                    width: 18,
                    height: 18,
                    colorFilter: ColorFilter.mode(offerColor, BlendMode.srcIn),
                  ),
                  SvgPicture.asset(
                    'assets/icons/cupon.svg',
                    width: 18,
                    height: 18,
                    colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcIn),
                  ),
                ],)
                ],
              ),
            ),
        ],
      ),
    );
  }
}
