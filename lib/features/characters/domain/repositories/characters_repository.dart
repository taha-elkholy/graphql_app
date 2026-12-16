import 'package:graphql_app/core/result/result.dart';
import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_entity.dart';

abstract class CharactersRepository {
  Future<Result<CharactersPageEntity>> getCharacters({required int page});
  Future<Result<CharacterDetailsEntity>> getCharacter({
    required int characterId,
  });
}
