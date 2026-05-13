import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/offer/data/offer_model.dart';
import 'package:tipsy/features/offer/data/offer_notifier.dart';
import 'package:tipsy/features/offer/presentation/offer_dialog.dart';
import 'package:intl/intl.dart';

/// Widget displaying [Offer] used in [VenuePreview] and [VenueScreen]
class OfferCard extends ConsumerWidget {
  final Offer? offer;

  // `true` if pressing cupon should opens the dialog
  final bool onPressDialog;

  const OfferCard({super.key, required this.offer, this.onPressDialog = false});

  // Opens the dialog
  void openDialog(BuildContext context, WidgetRef ref) {
    if (offer != null) {
      ref.read(offerSeederProvider.notifier).set(offer!);
      showDialog(
        context: context,
        builder: (context) => OfferDialog(offerId: offer!.offerId),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Default color of cupon is gray when it could not 
    // be activated by the user
    Color boxColor = Colors.grey[600]!;
    // If it could be activated, color is changed to Primary color
    if (offer != null && offer!.usable == true && offer!.usedAt == null) {
      boxColor = Theme.of(context).colorScheme.primary;
    }

    return GestureDetector(
      onTap: onPressDialog ? () => openDialog(context, ref) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * .8,
                height: 90,
                child: Row(
                  children: [
                    SizedBox(width: MediaQuery.of(context).size.width * .2),
                    // On the bottom of the stack is text stating that no offer 
                    // currently exists for the venue, which is covered if otherwise
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .55,
                      child: Text(
                        "Aktuálně bez kupónu",
                        style: Theme.of(context).textTheme.displayMedium,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
              // Applying the [CuponClipper]
              ClipPath(
                clipper: (offer == null) ? EmptyClipper() : null,
                child: ClipPath(
                  clipper: CouponClipper(),
                  child: Container(
                    width: MediaQuery.of(context).size.width * .8,
                    height: 90,
                    color: boxColor,
                    alignment: Alignment.center,
                    child: Row(
                      children: [
                        SizedBox(width: MediaQuery.of(context).size.width * .2),
                        // Offer name
                        SizedBox(
                          width: MediaQuery.of(context).size.width * .55,
                          child: Text(
                            (offer == null) ? "" : offer!.name,
                            style: Theme.of(context).textTheme.displayMedium!.copyWith(color: Color.fromARGB(255, 255, 243, 231)),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // If offer is already used or could not be activated by the user
          if (offer?.usedAt != null || offer?.usable == false)
            Padding(
              padding: EdgeInsetsGeometry.only(
                left: MediaQuery.of(context).size.width * .15,
              ),
              child: 
                // Text with additional informations
                (offer?.usedAt != null) 
                  ? Text("(Použito ${DateFormat('dd. MM. HH:mm').format(offer!.usedAt!.toLocal())})", style: Theme.of(context).textTheme.bodyMedium)
                  : Text("(Kupon není dostupný)", style: Theme.of(context).textTheme.bodyMedium)
            ),
        ],
      ),
    );
  }
}

/// Clipper for drawing cupon like shape, used in [OfferCard]
class CouponClipper extends CustomClipper<Path> {
  @override
  /// Returns the clip
  Path getClip(Size size) {
    Path path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Circular cutouts in cupon edges
    double holeRadius = 15.0;
    List<(double, double)> coords = [
      (size.width * .15, 0),
      (size.width * .15, size.height),
      (size.width, 0),
      (size.width, size.height),
    ];
    for (var e in coords) {
      path.addOval(
        Rect.fromCircle(center: Offset(e.$1, e.$2), radius: holeRadius),
      );
    }

    // Circular cutouts in cupon rerfored line
    int holeCount = 5;
    for (int i = 1; i <= holeCount; i++) {
      double y = ((size.height - 20) / (holeCount + 1)) * i;
      path.addOval(
        Rect.fromCircle(
          center: Offset(
            size.width * .15,
            10 + y,
          ),
          radius: 5,
        ),
      );
    }

    path.fillType = PathFillType.evenOdd;
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Clipper for drawing cupon indicating nonexisting offer [OfferCard]
class EmptyClipper extends CustomClipper<Path> {
  /// Returns the clip 
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.addRect(Rect.fromLTRB(0, 0, 0.15 * size.width, size.height));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
