import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_status.dart';

// Stands in for the data layer until it exists; delete it once the pages
// read from their notifiers.

const _avatarBase = 'https://rickandmortyapi.com/api/character/avatar';

const charactersSamplePage = CharactersPageEntity(
  hasNextPage: true,
  characters: [
    CharacterEntity(
      id: 1,
      name: 'Rick Sanchez',
      image: '$_avatarBase/1.jpeg',
      status: CharacterStatus.alive,
      species: 'Human',
      lastLocation: LastLocationEntity(
        name: 'Citadel of Ricks',
        dimension: 'unknown',
      ),
      firstEpisodeName: 'Pilot',
    ),
    CharacterEntity(
      id: 2,
      name: 'Morty Smith',
      image: '$_avatarBase/2.jpeg',
      status: CharacterStatus.alive,
      species: 'Human',
      lastLocation: LastLocationEntity(
        name: 'Citadel of Ricks',
        dimension: 'unknown',
      ),
      firstEpisodeName: 'Pilot',
    ),
    CharacterEntity(
      id: 3,
      name: 'Summer Smith',
      image: '$_avatarBase/3.jpeg',
      status: CharacterStatus.alive,
      species: 'Human',
      lastLocation: LastLocationEntity(
        name: 'Earth (Replacement Dimension)',
        dimension: 'Replacement Dimension',
      ),
      firstEpisodeName: 'Rick Potion #9',
    ),
    CharacterEntity(
      id: 4,
      name: 'Beth Smith',
      image: '$_avatarBase/4.jpeg',
      status: CharacterStatus.alive,
      species: 'Human',
      lastLocation: LastLocationEntity(
        name: 'Earth (Replacement Dimension)',
        dimension: 'Replacement Dimension',
      ),
      firstEpisodeName: 'Rick Potion #9',
    ),
    CharacterEntity(
      id: 5,
      name: 'Jerry Smith',
      image: '$_avatarBase/5.jpeg',
      status: CharacterStatus.alive,
      species: 'Human',
      lastLocation: LastLocationEntity(
        name: 'Earth (Replacement Dimension)',
        dimension: 'Replacement Dimension',
      ),
      firstEpisodeName: 'Rick Potion #9',
    ),
    CharacterEntity(
      id: 6,
      name: 'Abadango Cluster Princess',
      image: '$_avatarBase/6.jpeg',
      status: CharacterStatus.alive,
      species: 'Alien',
      lastLocation: LastLocationEntity(
        name: 'Abadango Cluster',
        dimension: 'unknown',
      ),
      firstEpisodeName: 'Rest and Ricklaxation',
    ),
  ],
);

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
