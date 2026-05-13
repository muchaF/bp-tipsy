import 'package:flutter/material.dart';

/// Circular button used for wrapping a child widget
class CircleButton extends StatelessWidget {
  /// Callback method triggered by tapping the button
  final VoidCallback onPressed;
  
  /// Widget to display in button
  final Widget child;

  /// Diameter of the button
  final double size;

  const CircleButton({super.key, this.size = 48, required this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.all(0),
          minimumSize: Size(size, size),
        ),
        onPressed: onPressed,
        child: child,
      );
  }
}