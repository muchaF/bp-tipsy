import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/core/global_notice_notifier.dart';

/// Wrapper for widget to add capability to display notice message
/// Content is specified by provided [child]
class GlobalNoticeHandler extends ConsumerWidget {
  final Widget child;
  const GlobalNoticeHandler({required this.child, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listens to new notices
    ref.listen<UiNotice?>(globalNoticeProvider, (prev, next) {
      if (next != null) {
        // Notice duration
        const duration = Duration(seconds: 3);
        final messenger = snackbarKey.currentState;
        messenger?.showSnackBar(
          // Notice is displayed using snackbar over the bottom part of the child widget
          SnackBar(
            duration: duration,
            // Style
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            behavior: SnackBarBehavior.floating,
            padding: EdgeInsets.zero,
            margin: EdgeInsets.all(10),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(24)),
            ),
            content: GestureDetector(
              onTap: messenger.hideCurrentSnackBar,
              child: SizedBox(
                height: 50,
                child: Column(
                  children: [
                    // Notice message
                    Expanded(
                      child: Center(
                        child: Text(
                          next.message,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ),
                    // Progress bar at the bottom edge indicating the 
                    // remaining duration before notice disappears
                    TweenAnimationBuilder<double>(
                      duration: duration,
                      tween: Tween<double>(begin: 1.0, end: 0.0),
                      builder: (context, value, child) {
                        return LinearProgressIndicator(
                          value: value,
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                          minHeight: 4,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        // After `duration` notice is cleared
        Future.microtask(() => ref.read(globalNoticeProvider.notifier).clear());
      }
    });
    return child;
  }
}
