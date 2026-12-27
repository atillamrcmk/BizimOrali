import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/storage/local_store.dart';
import '../../business/domain/business.dart';
import '../../settings/preferences.dart';
import '../domain/search_filters.dart';

class SearchState {
  const SearchState({required this.filters, required this.results, this.nextCursor, this.isLoadingMore = false});
  final SearchFilters filters;
  final AsyncValue<List<BusinessSummary>> results;
  final String? nextCursor;
  final bool isLoadingMore;

  SearchState copyWith({SearchFilters? filters, AsyncValue<List<BusinessSummary>>? results, bool? isLoadingMore}) =>
      SearchState(
        filters: filters ?? this.filters,
        results: results ?? this.results,
        nextCursor: nextCursor,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );
}

/// Yazarken 350 ms bekler; geç gelen eski cevaplar sıra numarasıyla elenir.
class BusinessSearchController extends Notifier<SearchState> {
  BusinessSearchController(this.initial);
  final SearchFilters initial;
  Timer? _debounce;
  int _request = 0;
  static const debounce = Duration(milliseconds: 350);

  @override
  SearchState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(refresh);
    return SearchState(filters: initial, results: const AsyncLoading());
  }

  void setText(String text) {
    if (text == state.filters.text) return;
    state = state.copyWith(
      filters: state.filters.copyWith(text: text),
      results: const AsyncLoading(),
    );
    _request++; // yoldaki cevap artık geçersiz
    _debounce?.cancel();
    _debounce = Timer(debounce, refresh);
  }

  void setFilters(SearchFilters filters) {
    _debounce?.cancel();
    state = state.copyWith(filters: filters, results: const AsyncLoading());
    refresh();
  }

  BusinessQuery _query() => state.filters.toQuery(
    origin: ref.read(currentLocationProvider),
    preferredHometownCityId: ref.read(preferencesProvider).hometown?.cityId,
  );

  Future<void> refresh() async {
    if (!ref.mounted) return;
    final request = ++_request;
    SearchState next;
    try {
      final page = await ref.read(businessRepositoryProvider).search(_query());
      next = SearchState(filters: initial, results: AsyncData(page.items), nextCursor: page.nextCursor);
    } catch (e, s) {
      next = SearchState(filters: initial, results: AsyncError(e, s));
    }
    if (!ref.mounted || request != _request) return;
    state = SearchState(filters: state.filters, results: next.results, nextCursor: next.nextCursor);
  }

  Future<void> loadMore() async {
    final items = state.results.value;
    if (state.isLoadingMore || state.nextCursor == null || items == null) return;
    final request = _request;
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await ref.read(businessRepositoryProvider).search(_query(), cursor: state.nextCursor);
      if (!ref.mounted || request != _request) return;
      state = SearchState(
        filters: state.filters,
        results: AsyncData([...items, ...page.items]),
        nextCursor: page.nextCursor,
      );
    } catch (_) {
      // Liste korunur; kullanıcı kaydırınca yeniden denenir.
      if (ref.mounted && request == _request) state = state.copyWith(isLoadingMore: false);
    }
  }
}

final searchControllerProvider = NotifierProvider.autoDispose
    .family<BusinessSearchController, SearchState, SearchFilters>(BusinessSearchController.new);

class RecentSearches extends Notifier<List<String>> {
  static const _key = '${LocalStore.userPrefix}recent_searches';

  @override
  List<String> build() => switch (ref.watch(localStoreProvider).getJson(_key)) {
    final List<dynamic> l => l.cast<String>(),
    _ => const [],
  };

  void add(String text) {
    final value = text.trim();
    if (value.length < 2) return;
    state = [value, ...state.where((s) => s != value)].take(8).toList();
    ref.read(localStoreProvider).setJson(_key, state);
  }

  void clear() {
    state = const [];
    ref.read(localStoreProvider).remove(_key);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);
