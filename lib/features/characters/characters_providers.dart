import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/core/network/network_providers.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_graphql_data_source.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_remote_data_source.dart';
import 'package:graphql_app/features/characters/data/datasources/characters_rest_data_source.dart';
import 'package:graphql_app/features/characters/data/repositories/characters_repository_impl.dart';
import 'package:graphql_app/features/characters/domain/repositories/characters_repository.dart';

final charactersGraphQLDataSourceProvider =
    Provider<CharactersRemoteDataSource>(
      (ref) => CharactersGraphQLDataSource(ref.watch(graphQLApiProvider)),
    );

final charactersRestDataSourceProvider = Provider<CharactersRemoteDataSource>(
  (ref) => CharactersRestDataSource(ref.watch(apiClientProvider)),
);

// Watching the switch rebuilds the repository when it flips, so every
// notifier that watches the repository re-fetches from the other source.
final charactersRepositoryProvider = Provider<CharactersRepository>((ref) {
  final dataSource = ref.watch(useGraphQLProvider)
      ? ref.watch(charactersGraphQLDataSourceProvider)
      : ref.watch(charactersRestDataSourceProvider);
  return CharactersRepositoryImpl(dataSource);
});
