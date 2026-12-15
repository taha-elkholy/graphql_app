import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_app/core/router/app_router.dart';
import 'package:graphql_app/core/router/app_routes.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    // Riverpod 3 retries a failed provider up to 10 times by default, which
    // keeps the user waiting ~38s before an error shows. Pages offer a retry
    // button instead.
    ProviderScope(retry: (_, _) => null, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GraphQL App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      initialRoute: AppRoutes.characters,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
