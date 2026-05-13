import 'package:flutter/material.dart';

/// Widget wrapper for adding reload feature triggered by swiping down
class ResponsivePage extends StatelessWidget {
  /// Content widget to be displayed
  final Widget child;
  
  /// Callback triggered by the swipe-down gesture
  final Future<void> Function() onRefresh;

  const ResponsivePage({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      // RefreshIndicator serve as visual feedback that reload is happening
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Child is wrapped in SingleChildScrollView so it cound be non-scrollable widget
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                // Expanding the area for child
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                // Forces child to fill provided space
                child: IntrinsicHeight(
                  child: SizedBox.expand(
                    child: child
                  )
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
