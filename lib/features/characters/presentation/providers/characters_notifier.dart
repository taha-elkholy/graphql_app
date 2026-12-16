import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/core/error/app_failure.dart';
import 'package:graphql_app/features/characters/characters_providers.dart';
import 'package:graphql_app/features/characters/domain/entities/character_entity.dart';

final charactersProvider =
    AsyncNotifierProvider<CharactersNotifier, CharactersState>(
      CharactersNotifier.new,
    );

class CharactersState extends Equatable {
  const CharactersState({
    required this.characters,
    required this.page,
    required this.hasNextPage,
    required this.forceRefresh,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<CharacterEntity> characters;
  final int page;
  final bool hasNextPage;

  /// True when the list came from a pull to refresh, so its next pages skip
  /// the cache too and the list never mixes fresh and cached pages.
  final bool forceRefresh;
  final bool isLoadingMore;
  final AppFailure? loadMoreError;

  bool get isEmpty => characters.isEmpty;

  @override
  List<Object?> get props => [
    characters,
    page,
    hasNextPage,
    forceRefresh,
    isLoadingMore,
    loadMoreError,
  ];
}

class CharactersNotifier extends AsyncNotifier<CharactersState> {
  // Riverpod 3 keeps the notifier across rebuilds, so the flag refresh sets
  // is still here when the rebuild runs.
  bool _forceRefresh = false;

  @override
  Future<CharactersState> build() async {
    final forceRefresh = _forceRefresh;
    _forceRefresh = false;

    final result = await ref
        .watch(charactersRepositoryProvider)
        .getCharacters(page: 1, forceRefresh: forceRefresh);
    return result.fold(
      onSuccess: (page) => CharactersState(
        characters: page.characters,
        page: 1,
        hasNextPage: page.hasNextPage,
        forceRefresh: forceRefresh,
      ),
      onError: (failure) => throw failure,
    );
  }

  Future<CharactersState> refresh() {
    _forceRefresh = true;
    ref.invalidateSelf();
    return future;
  }

  Future<void> loadNextPage() async {
    // Setting the state during a refresh would cancel it, so a refresh wins.
    final current = state.value;
    if (state.isLoading ||
        current == null ||
        !current.hasNextPage ||
        current.isLoadingMore) {
      return;
    }

    final loadingMore = AsyncData(
      CharactersState(
        characters: current.characters,
        page: current.page,
        hasNextPage: current.hasNextPage,
        forceRefresh: current.forceRefresh,
        isLoadingMore: true,
      ),
    );
    state = loadingMore;

    final result = await ref
        .read(charactersRepositoryProvider)
        .getCharacters(
          page: current.page + 1,
          forceRefresh: current.forceRefresh,
        );
    // A refresh or a flip of the switch replaces the state while waiting, and
    // a refresh keeps it AsyncData with isLoading true. Any replacement means
    // the list restarted, so this page belongs to the old list.
    if (!identical(state, loadingMore)) return;

    state = AsyncData(
      result.fold(
        onSuccess: (page) => CharactersState(
          characters: [...current.characters, ...page.characters],
          page: current.page + 1,
          hasNextPage: page.hasNextPage,
          forceRefresh: current.forceRefresh,
        ),
        onError: (failure) => CharactersState(
          characters: current.characters,
          page: current.page,
          hasNextPage: current.hasNextPage,
          forceRefresh: current.forceRefresh,
          loadMoreError: failure,
        ),
      ),
    );
  }
}
