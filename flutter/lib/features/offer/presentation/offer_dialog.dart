import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/core/clock_service.dart';
import 'package:tipsy/features/offer/data/offer_model.dart';
import 'package:tipsy/features/offer/data/offer_notifier.dart';
import 'package:intl/intl.dart';

/// Dialog for activating and presenting [Offer] specified by [offerId]
class OfferDialog extends ConsumerWidget {
  final int offerId;

  const OfferDialog({super.key, required this.offerId});

  /// Action for activating the offer
  void useAction(WidgetRef ref) {
    ref.read(offerNotifierProvider(offerId).notifier).useOffer();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Current state of notifier for this offer
    final offer = ref.watch(offerNotifierProvider(offerId));
    
    // Activation button config
    Color buttonColor = offer.usable ? Theme.of(context).colorScheme.primary : Colors.grey[600]!;
    bool buttonDisabled = offer.usable ? false : true;

    // Content of activation button
    Widget buttonChildWidget = buttonChild(context, offer);

    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Dialog title
              Expanded(child: Text("Poukaz", style: Theme.of(context).textTheme.displayMedium)),
              // Close button
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close),
              ),
            ],
          ),
          // Name of the offer
          Text("Název:", style: Theme.of(context).textTheme.bodyLarge),
          Text(offer.name, style: Theme.of(context).textTheme.displayLarge),
          SizedBox(height: 10),

          // Name of the venue
          Text("Podnik:", style: Theme.of(context).textTheme.bodyLarge),
          Text(offer.venueName, style: Theme.of(context).textTheme.displayLarge),
          SizedBox(height: 10),

          // Valid until date
          Text("Platné do:", style: Theme.of(context).textTheme.bodyLarge),
          Text(DateFormat('d. M. HH:mm').format(offer.validUntil), style: Theme.of(context).textTheme.bodyLarge),
          SizedBox(height: 10),

          // Description of the offer
          Text("Popis:", style: Theme.of(context).textTheme.bodyLarge),
          Text(offer.description),

          SizedBox(height: 20),
          // If offer is not activated yet
          if (offer.usedAt == null)
            Center(child: _HoldingButton(
              disabled: buttonDisabled,
              color: buttonColor,
              child: buttonChildWidget,
              onAction: () => useAction(ref)
            ))
          else
            Center(child: _UsedAtTimer(usedAt: offer.usedAt!)),
        ],
      ),
    );
  }

  // Helper widget with content of activation button
  Widget buttonChild(BuildContext context, Offer offer) {
    // Default values
    String mainText = "NEDOSTUPNÝ";
    String? noteText;
    // If offer could be activated
    if (offer.usable && offer.usedAt == null) {
      mainText = "K DISPOZICI";
      noteText = "Aktivovat podržením";
    }
    // If user does not have required premium
    else if (offer.usable == false && offer.premiumOnly) {
      mainText = "NEDOSTUPNÝ";
      noteText = "Pouze pro premium uživatele";
    }
    // User is not logged in
    else if (offer.usable == false) {
      mainText = "NEDOSTUPNÝ";
      noteText = "Pouze pro přihlášené uživatele";
    }

    // Displaying the values
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(mainText, style: Theme.of(context).textTheme.displayMedium!.copyWith(color: Color(0xffEDE0D4))),
        if (noteText != null)
          Text(noteText, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Color(0xffEDE0D4))),
      ],
    );
  }
}


/// Widget with live timer (HH:mm:ss) showing time passed 
/// since provided [usedAt] timestamp
class _UsedAtTimer extends StatelessWidget {
  final DateTime usedAt;
  const _UsedAtTimer({required this.usedAt});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      // Periodic updates each second
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final duration = ClockService().now.difference(usedAt);
        final hours = duration.inHours.toString().padLeft(2, '0');
        final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
        final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

        return Container(
          height: 80,
          width: 300,
          // Green background to signalize that offer is activated
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.green
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              // Timer text
              children: [
                Text(
                  "Použito před:",
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Colors.white),
                ),
                Text(
                  "$hours:$minutes:$seconds",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Widget for button requiring long press for activation
class _HoldingButton extends StatefulWidget {
  // Callback method triggered on long press
  final Function() onAction;

  // Content of the button
  final Widget child;

  // Button properties
  final Color color;
  final bool disabled;

  const _HoldingButton({required this.onAction, required this.color, required this.child, required this.disabled});

  @override
  _HoldingButtonState createState() => _HoldingButtonState();
}

class _HoldingButtonState extends State<_HoldingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Animation controller for showing progress
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
      reverseDuration: Duration(milliseconds: 300)
    );

    // Listener waiting for completion of long press
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAction();
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    // Manually free controller from the memory
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Action binds for gestures
      onTapDown: (_) => widget.disabled ? null : _controller.forward(),
      onTapCancel: () => _controller.reverse(),
      onTapUp: (_) => _controller.reverse(),

      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 80,
              width: 300,
              decoration: BoxDecoration(color: Colors.grey[700]),
              child: Stack(
                children: [
                  Container(
                    // Width of color indicator grows by value of 
                    // `AnimationController` 
                    width: 300 * _controller.value, 
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Center(
                    child: widget.child
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
