import 'package:flutter/material.dart';

const ink = Color(0xFF182620);
const muted = Color(0xFF516158);
const forest = Color(0xFF174837);
const paper = Color(0xFFF6F7F2);
const line = Color(0xFFDDE4DD);

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.path, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.asset(
    path,
    width: double.infinity,
    height: double.infinity,
    fit: fit,
    excludeFromSemantics: true,
    errorBuilder: (context, error, stackTrace) => const ColoredBox(
      color: Color(0xFFE7EDE5),
      child: Center(
        child: Icon(Icons.image_not_supported_outlined, color: muted),
      ),
    ),
  );
}
