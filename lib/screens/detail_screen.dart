import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/catalog_style.dart';
import 'cart_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.product, required this.onAdd});

  static const routeName = '/urun';
  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Ürün detayı'),
      actions: [
        IconButton(
          tooltip: 'Sepet',
          icon: const Icon(Icons.shopping_bag_outlined),
          onPressed: () => Navigator.pushNamed(context, CartScreen.routeName),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 230,
                child: ProductImage(path: product.image),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              product.category,
              style: const TextStyle(color: muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 3),
            Text(
              product.name,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(product.subtitle, style: const TextStyle(color: muted)),
            const SizedBox(height: 18),
            Text(product.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 20),
            Text(
              'Teknik özellikler',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            for (final spec in product.specs.entries)
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(spec.key),
                subtitle: Text(
                  spec.value,
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: line)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 11, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                formatPrice(product.price, product.currency),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                icon: const Icon(Icons.add_shopping_cart_outlined),
                label: const Text('Sepete ekle'),
                onPressed: () {
                  onAdd();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('${product.name} sepete eklendi.'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
