import 'package:graphql_app/core/router/app_routes.dart';
import 'package:graphql_app/features/characters/presentation/pages/character_details_page.dart';
import 'package:graphql_app/features/characters/presentation/pages/characters_page.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.characters:
        return MaterialPageRoute<void>(
          builder: (context) => const CharactersPage(),
          settings: settings,
        );

      case AppRoutes.characterDetails:
        final characterId = settings.arguments;
        if (characterId is! int) return _notFound(settings);
        return MaterialPageRoute<void>(
          builder: (context) => CharacterDetailsPage(characterId: characterId),
          settings: settings,
        );

      default:
        return _notFound(settings);
    }
  }

  static Route<dynamic> _notFound(RouteSettings settings) {
    return MaterialPageRoute<void>(
      builder: (context) => _RouteNotFoundPage(routeName: settings.name ?? ''),
      settings: settings,
    );
  }
}

class _RouteNotFoundPage extends StatelessWidget {
  const _RouteNotFoundPage({required this.routeName});

  final String routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text('No page found for "$routeName"')),
    );
  }
}
