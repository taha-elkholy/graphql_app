class CharacterDetailsModel {
  const CharacterDetailsModel({
    this.id,
    this.name,
    this.image,
    this.status,
    this.species,
    this.type,
    this.gender,
    this.origin,
    this.location,
    this.episode,
  });

  factory CharacterDetailsModel.fromMap(Map<String, dynamic> map) {
    final origin = map['origin'] as Map<String, dynamic>?;
    final location = map['location'] as Map<String, dynamic>?;
    final episode = map['episode'] as List<dynamic>?;
    return CharacterDetailsModel(
      id: map['id']?.toString(),
      name: map['name'] as String?,
      image: map['image'] as String?,
      status: map['status'] as String?,
      species: map['species'] as String?,
      type: map['type'] as String?,
      gender: map['gender'] as String?,
      origin: origin == null ? null : LocationDetailsModel.fromMap(origin),
      location: location == null
          ? null
          : LocationDetailsModel.fromMap(location),
      episode: episode
          ?.map(
            (item) => EpisodeDetailsModel.fromMap(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  final String? id;
  final String? name;
  final String? image;
  final String? status;
  final String? species;
  final String? type;
  final String? gender;
  final LocationDetailsModel? origin;
  final LocationDetailsModel? location;
  final List<EpisodeDetailsModel>? episode;
}

class LocationDetailsModel {
  const LocationDetailsModel({
    this.id,
    this.name,
    this.type,
    this.dimension,
    this.residentsCount,
  });

  // Only the number of residents is shown. REST lists them as urls and
  // GraphQL as objects, so the list length works for both.
  factory LocationDetailsModel.fromMap(Map<String, dynamic> map) {
    return LocationDetailsModel(
      id: map['id']?.toString(),
      name: map['name'] as String?,
      type: map['type'] as String?,
      dimension: map['dimension'] as String?,
      residentsCount: (map['residents'] as List<dynamic>?)?.length,
    );
  }

  final String? id;
  final String? name;
  final String? type;
  final String? dimension;
  final int? residentsCount;
}

class EpisodeDetailsModel {
  const EpisodeDetailsModel({this.id, this.name, this.airDate, this.episode});

  factory EpisodeDetailsModel.fromMap(Map<String, dynamic> map) {
    return EpisodeDetailsModel(
      id: map['id']?.toString(),
      name: map['name'] as String?,
      airDate: map['air_date'] as String?,
      episode: map['episode'] as String?,
    );
  }

  final String? id;
  final String? name;
  final String? airDate;

  /// The episode code, such as S01E01.
  final String? episode;
}
