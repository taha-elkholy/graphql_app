import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final String? loadMoreError;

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
    final current = state.value;
    if (current == null || !current.hasNextPage || current.isLoadingMore) {
      return;
    }

    state = AsyncData(
      CharactersState(
        characters: current.characters,
        page: current.page,
        hasNextPage: current.hasNextPage,
        isLoadingMore: true,
      ),
    );

    final repository = ref.read(charactersRepositoryProvider);
    final result = await repository.getCharacters(page: current.page + 1);
    // The switch may have flipped while waiting: build() has already started
    // over from page 1 on the other source, so this page must not be added.
    if (repository != ref.read(charactersRepositoryProvider)) return;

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
          loadMoreError: failure.message,
        ),
      ),
    );
  }
}
