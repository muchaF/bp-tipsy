import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pay/pay.dart';
import 'package:tipsy/app.dart';
import 'package:tipsy/features/profile/data/payment_config_notifier.dart';

/// Widget displays [GooglePayButton] or [ApplePayButton] based on platform
/// Fetches billing informations from the server
class PaymentButton extends ConsumerWidget {
  final Function(dynamic) onGooglePayResult;
  final Function(dynamic) onApplePayResult;

  const PaymentButton({super.key, required this.onApplePayResult, required this.onGooglePayResult});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// Current state of notifier for pay config.
    final payConfig = ref.watch(paymentConfigNotifierProvider);

    return payConfig.when(
      skipLoadingOnRefresh: false,
      data: (data) {
        if (data == null) {
            return const Center(child: Text("Platbu právě nelze provést"));
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // For Android devices 
              if (Platform.isAndroid)
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeNotifier,
                  builder: (context, currentTheme, _) {
                    return GooglePayButton(
                      // Using currentTheme as key to enforce rerender on theme change
                      key: ValueKey(currentTheme),
                      theme: currentTheme == ThemeMode.light 
                          ? GooglePayButtonTheme.light 
                          : GooglePayButtonTheme.dark,
                      paymentConfiguration: data.googleConfig,
                      paymentItems: [data.paymentItem],
                      onPaymentResult: onGooglePayResult,
                      // Animated loading indocator
                      loadingIndicator: const Center(child: CircularProgressIndicator()),
                    );
                  },
                ),

              // For iOS devices
              if (Platform.isIOS)
                ApplePayButton(
                  key: const ValueKey("apple_pay_button"),
                  paymentConfiguration: data.appleConfig,
                  paymentItems: [data.paymentItem],
                  onPaymentResult: onApplePayResult,
                  loadingIndicator: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
      },
      error: (err, stack) => Center(child: Text("Nepovedlo se načíst platební údaje")),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}


