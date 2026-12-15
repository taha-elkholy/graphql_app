import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/core/error/app_failure.dart';
import 'package:graphql_app/core/network/network_providers.dart';
import 'package:graphql_app/features/characters/presentation/providers/characters_notifier.dart';
import 'package:graphql_app/features/characters/presentation/widgets/character_card.dart';
import 'package:material_ui/material_ui.dart';

class CharactersPage extends ConsumerWidget {
  const CharactersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final characters = ref.watch(charactersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Characters'),
        actions: const [_SourceSwitch()],
      ),
      body: characters.when(
        data: (state) => _CharactersList(state: state),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          error: error,
          onRetry: () => ref.invalidate(charactersProvider),
        ),
      ),
    );
  }
}

class _SourceSwitch extends ConsumerWidget {
  const _SourceSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useGraphQL = ref.watch(useGraphQLProvider);

    return Row(
      children: [
        Text(useGraphQL ? 'GraphQL' : 'REST'),
        Switch(
          value: useGraphQL,
          onChanged: (_) => ref.read(useGraphQLProvider.notifier).toggle(),
        ),
      ],
    );
  }
}

class _CharactersList extends ConsumerWidget {
  const _CharactersList({required this.state});

  final CharactersState state;

  static const double _loadMoreThreshold = 400;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final characters = state.characters;
    final notifier = ref.read(charactersProvider.notifier);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final nearEnd = notification.metrics.extentAfter < _loadMoreThreshold;
        if (nearEnd && state.loadMoreError == null) notifier.loadNextPage();
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        // Builds one extra screen of cards ahead, so their images start loading
        // before they scroll into view.
        scrollCacheExtent: const ScrollCacheExtent.viewport(1),
        itemCount: characters.length + (state.hasNextPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < characters.length) {
            return CharacterCard(character: characters[index]);
          }
          return _LoadMoreFooter(
            error: state.loadMoreError,
            onRetry: notifier.loadNextPage,
          );
        },
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.error, required this.onRetry});

  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: message == null
            ? const CircularProgressIndicator()
            : _ErrorView(error: AppFailure(message), onRetry: onRetry),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  String get _message => switch (error) {
    AppFailure(:final message) => message,
    _ => 'Something went wrong. Please try again.',
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: .min,
        spacing: 8,
        children: [
          Text(_message, textAlign: .center),
          FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
