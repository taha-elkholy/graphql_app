class CharactersPageModel {
  const CharactersPageModel({this.info, this.results});

  factory CharactersPageModel.fromMap(Map<String, dynamic> map) {
    final info = map['info'] as Map<String, dynamic>?;
    final results = map['results'] as List<dynamic>?;
    return CharactersPageModel(
      info: info == null ? null : PageInfoModel.fromMap(info),
      results: results
          ?.map((item) => CharacterModel.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final PageInfoModel? info;
  final List<CharacterModel>? results;
}

class PageInfoModel {
  const PageInfoModel({this.next});

  factory PageInfoModel.fromMap(Map<String, dynamic> map) {
    return PageInfoModel(next: map['next'] as int?);
  }

  final int? next;
}

class CharacterModel {
  const CharacterModel({
    this.id,
    this.name,
    this.image,
    this.status,
    this.species,
    this.location,
    this.episode,
  });

  factory CharacterModel.fromMap(Map<String, dynamic> map) {
    final location = map['location'] as Map<String, dynamic>?;
    final episode = map['episode'] as List<dynamic>?;
    return CharacterModel(
      id: map['id'] as String?,
      name: map['name'] as String?,
      image: map['image'] as String?,
      status: map['status'] as String?,
      species: map['species'] as String?,
      location: location == null ? null : LastLocationModel.fromMap(location),
      episode: episode
          ?.map((item) => EpisodeModel.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final String? id;
  final String? name;
  final String? image;
  final String? status;
  final String? species;
  final LastLocationModel? location;
  final List<EpisodeModel>? episode;
}

class LastLocationModel {
  const LastLocationModel({this.name, this.dimension});

  factory LastLocationModel.fromMap(Map<String, dynamic> map) {
    return LastLocationModel(
      name: map['name'] as String?,
      dimension: map['dimension'] as String?,
    );
  }

  final String? name;
  final String? dimension;
}

class EpisodeModel {
  const EpisodeModel({this.name});

  factory EpisodeModel.fromMap(Map<String, dynamic> map) {
    return EpisodeModel(name: map['name'] as String?);
  }

  final String? name;
}
