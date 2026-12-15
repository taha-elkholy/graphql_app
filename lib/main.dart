import 'package:graphql_app/core/router/app_router.dart';
import 'package:graphql_app/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GraphQL App',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      initialRoute: AppRoutes.characters,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
