import 'package:graphql_app/features/characters/data/models/character_model.dart';
import 'package:graphql_app/features/characters/domain/entities/character_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_status.dart';

extension CharactersPageModelMapper on CharactersPageModel {
  CharactersPageEntity toEntity() {
    return CharactersPageEntity(
      characters: results?.map((item) => item.toEntity()).toList() ?? const [],
      hasNextPage: info?.next != null,
    );
  }
}

extension CharacterModelMapper on CharacterModel {
  CharacterEntity toEntity() {
    return CharacterEntity(
      id: int.tryParse(id ?? '') ?? 0,
      name: name ?? '',
      image: image ?? '',
      status: CharacterStatus.fromCode(status ?? ''),
      species: species ?? '',
      lastLocation:
          location?.toEntity() ??
          const LastLocationEntity(name: '', dimension: ''),
      firstEpisodeName: episode?.firstOrNull?.name ?? '',
    );
  }
}

extension LastLocationModelMapper on LastLocationModel {
  LastLocationEntity toEntity() {
    return LastLocationEntity(name: name ?? '', dimension: dimension ?? '');
  }
}
