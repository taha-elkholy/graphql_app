import 'package:graphql_app/features/characters/presentation/sample/characters_sample.dart';
import 'package:graphql_app/features/characters/presentation/widgets/character_card.dart';
import 'package:material_ui/material_ui.dart';

class CharactersPage extends StatelessWidget {
  const CharactersPage({super.key});

  @override
  Widget build(BuildContext context) {
    const page = charactersSamplePage;
    final characters = page.characters;

    return Scaffold(
      appBar: AppBar(title: const Text('Characters')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        // Builds one extra screen of cards ahead, so their images start loading
        // before they scroll into view.
        scrollCacheExtent: const ScrollCacheExtent.viewport(1),
        itemCount: characters.length + (page.hasNextPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == characters.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return CharacterCard(character: characters[index]);
        },
      ),
    );
  }
}
