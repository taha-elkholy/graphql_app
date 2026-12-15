import 'package:graphql_app/core/network/api_client.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_remote_data_source.dart';
import 'package:graphql_app/features/characters/data/models/character_model.dart';

class CharactersGraphQLDataSource implements CharactersRemoteDataSource {
  const CharactersGraphQLDataSource(this._client);

  final ApiClient _client;

  @override
  Future<CharactersPageModel> getCharacters({required int page}) {
    return _client.graphQL(
      _charactersQuery,
      variables: {'page': page},
      parse: (data) => CharactersPageModel.fromMap(
        data['characters'] as Map<String, dynamic>,
      ),
    );
  }
}

const _charactersQuery = r'''
query Characters($page: Int) {
  characters(page: $page) {
    info {
      next
    }
    results {
      id
      name
      image
      status
      species
      location {
        id
        name
        dimension
      }
      episode {
        id
        name
      }
    }
  }
}
''';
