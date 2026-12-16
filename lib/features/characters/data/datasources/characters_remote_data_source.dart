import 'package:graphql_app/features/characters/data/models/character_details_model.dart';
import 'package:graphql_app/features/characters/data/models/character_model.dart';

abstract class CharactersRemoteDataSource {
  Future<CharactersPageModel> getCharacters({
    required int page,
    bool forceRefresh = false,
  });
  Future<CharacterDetailsModel> getCharacter({
    required int characterId,
    bool forceRefresh = false,
  });
}
