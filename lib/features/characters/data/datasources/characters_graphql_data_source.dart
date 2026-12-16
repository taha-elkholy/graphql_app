import 'package:graphql_app/core/error/app_exception.dart';
import 'package:graphql_app/core/network/graphql_api.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_remote_data_source.dart';
import 'package:graphql_app/features/characters/data/models/character_details_model.dart';
import 'package:graphql_app/features/characters/data/models/character_model.dart';

class CharactersGraphQLDataSource implements CharactersRemoteDataSource {
  const CharactersGraphQLDataSource(this._api);

  final GraphQLApi _api;

  @override
  Future<CharactersPageModel> getCharacters({
    required int page,
    bool forceRefresh = false,
  }) {
    return _api.query(
      _charactersQuery,
      variables: {'page': page},
      forceRefresh: forceRefresh,
      parse: (data) => CharactersPageModel.fromMap(
        data['characters'] as Map<String, dynamic>,
      ),
    );
  }

  @override
  Future<CharacterDetailsModel> getCharacter({
    required int characterId,
    bool forceRefresh = false,
  }) {
    return _api.query(
      _characterQuery,
      variables: {'id': characterId},
      forceRefresh: forceRefresh,
      parse: (data) {
        // GraphQL answers a missing id with HTTP 200 and a null character,
        // where REST answers 404; both must fail the same way.
        final character = data['character'] as Map<String, dynamic>?;
        if (character == null) throw const AppException('Character not found');
        return CharacterDetailsModel.fromMap(character);
      },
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

const _characterQuery = r'''
query Character($id: ID!) {
  character(id: $id) {
    id
    name
    image
    status
    species
    type
    gender
    origin {
      id
      name
      type
      dimension
      residents {
        id
      }
    }
    location {
      id
      name
      type
      dimension
      residents {
        id
      }
    }
    episode {
      id
      name
      air_date
      episode
    }
  }
}
''';
