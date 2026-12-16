import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/features/characters/characters_providers.dart';
import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';

final characterDetailsProvider = AsyncNotifierProvider.autoDispose
    .family<CharacterDetailsNotifier, CharacterDetailsEntity, int>(
      CharacterDetailsNotifier.new,
    );

class CharacterDetailsNotifier extends AsyncNotifier<CharacterDetailsEntity> {
  CharacterDetailsNotifier(this.characterId);

  final int characterId;

  // Riverpod 3 keeps the notifier across rebuilds, so the flag refresh sets
  // is still here when the rebuild runs.
  bool _forceRefresh = false;

  @override
  Future<CharacterDetailsEntity> build() async {
    final forceRefresh = _forceRefresh;
    _forceRefresh = false;

    final result = await ref
        .watch(charactersRepositoryProvider)
        .getCharacter(characterId: characterId, forceRefresh: forceRefresh);
    return result.fold(
      onSuccess: (character) => character,
      onError: (failure) => throw failure,
    );
  }

  Future<CharacterDetailsEntity> refresh() {
    _forceRefresh = true;
    ref.invalidateSelf();
    return future;
  }
}
