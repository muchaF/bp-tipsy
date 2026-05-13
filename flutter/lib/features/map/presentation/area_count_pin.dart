import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

/// Pin for indication how many venues are in the area
/// used as marker in [MapWidget]
class AreaCountPin extends StatelessWidget {
  final int count;

  const AreaCountPin({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -30),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(0, 2),
            // drop down shadow effect for the pin
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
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
              color: Color.lerp(
                Theme.of(context).colorScheme.primary,
                Colors.white,
                0.8,
              ),
            ),
          ),
          // Number of venues in the area
          Positioned(
            top: 21,
            child: Text(
              "$count",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          // Pin border
          SvgPicture.asset(
            'assets/icons/venue_pin_empty.svg',
            width: 60,
            height: 60,
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.primary,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}
