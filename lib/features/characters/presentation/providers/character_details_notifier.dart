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
  @override
  Future<CharacterDetailsEntity> build() async {
    final result = await ref
        .watch(charactersRepositoryProvider)
        .getCharacter(characterId: characterId);
    return result.fold(
      onSuccess: (character) => character,
      onError: (failure) => throw failure,
    );
  }
}
