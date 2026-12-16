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
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<CharacterEntity> characters;
  final int page;
  final bool hasNextPage;
  final bool isLoadingMore;
  final AppFailure? loadMoreError;

  bool get isEmpty => characters.isEmpty;

  @override
  List<Object?> get props => [
    characters,
    page,
    hasNextPage,
    isLoadingMore,
    loadMoreError,
  ];
}

class CharactersNotifier extends AsyncNotifier<CharactersState> {
  @override
  Future<CharactersState> build() async {
    final result = await ref
        .watch(charactersRepositoryProvider)
        .getCharacters(page: 1);
    return result.fold(
      onSuccess: (page) => CharactersState(
        characters: page.characters,
        page: 1,
        hasNextPage: page.hasNextPage,
      ),
      onError: (failure) => throw failure,
    );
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
        isLoadingMore: true,
      ),
    );
    state = loadingMore;

    final result = await ref
        .read(charactersRepositoryProvider)
        .getCharacters(page: current.page + 1);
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
        ),
        onError: (failure) => CharactersState(
          characters: current.characters,
          page: current.page,
          hasNextPage: current.hasNextPage,
          loadMoreError: failure,
        ),
      ),
    );
  }
}
