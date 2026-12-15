import 'package:graphql_app/features/characters/data/models/character_model.dart';

abstract class CharactersRemoteDataSource {
  Future<CharactersPageModel> getCharacters({required int page});
}
