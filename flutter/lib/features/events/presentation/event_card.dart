import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tipsy/features/events/data/event_model.dart';
import 'package:tipsy/features/events/presentation/event_screen.dart';
import 'package:intl/intl.dart';

/// Card representing [event] used in event listing on [EventScreen]
class EventCard extends StatelessWidget {
  final Event event;
  static Color textColor = Color(0xffEDE0D4);

  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tap gesture opens EventScreen for coresponding event
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EventScreen(eventId: event.eventId),
          ),
        );
      },
      child: Container(
        // Image placeholder visible only when image is not available
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(26)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 1),
              blurRadius: 6,
              offset: Offset(2, 2),
            ),
          ],
        ),
        width: double.infinity,
        height: 250,
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Image placeholder text
            Container(
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.center,
              color: Color.fromARGB(255, 70, 70, 70),
              child: Text(
                "Pro událost není dostupná žádná fotka.",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: textColor),
                textAlign: TextAlign.center,
              ),
            ),
            // If event has set image url 
            if (event.imageUrl != null)
              Image.network(
                event.imageUrl!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            // Inset shadow from top and bottom edge, to ensure text readability
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.7),
                    Colors.black.withValues(alpha: 0.5),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.5),
                    Colors.black.withValues(alpha: 0.7),
                  ],
                  stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                ),
              ),
            ),
            // Content of the card
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Event name
                    Expanded(
                      child: Text(
                        event.name,
                        style: Theme.of(
                          context,
                        ).textTheme.displayLarge!.copyWith(color: textColor),
                      ),
                    ),
                    SizedBox(width: 10),
                    Column(
                      children: [
                        // Star icon based if liked by user
                        event.isFavourite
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
                                  textColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                        // Like counter
                        Transform.translate(
                          offset: const Offset(
                            0,
                            -5,
                          ),
                          child: Text(
                            event.favouriteCount.toString(),
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium!.copyWith(color: textColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // Event start date row
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/clock.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(
                            textColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          DateFormat(
                            'dd. MM. HH:mm',
                          ).format(event.startsAt.toLocal()),
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge!.copyWith(color: textColor),
                        ),
                      ],
                    ),
                    // Event address row.
                    Row(
                      children: [
                        SizedBox(width: 2),
                        SvgPicture.asset(
                          'assets/icons/location.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(
                            textColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: 14),

                        Text(
                          event.locationDescription,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge!.copyWith(color: textColor),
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
    );
  }
}
