import 'package:graphql_app/features/characters/data/models/character_details_model.dart';
import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_status.dart';

extension CharacterDetailsModelMapper on CharacterDetailsModel {
  CharacterDetailsEntity toEntity() {
    return CharacterDetailsEntity(
      id: int.tryParse(id ?? '') ?? 0,
      name: name ?? '',
      image: image ?? '',
      status: CharacterStatus.fromCode(status ?? ''),
      species: species ?? '',
      type: type ?? '',
      gender: gender ?? '',
      origin: (origin ?? const LocationDetailsModel()).toEntity(),
      location: (location ?? const LocationDetailsModel()).toEntity(),
      episodes: episode?.map((item) => item.toEntity()).toList() ?? const [],
    );
  }
}

extension LocationDetailsModelMapper on LocationDetailsModel {
  LocationDetailsEntity toEntity() {
    return LocationDetailsEntity(
      name: name ?? '',
      type: type ?? '',
      dimension: dimension ?? '',
      residentsCount: residentsCount ?? 0,
    );
  }
}

extension EpisodeDetailsModelMapper on EpisodeDetailsModel {
  EpisodeDetailsEntity toEntity() {
    return EpisodeDetailsEntity(
      id: int.tryParse(id ?? '') ?? 0,
      name: name ?? '',
      code: episode ?? '',
      airDate: airDate ?? '',
    );
  }
}
