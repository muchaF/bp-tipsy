import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pay/pay.dart';
import 'package:tipsy/features/profile/data/payment_config_service.dart';

/// Provider for the [PayConfigNotifier] instance
/// It uses [autoDispose] to free state from memory when is no longer used.
final paymentConfigNotifierProvider = AsyncNotifierProvider.autoDispose<PayConfigNotifier, PayConfig?>(PayConfigNotifier.new);

/// State for [PayConfigNotifier]
class PayConfig {
  // Billing config
  final PaymentConfiguration googleConfig;
  final PaymentConfiguration appleConfig;

  // Item of payment
  final PaymentItem paymentItem;

  PayConfig({required this.googleConfig, required this.appleConfig, required this.paymentItem});

  /// Creates instance of [PayConfig] from json API responses
  factory PayConfig.fromJson(Map<String, dynamic> json) {
    PaymentItem payItem = PaymentItem(
      label: json["payment_item"]["label"],
      amount: json["payment_item"]["amount"].toString(),
      status: PaymentItemStatus.final_price,
    );
    return PayConfig(
      googleConfig: PaymentConfiguration.fromJsonString(json["google"]),
      appleConfig: PaymentConfiguration.fromJsonString(json["apple"]),
      paymentItem: payItem
    );
  }
}

/// State notifier that manages asynchronous state of [PayConfig]
class PayConfigNotifier extends AsyncNotifier<PayConfig?> {
  @override
  FutureOr<PayConfig?> build() async {
    return await _getConfig();
  }

  /// Internal helper method for handling config requests
  Future<PayConfig?> _getConfig() async {
    try {
      final response = await ref.read(paymentConfigServiceProvider).getConfig();
      return PayConfig.fromJson(response);
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }
}