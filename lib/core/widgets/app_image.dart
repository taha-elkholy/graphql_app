import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Logical width the image is decoded at, instead of its full size, to save
  /// memory. Defaults to [width].
  final double? cacheWidth;

  int? _memCacheWidth(BuildContext context) {
    final logicalWidth = cacheWidth ?? width;
    if (logicalWidth == null) return null;
    return (logicalWidth * MediaQuery.devicePixelRatioOf(context)).round();
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.surfaceContainerHighest;

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: _memCacheWidth(context),
      placeholder: (_, _) => ColoredBox(color: background),
      errorWidget: (_, _, _) => ColoredBox(
        color: background,
        child: const Center(child: Icon(Icons.broken_image)),
      ),
    );
  }
}
