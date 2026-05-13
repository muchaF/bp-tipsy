import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/core/base_api_service.dart';
import 'package:tipsy/core/global_notice_notifier.dart';
import 'package:tipsy/features/events/data/event_model.dart';
import 'package:tipsy/features/events/data/event_service.dart';
import 'dart:async';

/// State for [EventNotifier]
class EventListing {
  final Map<int, Event> eventMap;

  EventListing({this.eventMap = const {}});

  /// Returns a modified copy of this event listing.
  EventListing copyWith({Map<int, Event>? eventMap}) =>
      EventListing(eventMap: eventMap ?? this.eventMap);
}

/// Provider for the [EventNotifier] instance
final eventNotifierProvider =
    AsyncNotifierProvider<EventNotifier, EventListing>(EventNotifier.new);

/// State notifier that manages asynchronous state of single [Venue]
class EventNotifier extends AsyncNotifier<EventListing> {
  @override
  FutureOr<EventListing> build() async {
    return await _fetchEvents();
  }

  // Reloads the event listing data and updates the state.
  Future<void> reload() async {
    state = await AsyncValue.guard(() => _fetchEvents());
  }

  // Internal helper method for fetching events
  Future<EventListing> _fetchEvents() async {
    try {
      final response = await ref.read(eventServiceProvider).getEvents();
      // Update listing
      Map<int, Event> fetchedEvents = {
        for (var event in response["events"]) event["id"]: Event.fromJson(event),
      };
      return EventListing(eventMap: fetchedEvents);
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  // Toggle the favourite status on the server and update local state
  Future<void> toggleFavourite(int eventId) async {
    try {
      final response = await ref.read(eventServiceProvider).toggleFavourite(eventId);
      if (state.value == null) {return;}
      if (state.value!.eventMap.containsKey(eventId)) {
        // updates local status if server confirmed changes
        bool isFavourite = response["added_to_favourite"];
        int favouriteCount = response["new_favourite_count"];

        Map<int, Event> events = state.value!.eventMap;
        events[eventId] = events[eventId]!.copyWith(isFavourite: isFavourite, favouriteCount: favouriteCount);
        state = AsyncData(state.value!.copyWith(eventMap: events));
      }
    } on ApiException catch (e) {
      // if user is not logged in (adding to favourite requires valid token)
      if (e.statusCode == 401) {
        // sets new notification request informing user about login requirments 
        ref.read(globalNoticeProvider.notifier).show("Přidání do oblíbených vyžaduje uživatelský účet");
      }
    } catch (e) {
      debugPrint(e.toString());
      return;
    }
  }
}
