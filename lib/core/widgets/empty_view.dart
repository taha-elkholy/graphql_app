import 'package:material_ui/material_ui.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: .min,
          spacing: 8,
          children: [
            const Icon(Icons.inbox_outlined, size: 48),
            Text(message, textAlign: .center),
          ],
        ),
      ),
    );
  }
}
