import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for the [GlobalNoticeNotifier] instance
final globalNoticeProvider = NotifierProvider<GlobalNoticeNotifier, UiNotice?>(
  GlobalNoticeNotifier.new,
);

final snackbarKey = GlobalKey<ScaffoldMessengerState>();

/// State for [GlobalNoticeNotifier]
class UiNotice {
  final String message;
  final bool isError;
  UiNotice(this.message, {this.isError = false});
}

/// State notifier that manages state of [UiNotice]
class GlobalNoticeNotifier extends Notifier<UiNotice?> {
  @override
  UiNotice? build() => null;

  /// Request new notice with provided [message]
  void show(String message, {bool isError = false}) {
    state = UiNotice(message, isError: isError);
  }

  /// Clears notice
  void clear() {
    state = null;
  }
}