import 'package:equatable/equatable.dart';
import 'package:graphql_app/features/characters/domain/entities/character_status.dart';

class CharacterDetailsEntity extends Equatable {
  const CharacterDetailsEntity({
    required this.id,
    required this.name,
    required this.image,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.episodes,
  });

  final int id;
  final String name;
  final String image;
  final CharacterStatus status;
  final String species;
  final String type;
  final String gender;
  final LocationDetailsEntity origin;
  final LocationDetailsEntity location;
  final List<EpisodeDetailsEntity> episodes;

  @override
  List<Object?> get props => [
    id,
    name,
    image,
    status,
    species,
    type,
    gender,
    origin,
    location,
    episodes,
  ];
}

class LocationDetailsEntity extends Equatable {
  const LocationDetailsEntity({
    required this.name,
    required this.type,
    required this.dimension,
    required this.residentsCount,
  });

  final String name;
  final String type;
  final String dimension;
  final int residentsCount;

  @override
  List<Object?> get props => [name, type, dimension, residentsCount];
}

class EpisodeDetailsEntity extends Equatable {
  const EpisodeDetailsEntity({
    required this.id,
    required this.name,
    required this.code,
    required this.airDate,
  });

  final int id;
  final String name;
  final String code;
  final String airDate;

  @override
  List<Object?> get props => [id, name, code, airDate];
}
