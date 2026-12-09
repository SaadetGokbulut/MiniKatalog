import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/catalog_style.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart, required this.onChange});

  static const routeName = '/sepet';
  final ValueNotifier<Map<Product, int>> cart;
  final void Function(Product, int) onChange;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: cart,
    builder: (context, contents, _) {
      final items = contents.entries.toList(growable: false);
      final count = contents.values.fold(0, (sum, quantity) => sum + quantity);
      final totals = <String, int>{};
      for (final item in items) {
        totals.update(
          item.key.currency,
          (value) => value + item.key.price * item.value,
          ifAbsent: () => item.key.price * item.value,
        );
      }

      return Scaffold(
        appBar: AppBar(title: const Text('Sepetim')),
        body: items.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 36,
                        backgroundColor: Color(0xFFDCEBDF),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: forest,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Sepetin boş',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Katalogdan bir ürün seçerek başlayabilirsin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.popUntil(
                          context,
                          (route) => route.isFirst,
                        ),
                        child: const Text('Kataloğa dön'),
                      ),
                    ],
                  ),
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final product = item.key;
                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: SizedBox.square(
                                  dimension: 76,
                                  child: ProductImage(path: product.image),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      formatPrice(
                                        product.price * item.value,
                                        product.currency,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          tooltip:
                                              'Adet azalt: ${product.name}',
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                          onPressed: () =>
                                              onChange(product, -1),
                                        ),
                                        Text(
                                          '${item.value}',
                                          semanticsLabel: '${item.value} adet',
                                        ),
                                        IconButton(
                                          tooltip:
                                              'Adet artır: ${product.name}',
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                          onPressed: () => onChange(product, 1),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sepetten çıkar: ${product.name}',
                                onPressed: () => onChange(product, -item.value),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
        bottomNavigationBar: items.isEmpty
            ? null
            : DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: line)),
                ),
                child: SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Toplam · $count ürün',
                        style: const TextStyle(color: muted),
                      ),
                      for (final total in totals.entries)
                        Text(
                          formatPrice(total.value, total.key),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: forest,
                          ),
                        ),
                      const SizedBox(height: 5),
                      const Text(
                        'Eğitim demosu · Ödeme alınmaz.',
                        style: TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
              ),
      );
    },
  );
}
