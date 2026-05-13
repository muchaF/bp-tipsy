import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:tipsy/features/map/data/map_notifier.dart';
import 'package:tipsy/features/map/data/map_service.dart';

// State for [MapSearchBarNotifier]
class MapSearchBarState {
  final String? query;
  final List<(String, LatLng)> suggestionList;

  MapSearchBarState({this.query, this.suggestionList = const []});
}

/// Provider for the [MapSearchBarNotifier] instance
final mapSearchBarNotifierProvider =
    NotifierProvider<MapSearchBarNotifier, MapSearchBarState>(
      MapSearchBarNotifier.new,
    );

/// State notifier that manages state of single [MapSearchBarState]
class MapSearchBarNotifier extends Notifier<MapSearchBarState> {
  @override
  MapSearchBarState build() {
    return MapSearchBarState();
  }

  /// Requests suggestions based on provided [querry]
  Future<void> requestSuggestions(String query) async {
    List<(String, LatLng)> suggestins = await ref
        .read(mapServiceProvider)
        .nominationFetch(query, 3);

    // if query dindt changed while waiting for suggestions
    if (state.query == query) {
      // update state with new suggestions
      state = MapSearchBarState(query: query, suggestionList: suggestins);
    }
  }

  /// Change state with new querry value provided in [query]
  void changeQuery(String query) {
    state = MapSearchBarState(query: query);
  }
}

/// Widget for search bar for the map
class MapSearchBar extends ConsumerStatefulWidget {
  const MapSearchBar({super.key});

  @override
  ConsumerState<MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends ConsumerState<MapSearchBar> {
  static const double barHeight = 52.0;
  static const double suggestionHeight = 42.0;

  // input field controller and focus node
  late final TextEditingController _inputController;
  final FocusNode _focusNode = FocusNode();

  // debounce timer
  Timer? _sugggestionTimer;

  @override
  void initState() {
    super.initState();
    // initate input field with last query set in state
    _inputController = TextEditingController(
      text: ref.read(mapSearchBarNotifierProvider).query,
    );
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    // Manually free input field controller and focus node from memory
    _focusNode.dispose();
    _inputController.dispose();
    super.dispose();
  }

  // Performs search action
  void _searchAction() {
    // Close keyboard
    FocusScope.of(context).unfocus();
    ref
        .read(mapStateNotifierProvider.notifier)
        .searchAction(_inputController.text);
  }

  // Querry change handler
  void _onQueryChange(String query) {
    // Update query in search bar state
    ref.read(mapSearchBarNotifierProvider.notifier).changeQuery(query);

    // cancel current debounce timer
    if (_sugggestionTimer?.isActive ?? false) {
      _sugggestionTimer!.cancel();
    }
    // set new debounce timer
    _sugggestionTimer = Timer(const Duration(milliseconds: 300), () {
      // checks if widget is still visible
      if (!mounted || _focusNode.hasFocus == false) return;

      // requests new suggestions
      ref.read(mapSearchBarNotifierProvider.notifier).requestSuggestions(query);
    });
  }

  // On click action for search suggestion
  void _suggetsionOnClick(LatLng location) {
    FocusScope.of(context).unfocus();
    ref.read(mapStateNotifierProvider.notifier).setMapMoveRequest(location);
  }

  @override
  Widget build(BuildContext context) {
    // Current suggestions
    final suggestionList = ref.watch(
      mapSearchBarNotifierProvider.select((s) => s.suggestionList),
    );

    return Container(
      padding: const EdgeInsets.only(left: 25, right: 0),
      height:
          barHeight +
          (_focusNode.hasFocus ? suggestionHeight * suggestionList.length : 0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.all(Radius.circular(26)),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center, // center vertically
            children: [
              // Search input field
              Expanded(
                child: TextField(
                  controller: _inputController,
                  style: TextStyle(fontSize: 18), // set text size
                  decoration: InputDecoration(
                    hintText: 'Najít na mapě...',
                    border: InputBorder.none,
                  ),
                  focusNode: _focusNode,
                  onChanged: _onQueryChange,
                  onSubmitted: (String _) => _searchAction(),
                ),
              ),
              // Search button
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: CircleBorder(),
                  minimumSize: Size(52, 52),
                ),
                onPressed: _searchAction,
                child: SvgPicture.asset(
                  'assets/icons/search.svg',
                  width: 30,
                  height: 30,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onSurface,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ],
          ),
          // If input field has focus
          if (_focusNode.hasFocus)
            // Displays each suggestion for current querry
            ...suggestionList.map(
              (e) => TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey,
                  padding: EdgeInsets.only(right: 15),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => _suggetsionOnClick(e.$2),
                child: Text(
                  e.$1,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight(400),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
