import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/features/offer/data/offer_model.dart';
import 'package:tipsy/features/offer/data/offer_service.dart';
import 'dart:async';
import 'package:tipsy/features/venue/data/venue_notifier.dart';


/// Provider for the [OfferSeeder] instance
final offerSeederProvider = NotifierProvider<OfferSeeder, Offer>(OfferSeeder.new);

/// State notifier for seeding offer for [OfferNotifier]
class OfferSeeder extends Notifier<Offer> {
  @override
  Offer build() => Offer.placeholder();

  void set(Offer offer) => state = offer;
}

/// Provider for the [OfferNotifier] instance
/// It uses [autoDispose] to free state from memory when is no longer used.
final offerNotifierProvider =
    NotifierProvider.autoDispose.family<OfferNotifier, Offer, int>(OfferNotifier.new);

/// State notifier that manages state of single [Offer]
/// specified by the [id]
class OfferNotifier extends Notifier<Offer> {
  final int id;

  OfferNotifier(this.id);

  @override
  Offer build() {
    return ref.read(offerSeederProvider);
  }

  // Handles activation of the offer
  Future<void> useOffer() async {
    try {
      final response = await ref.read(offerServiceProvider).useOffer(state.offerId);
      DateTime usedAt = DateTime.parse(response["used_at"]);
      state = state.copyWith(usedAt: usedAt);
      ref.read(venueNotifierProvider(state.venueId).notifier).updateOffer(state);
    }
    catch (e) {
      debugPrint(e.toString());
    }
  }
}
