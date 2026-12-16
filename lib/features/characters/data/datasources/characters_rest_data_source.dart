import 'package:graphql_app/core/network/api_client.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_remote_data_source.dart';
import 'package:graphql_app/features/characters/data/models/character_details_model.dart';
import 'package:graphql_app/features/characters/data/models/character_model.dart';

/// REST needs three requests for what GraphQL returns in one query: the
/// characters first, then their locations and their episodes, each fetched
/// in one batch by id.
///
/// REST has no cache in this project, so every call already reaches the
/// network and forceRefresh is ignored.
class CharactersRestDataSource implements CharactersRemoteDataSource {
  const CharactersRestDataSource(this._client);

  final ApiClient _client;

  @override
  Future<CharactersPageModel> getCharacters({
    required int page,
    bool forceRefresh = false,
  }) async {
    final charactersPage = await _client.get(
      '/api/character',
      queryParameters: {'page': page},
      parse: (json) => _parsePage(json as Map<String, dynamic>, page),
    );
    final characters = charactersPage.results ?? const [];

    final (locations, episodes) = await _inParallel(
      _getByIds(
        '/api/location',
        characters.map((character) => character.location?.id),
        LastLocationModel.fromMap,
      ),
      _getByIds(
        '/api/episode',
        characters.map((character) => character.episode?.firstOrNull?.id),
        EpisodeModel.fromMap,
      ),
    );

    return CharactersPageModel(
      info: charactersPage.info,
      results: characters
          .map((character) => _combineCharacter(character, locations, episodes))
          .toList(),
    );
  }

  @override
  Future<CharacterDetailsModel> getCharacter({
    required int characterId,
    bool forceRefresh = false,
  }) async {
    final character = await _client.get(
      '/api/character/$characterId',
      parse: (json) => _parseCharacterDetails(json as Map<String, dynamic>),
    );

    final (locations, episodes) = await _inParallel(
      _getByIds('/api/location', [
        character.origin?.id,
        character.location?.id,
      ], LocationDetailsModel.fromMap),
      _getByIds(
        '/api/episode',
        character.episode?.map((episode) => episode.id) ?? const [],
        EpisodeDetailsModel.fromMap,
      ),
    );

    return _combineCharacterDetails(character, locations, episodes);
  }

  /// Future.wait rethrows the first error as it is, so it stays an
  /// AppException. Awaiting the two futures one after the other instead would
  /// leave the second one's error unhandled while the first is awaited.
  Future<(A, B)> _inParallel<A, B>(Future<A> first, Future<B> second) async {
    await Future.wait([first, second], eagerError: true);
    return (await first, await second);
  }

  Future<Map<String, T>> _getByIds<T>(
    String path,
    Iterable<String?> ids,
    T Function(Map<String, dynamic> json) fromMap,
  ) async {
    final uniqueIds = ids.nonNulls.toSet();
    if (uniqueIds.isEmpty) return {};

    return _client.get(
      '$path/${uniqueIds.join(',')}',
      parse: (json) {
        // One id returns a single object, several ids return a list.
        final items = json is List ? json : [json];
        return {
          for (final item in items.cast<Map<String, dynamic>>())
            '${item['id']}': fromMap(item),
        };
      },
    );
  }

  CharactersPageModel _parsePage(Map<String, dynamic> json, int page) {
    final info = json['info'] as Map<String, dynamic>?;
    final results = json['results'] as List<dynamic>? ?? const [];
    return CharactersPageModel(
      info: PageInfoModel(next: info?['next'] == null ? null : page + 1),
      results: results
          .map((item) => _parseCharacter(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// A REST character holds only a url for its location and each episode, so
  /// it keeps their ids here and gets the rest from the batched requests.
  CharacterModel _parseCharacter(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    final episodeUrls = json['episode'] as List<dynamic>?;
    return CharacterModel(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      image: json['image'] as String?,
      status: json['status'] as String?,
      species: json['species'] as String?,
      location: LastLocationModel(
        id: _idFromUrl(location?['url'] as String?),
        name: location?['name'] as String?,
      ),
      episode: [
        EpisodeModel(id: _idFromUrl(episodeUrls?.firstOrNull as String?)),
      ],
    );
  }

  String? _idFromUrl(String? url) {
    final id = url?.split('/').last;
    return id == null || id.isEmpty ? null : id;
  }

  CharacterModel _combineCharacter(
    CharacterModel character,
    Map<String, LastLocationModel> locations,
    Map<String, EpisodeModel> episodes,
  ) {
    final firstEpisode = episodes[character.episode?.firstOrNull?.id];
    return CharacterModel(
      id: character.id,
      name: character.name,
      image: character.image,
      status: character.status,
      species: character.species,
      location: locations[character.location?.id] ?? character.location,
      episode: firstEpisode == null ? const [] : [firstEpisode],
    );
  }

  CharacterDetailsModel _parseCharacterDetails(Map<String, dynamic> json) {
    final episodeUrls = json['episode'] as List<dynamic>? ?? const [];
    return CharacterDetailsModel(
      id: json['id']?.toString(),
      name: json['name'] as String?,
      image: json['image'] as String?,
      status: json['status'] as String?,
      species: json['species'] as String?,
      type: json['type'] as String?,
      gender: json['gender'] as String?,
      origin: _parsePlace(json['origin'] as Map<String, dynamic>?),
      location: _parsePlace(json['location'] as Map<String, dynamic>?),
      episode: episodeUrls
          .map((url) => EpisodeDetailsModel(id: _idFromUrl(url as String?)))
          .toList(),
    );
  }

  /// REST nests a place as its name and url only; the url is empty when the
  /// place is unknown, which leaves the id null and skips it in the batch.
  LocationDetailsModel _parsePlace(Map<String, dynamic>? json) {
    return LocationDetailsModel(
      id: _idFromUrl(json?['url'] as String?),
      name: json?['name'] as String?,
    );
  }

  CharacterDetailsModel _combineCharacterDetails(
    CharacterDetailsModel character,
    Map<String, LocationDetailsModel> locations,
    Map<String, EpisodeDetailsModel> episodes,
  ) {
    return CharacterDetailsModel(
      id: character.id,
      name: character.name,
      image: character.image,
      status: character.status,
      species: character.species,
      type: character.type,
      gender: character.gender,
      origin: locations[character.origin?.id] ?? character.origin,
      location: locations[character.location?.id] ?? character.location,
      episode: character.episode
          ?.map((episode) => episodes[episode.id] ?? episode)
          .toList(),
    );
  }
}
