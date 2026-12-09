import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../widgets/catalog_style.dart';
import 'cart_screen.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.cart});

  final ValueNotifier<Map<Product, int>> cart;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final search = TextEditingController();
  late Future<List<Product>> products = loadProducts();
  String? category;
  bool listMode = false;

  Future<List<Product>> loadProducts() async {
    final source = await rootBundle.loadString('assets/data/products.json');
    final json = jsonDecode(source) as Map<String, dynamic>;
    return (json['products'] as List)
        .cast<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList(growable: false);
  }

  String normalize(String text) =>
      text.replaceAll('İ', 'i').toLowerCase().replaceAll('ı', 'i');

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: forest,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.grid_view_rounded,
              size: 19,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Mini Katalog',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
        ],
      ),
      actions: [
        ValueListenableBuilder(
          valueListenable: widget.cart,
          builder: (context, cart, child) {
            final count = cart.values.fold(
              0,
              (sum, quantity) => sum + quantity,
            );
            return IconButton(
              tooltip: 'Sepet',
              onPressed: () =>
                  Navigator.pushNamed(context, CartScreen.routeName),
              icon: Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            );
          },
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: FutureBuilder(
      future: products,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Ürünler yüklenemedi.'),
                TextButton(
                  onPressed: () => setState(() => products = loadProducts()),
                  child: const Text('Tekrar dene'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return buildCatalog(snapshot.requireData);
      },
    ),
  );

  Widget buildCatalog(List<Product> all) {
    final query = normalize(search.text.trim());
    final categories = all.map((product) => product.category).toSet();
    final filtered = all.where((product) {
      final matchesCategory = category == null || product.category == category;
      final searchable = normalize(
        '${product.name} ${product.category} ${product.subtitle}',
      );
      return matchesCategory && searchable.contains(query);
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1024),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _CatalogBanner(),
                    const SizedBox(height: 18),
                    TextField(
                      controller: search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Ürün ara',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Aramayı temizle',
                                onPressed: () => setState(search.clear),
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: line),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final option in <String?>[null, ...categories])
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: FilterChip(
                                label: Text(option ?? 'Tümü'),
                                selected: option == category,
                                showCheckmark: false,
                                selectedColor: const Color(0xFFDCEBDF),
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color: option == category ? forest : line,
                                ),
                                shape: const StadiumBorder(),
                                onSelected: (_) =>
                                    setState(() => category = option),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ürünler',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          '${filtered.length} ürün',
                          style: const TextStyle(color: muted),
                        ),
                        const SizedBox(width: 7),
                        IconButton(
                          tooltip: listMode
                              ? 'Izgara görünümü'
                              : 'Liste görünümü',
                          onPressed: () => setState(() => listMode = !listMode),
                          icon: Icon(
                            listMode
                                ? Icons.grid_view_rounded
                                : Icons.view_list_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Aramana uygun ürün bulunamadı.')),
                ),
              )
            else if (listMode)
              SliverToBoxAdapter(
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      child: ListTile(
                        onTap: () => openProduct(product),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox.square(
                            dimension: 46,
                            child: ProductImage(path: product.image),
                          ),
                        ),
                        title: Text(product.name),
                        subtitle: Text(product.subtitle),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                ),
              )
            else
              SliverToBoxAdapter(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: filtered.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.sizeOf(context).width >= 640
                        ? 3
                        : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent:
                        204 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(1).clamp(1.0, 2.0).toDouble(),
                  ),
                  itemBuilder: (context, index) {
                    final product = filtered[index];
                    return _ProductCard(
                      product: product,
                      onTap: () => openProduct(product),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void openProduct(Product product) {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, DetailScreen.routeName, arguments: product);
  }
}

class _CatalogBanner extends StatelessWidget {
  const _CatalogBanner();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: ColoredBox(
      color: forest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Teknolojiyi keşfet',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Ses, mobil cihazlar ve günlük teknoloji.',
                  style: TextStyle(color: Color(0xFFDCEBDF)),
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 2118 / 474,
            child: ProductImage(path: 'assets/images/banner.png'),
          ),
        ],
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: line),
      borderRadius: BorderRadius.circular(17),
    ),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ProductImage(path: product.image)),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.category,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  formatPrice(product.price, product.currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
