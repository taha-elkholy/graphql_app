import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_status.dart';

// Stands in for the data layer until it exists; delete it once the pages
// read from their notifiers.

const _avatarBase = 'https://rickandmortyapi.com/api/character/avatar';

const characterDetailsSample = CharacterDetailsEntity(
  id: 1,
  name: 'Rick Sanchez',
  image: '$_avatarBase/1.jpeg',
  status: CharacterStatus.alive,
  species: 'Human',
  type: '',
  gender: 'Male',
  origin: LocationDetailsEntity(
    name: 'Earth (C-137)',
    type: 'Planet',
    dimension: 'Dimension C-137',
    residentsCount: 27,
  ),
  location: LocationDetailsEntity(
    name: 'Citadel of Ricks',
    type: 'Space station',
    dimension: 'unknown',
    residentsCount: 101,
  ),
  episodes: [
    EpisodeDetailsEntity(
      id: 1,
      name: 'Pilot',
      code: 'S01E01',
      airDate: 'December 2, 2013',
    ),
    EpisodeDetailsEntity(
      id: 2,
      name: 'Lawnmower Dog',
      code: 'S01E02',
      airDate: 'December 9, 2013',
    ),
    EpisodeDetailsEntity(
      id: 3,
      name: 'Anatomy Park',
      code: 'S01E03',
      airDate: 'December 16, 2013',
    ),
  ],
);
