import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tipsy/core/base_api_service.dart';
import 'package:tipsy/core/global_notice_notifier.dart';
import 'package:tipsy/core/secure_storage_service.dart';
import 'package:tipsy/features/events/data/event_notifier.dart';
import 'package:tipsy/features/map/data/map_notifier.dart';
import 'package:tipsy/features/profile/data/user_model.dart';
import 'package:tipsy/features/venue/data/venue_model.dart';
import 'profile_service.dart';
import 'dart:async';

/// Provider for the [ProfileNotifier] instance
/// It uses [autoDispose] to free state from memory when is no longer used.
final profileNotifierProvider =
    AsyncNotifierProvider.autoDispose<ProfileNotifier, ProfileState>(
      ProfileNotifier.new,
    );

/// State for [ProfileNotifier] combining [User] model and users
/// favourite [Venue]
class ProfileState {
  final User? user;
  final List<Venue> favouriteVenueList;

  ProfileState({this.user, this.favouriteVenueList = const []});

  /// Returns a modified copy of this state.
  ProfileState copyWith({User? user, List<Venue>? favouriteVenueList}) {
    return ProfileState(
      user: user ?? this.user,
      favouriteVenueList: favouriteVenueList ?? this.favouriteVenueList,
    );
  }
}

/// State notifier that manages asynchronous state of user profile
class ProfileNotifier extends AsyncNotifier<ProfileState> {
  @override
  FutureOr<ProfileState> build() async {
    return await _checkAuthStatus();
  }

  /// Internal helper method verifing if user is logged in
  Future<ProfileState> _checkAuthStatus() async {
    final token = await SecureStorageService.getToken();
    // If authorization token is not set
    if (token == null) {
      _invalidateProviders();
      return ProfileState();
    }

    // Check if token is still active
    try {
      final response = await ref.read(profileServiceProvider).getUser();
      return ProfileState(user: User.fromJson(response));
    } catch (e) {
      _invalidateProviders();
      // Remove invalid token
      SecureStorageService.deleteToken();
      return ProfileState();
    }
  }

  /// Invalidates venues on map and events
  void _invalidateProviders() {
    ref.invalidate(eventNotifierProvider);
    ref.read(mapStateNotifierProvider.notifier).refetchVenues();
  }

  /// Reloads the profile data and updates the state.
  Future<void> reload() async {
    state = await AsyncValue.guard(() => _checkAuthStatus());
    fetchFavouriteVenues();
  }

  /// Handles logging out and updates state
  Future<void> logout() async {
    state = const AsyncLoading();

    // Deletion of token and update of account dependent data
    await SecureStorageService.deleteToken();
    _invalidateProviders();

    state = AsyncData(ProfileState());
  }

  /// Handles logging in with provided [email] and [password]
  Future<void> login(String email, String password) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      try {
        final response = await ref
            .read(profileServiceProvider)
            .login(email, password);
        // Saves access token to secure storage
        SecureStorageService.setToken(
          "${response["token_type"]} ${response["access_token"]}",
        );
        _invalidateProviders();
        return ProfileState(user: User.fromJson(response["user"]));
      } on ApiException catch (e) {
        // Notify user about error like invalid credentials etc.
        ref.read(globalNoticeProvider.notifier).show(e.message);
        return ProfileState();
      } catch (e) {
        // General error
        debugPrint(e.toString());
        ref
            .read(globalNoticeProvider.notifier)
            .show("Zkuste to prosím později");
        return ProfileState();
      }
    });
  }

  /// Handles registration of new account with provided [email] and [password]
  Future<void> registration(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        final response = await ref
            .read(profileServiceProvider)
            .registration(email, password);
        SecureStorageService.setToken(
          "${response["token_type"]} ${response["access_token"]}",
        );
        _invalidateProviders();
        return ProfileState(user: User.fromJson(response["user"]));
      } on ApiException catch (e) {
        // Notify user about error like meail being already used.
        ref.read(globalNoticeProvider.notifier).show(e.message);
        return ProfileState();
      } catch (e) {
        // General error
        debugPrint(e.toString());
        ref
            .read(globalNoticeProvider.notifier)
            .show("Zkuste to prosím později");
        return ProfileState();
      }
    });
  }

  /// Fetches users favourite venues and updates state
  Future<void> fetchFavouriteVenues() async {
    // If user data are not ready yet, skip this fetch
    if (state.value == null) {
      return;
    }
    try {
      final response = await ref
          .read(profileServiceProvider)
          .getFavouriteVenues();
      List<Venue> favouriteVenues = (response["venues"] as List)
          .map((venue) => Venue.fromJson(venue))
          .toList();
      state = AsyncData(
        state.value!.copyWith(favouriteVenueList: favouriteVenues),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  /// Handles account upgrade to premium with provided [paymentResult]
  Future<void> premiumPayment(dynamic paymentResult) async {
    try {
      final response = await ref
          .read(profileServiceProvider)
          .premiumPayment(paymentResult);

      // Calculate how many days of premium left fot the user
      DateTime? premiumUntil = response["premium_until"] != null
          ? DateTime.parse(response["premium_until"])
          : null;
      bool hasPremium = response["has_premium"];

      // Updates state if data are ready
      if (state.value != null && state.value!.user != null) {
        state = AsyncData(
          state.value!.copyWith(
            user: state.value!.user!.copyWith(
              premiumUntil: premiumUntil,
              hasPremium: hasPremium,
            ),
          ),
        );
      }
      _invalidateProviders();
    } catch (e) {
      return;
    }
  }

  /// Handles email changes with provided [email] and [password] 
  Future<void> changeEmail(String email, String password) async {
    try {
      final _ = await ref
          .read(profileServiceProvider)
          .changeEmail(email, password);
      ref.read(globalNoticeProvider.notifier).show("Změna byla uspěšná");
      state = AsyncData(
        state.value!.copyWith(user: state.value!.user!.copyWith(email: email)),
      );
    } on ApiException catch (e) {
      // Notify user about error like invalid credentials
      ref.read(globalNoticeProvider.notifier).show(e.message);
    } catch (e) {
      // General error notification
      debugPrint(e.toString());
      ref.read(globalNoticeProvider.notifier).show("Zkuste to prosím později");
    }
  }

  /// Handles changes from old password to the [newPassword] using provided [password]
  Future<void> changePassword(String newPassword, String password) async {
    try {
      final _ = await ref
          .read(profileServiceProvider)
          .changePassword(newPassword, password);
      ref.read(globalNoticeProvider.notifier).show("Změna byla uspěšná");
    } on ApiException catch (e) {
      // Notify user about error like invalid credentials
      ref.read(globalNoticeProvider.notifier).show(e.message);
    } catch (e) {
      // General error notification
      debugPrint(e.toString());
      ref.read(globalNoticeProvider.notifier).show("Zkuste to prosím později");    }
  }

  /// Requests new password to be sent on provided [email]
  Future<void> passwordReset(String email) async {
    try {
      final _ = await ref.read(profileServiceProvider).resetPassword(email);
      ref
          .read(globalNoticeProvider.notifier)
          .show("Nové heslo najdete v emailové schránce");
    } on ApiException catch (e) {
      // Notify user about error like account with such emial does not exists.
      ref.read(globalNoticeProvider.notifier).show(e.message);
  } catch (e) {
      // General error notification
      debugPrint(e.toString());
      ref.read(globalNoticeProvider.notifier).show("Zkuste to prosím později");    }
  }
}
