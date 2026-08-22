import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.source,
    this.fit = BoxFit.cover,
    this.placeholderSize = 48,
    super.key,
  });

  final String source;
  final BoxFit fit;
  final double placeholderSize;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(source);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return Image.network(
        source,
        fit: fit,
        errorBuilder: (_, _, _) => _localImage(uri),
      );
    }

    return _localImage(uri);
  }

  Widget _localImage(Uri? uri) {
    final fileName = uri == null || uri.pathSegments.isEmpty
        ? null
        : uri.pathSegments.last;
    if (fileName == null || fileName.isEmpty) return _placeholder();

    return Image.asset(
      'assets/images/$fileName',
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() => Center(
    child: Icon(Icons.image_not_supported_outlined, size: placeholderSize),
  );
}
