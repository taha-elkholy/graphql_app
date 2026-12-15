import 'package:equatable/equatable.dart';
import 'package:graphql_app/features/characters/domain/entities/character_status.dart';

class CharactersPageEntity extends Equatable {
  const CharactersPageEntity({
    required this.characters,
    required this.hasNextPage,
  });

  final List<CharacterEntity> characters;
  final bool hasNextPage;

  @override
  List<Object?> get props => [characters, hasNextPage];
}

class CharacterEntity extends Equatable {
  const CharacterEntity({
    required this.id,
    required this.name,
    required this.image,
    required this.status,
    required this.species,
    required this.lastLocation,
    required this.firstEpisodeName,
  });

  final int id;
  final String name;
  final String image;
  final CharacterStatus status;
  final String species;
  final LastLocationEntity lastLocation;
  final String firstEpisodeName;

  @override
  List<Object?> get props => [
    id,
    name,
    image,
    status,
    species,
    lastLocation,
    firstEpisodeName,
  ];
}

class LastLocationEntity extends Equatable {
  const LastLocationEntity({required this.name, required this.dimension});

  final String name;
  final String dimension;

  @override
  List<Object?> get props => [name, dimension];
}
