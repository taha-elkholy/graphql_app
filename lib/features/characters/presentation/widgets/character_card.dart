import 'package:graphql_app/core/extensions/navigation_extensions.dart';
import 'package:graphql_app/core/router/app_routes.dart';
import 'package:graphql_app/core/widgets/app_image.dart';
import 'package:graphql_app/features/characters/domain/entities/character_entity.dart';
import 'package:material_ui/material_ui.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({super.key, required this.character});

  final CharacterEntity character;

  String get _locationText {
    final location = character.lastLocation;
    if (location.dimension.isEmpty) return location.name;
    return '${location.name} · ${location.dimension}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: () => context.push<void>(
          AppRoutes.characterDetails,
          arguments: character.id,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: .stretch,
            children: [
              AppImage(url: character.image, width: 120),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 6,
                    children: [
                      Text(
                        character.name,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      Row(
                        spacing: 6,
                        children: [
                          CircleAvatar(
                            radius: 4,
                            backgroundColor: character.status.displayedColor,
                          ),
                          Text(
                            '${character.status.displayedName} - ${character.species}',
                          ),
                        ],
                      ),
                      _Fact(label: 'Last known location', value: _locationText),
                      _Fact(
                        label: 'First seen in',
                        value: character.firstEpisodeName,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, maxLines: 1, overflow: .ellipsis),
      ],
    );
  }
}
