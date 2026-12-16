import 'package:graphql_app/core/error/app_exception.dart';
import 'package:graphql_app/core/error/app_failure.dart';
import 'package:graphql_app/core/result/result.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_remote_data_source.dart';
import 'package:graphql_app/features/characters/data/mappers/character_details_mapper.dart';
import 'package:graphql_app/features/characters/data/mappers/character_mapper.dart';
import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';
import 'package:graphql_app/features/characters/domain/entities/character_entity.dart';
import 'package:graphql_app/features/characters/domain/repositories/characters_repository.dart';

class CharactersRepositoryImpl implements CharactersRepository {
  const CharactersRepositoryImpl(this._remoteDataSource);

  final CharactersRemoteDataSource _remoteDataSource;

  @override
  Future<Result<CharactersPageEntity>> getCharacters({
    required int page,
    bool forceRefresh = false,
  }) async {
    try {
      final model = await _remoteDataSource.getCharacters(
        page: page,
        forceRefresh: forceRefresh,
      );
      return Result.success(model.toEntity());
    } on AppException catch (error) {
      return Result.failed(error.toFailure());
    }
  }

  @override
  Future<Result<CharacterDetailsEntity>> getCharacter({
    required int characterId,
    bool forceRefresh = false,
  }) async {
    try {
      final model = await _remoteDataSource.getCharacter(
        characterId: characterId,
        forceRefresh: forceRefresh,
      );
      return Result.success(model.toEntity());
    } on AppException catch (error) {
      return Result.failed(error.toFailure());
    }
  }
}
