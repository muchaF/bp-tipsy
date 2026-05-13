import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/core/base_api_service.dart';
import 'package:tipsy/core/clock_service.dart';
import 'package:tipsy/core/global_notice_notifier.dart';
import 'package:tipsy/features/map/data/map_notifier.dart';
import 'package:tipsy/features/offer/data/offer_model.dart';
import 'package:tipsy/features/profile/data/profile_notifier.dart';
import 'package:tipsy/features/venue/data/venue_service.dart';
import '../data/venue_model.dart';
import 'dart:async';


/// Provider for the [VenueNotifier] instance
/// It uses [autoDispose] to free state from memory when is no longer used.
final venueNotifierProvider = AsyncNotifierProvider.autoDispose.family<VenueNotifier, Venue?, int>(
  VenueNotifier.new
);

/// State notifier that manages asynchronous state of single [Venue]
/// specified by the [id]
class VenueNotifier extends AsyncNotifier<Venue?> {
  final int id;
  VenueNotifier(this.id);

  @override
  FutureOr<Venue?> build() async {
    return await _getVenueById();
  }

  // Method for triggering reload of other notifiers to sync UI.
  void onChangeNotify() {
    ref.read(mapStateNotifierProvider.notifier).refetchVenues();
    ref.read(profileNotifierProvider.notifier).fetchFavouriteVenues();
  }

  // Reloads the venue data and updates the state.
  Future<void> reload() async {
    state = await AsyncValue.guard(() => _getVenueById());
    onChangeNotify();
  }

  // Internal helper method for fetching venue data and synchronizing time.
  Future<Venue?> _getVenueById() async {    
    try {
      final result = await ref.read(venueServiceProvider).getVenueById(id);
      // Parse server time from response and update localtime offset
      DateTime parsedDatetime = DateTime.parse(result["server_time"]);
      ClockService().updateOffset(parsedDatetime);

      return Venue.fromJson(result["venue"]);
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  // Updates offer in state
  void updateOffer(Offer offer) {
    if (state.value != null) {
      state = AsyncData(state.value!.copyWith(offer: offer));
      onChangeNotify();
    }
  }

  // Toggle the favourite status on the server and update local state
  Future<void> toggleFavourite() async {    
    try {
      // send request to update favourite status
      final response = await ref.read(venueServiceProvider).toggleFavourite(id);
      final bool isFavourite = response['added_to_favourite'];
      // updates local status if server confirmed changes
      if (state.value != null) {
        state = AsyncData(state.value!.copyWith(isFavourite: isFavourite));
        onChangeNotify();
      }
    } on ApiException catch (e) {
      // if user is not logged in (adding to favourite requires valid token)
      if (e.statusCode == 401) {
        // sets new notification request informing user about login requirments 
        ref.read(globalNoticeProvider.notifier).show("Přidání do oblíbených vyžaduje uživatelský účet");
      }
      debugPrint(e.toString());
    } catch (e) {
      debugPrint(e.toString());
    }
  }

}