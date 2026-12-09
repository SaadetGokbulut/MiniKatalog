import 'package:flutter/material.dart';

import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/detail_screen.dart';
import 'widgets/catalog_style.dart';

void main() => runApp(const MiniCatalogApp());

class MiniCatalogApp extends StatefulWidget {
  const MiniCatalogApp({super.key});

  @override
  State<MiniCatalogApp> createState() => _MiniCatalogAppState();
}

class _MiniCatalogAppState extends State<MiniCatalogApp> {
  final cart = ValueNotifier<Map<Product, int>>(const {});

  void changeQuantity(Product product, int delta) {
    final next = Map<Product, int>.of(cart.value);
    final quantity = (next[product] ?? 0) + delta;
    if (quantity > 0) {
      next[product] = quantity;
    } else {
      next.remove(product);
    }
    cart.value = Map.unmodifiable(next);
  }

  @override
  void dispose() {
    cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Mini Katalog',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: "DejaVu Sans",
      colorScheme: ColorScheme.fromSeed(seedColor: forest).copyWith(
        primary: forest,
        onPrimary: Colors.white,
        surface: paper,
        onSurface: ink,
        outline: line,
      ),
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    ),
    home: CatalogScreen(cart: cart),
    routes: {
      CartScreen.routeName: (_) =>
          CartScreen(cart: cart, onChange: changeQuantity),
    },
    onGenerateRoute: (settings) {
      final product = settings.arguments;
      if (settings.name == DetailScreen.routeName && product is Product) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DetailScreen(
            product: product,
            onAdd: () => changeQuantity(product, 1),
          ),
        );
      }
      return null;
    },
  );
}
