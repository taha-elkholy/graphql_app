import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/core/widgets/app_image.dart';
import 'package:graphql_app/core/widgets/empty_view.dart';
import 'package:graphql_app/core/widgets/error_view.dart';
import 'package:graphql_app/core/widgets/loading_view.dart';
import 'package:graphql_app/features/characters/domain/entities/character_details_entity.dart';
import 'package:graphql_app/features/characters/presentation/providers/character_details_notifier.dart';
import 'package:material_ui/material_ui.dart';

class CharacterDetailsPage extends ConsumerWidget {
  const CharacterDetailsPage({super.key, required this.characterId});

  final int characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = characterDetailsProvider(characterId);
    final details = ref.watch(provider);

    // Only the data branch has the sliver app bar, so loading and error get a
    // plain one to keep the back button.
    return details.when(
      data: (details) => Scaffold(
        body: RefreshIndicator(
          // The page shows a failed refresh from the provider's state, so the
          // future only has to finish; its error is not rethrown here.
          onRefresh: () => ref
              .read(provider.notifier)
              .refresh()
              .then((_) {}, onError: (_) {}),
          child: _Body(details: details),
        ),
      ),
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.details});

  final CharacterDetailsEntity details;

  @override
  Widget build(BuildContext context) {
    final episodes = details.episodes;
    final textTheme = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          expandedHeight: 360,
          title: Text(details.name),
          flexibleSpace: FlexibleSpaceBar(
            background: AppImage(
              url: details.image,
              cacheWidth: MediaQuery.sizeOf(context).width,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text(details.status.displayedName)),
                  Chip(label: Text(details.species)),
                  Chip(label: Text(details.gender)),
                  if (details.type.isNotEmpty) Chip(label: Text(details.type)),
                ],
              ),
              const SizedBox(height: 16),
              _LocationTile(
                title: 'Origin',
                icon: Icons.public,
                location: details.origin,
              ),
              _LocationTile(
                title: 'Last known location',
                icon: Icons.place_outlined,
                location: details.location,
              ),
              const SizedBox(height: 16),
              Text(
                'Episodes (${episodes.length})',
                style: textTheme.titleMedium,
              ),
            ],
          ),
        ),
        if (episodes.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyView(message: 'No episodes found.'),
          )
        else
          SliverList.builder(
            itemCount: episodes.length,
            itemBuilder: (context, index) =>
                _EpisodeTile(episode: episodes[index]),
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.title,
    required this.icon,
    required this.location,
  });

  final String title;
  final IconData icon;
  final LocationDetailsEntity location;

  // An unknown place comes back with no residents, so a count of zero would
  // be a made-up fact.
  String get _summary => [
    location.type,
    location.dimension,
    if (location.residentsCount > 0) '${location.residentsCount} residents',
  ].where((part) => part.isNotEmpty).join(' · ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _summary;

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        ListTile(
          contentPadding: .zero,
          leading: Icon(icon),
          title: Text(location.name),
          subtitle: summary.isEmpty ? null : Text(summary),
        ),
      ],
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode});

  final EpisodeDetailsEntity episode;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(
        episode.code,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      title: Text(episode.name),
      subtitle: Text(episode.airDate),
    );
  }
}
