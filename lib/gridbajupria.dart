import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shoplino/homepage.dart';
import 'package:http/http.dart' as http;
import 'providers/auth_provider.dart';
import 'services/cart_service.dart';
import 'pages/cart_page.dart';
import 'pages/login_page.dart';

class GridBajuPria extends StatefulWidget {
  const GridBajuPria({super.key});

  @override
  State<GridBajuPria> createState() => _GridBajuPriaState();
}

class _GridBajuPriaState extends State<GridBajuPria> {
  List<dynamic> bajuPriaProduct = [];
  Future<void> getAllBajuPria() async {
    String urlBajuPria =
        "http://10.20.31.85/shoplino/gridbajupria.php"; //"https://127.0.0.1:8000/gridbajupria.php";
    try {
      var response = await http.get(Uri.parse(urlBajuPria));
      setState(() {
        bajuPriaProduct = jsonDecode(response.body);
      });
    } catch (exc) {
      print('Network error: $exc');
    }
  }

  void _navigateToCart() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isLoggedIn) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      if (result != true) return;
    }

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartPage()),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    getAllBajuPria();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const HomePage()));
              },
              icon: const Icon(
                Icons.arrow_back_ios,
                size: 25,
                color: Colors.white,
              ),
            ),
            title: const Text(
              "Baju Pria Products",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            centerTitle: true,
            backgroundColor: Colors.green,
            actions: [
              Stack(
                children: [
                  IconButton(
                    onPressed: _navigateToCart,
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  if (authProvider.cartCount > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '${authProvider.cartCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: Center(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 220,
                crossAxisSpacing: 5,
              ),
              itemCount: bajuPriaProduct.length,
              itemBuilder: (context, int index) {
                final item = bajuPriaProduct[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => DetilBajuPria(item: item)));
                  },
                  child: Card(
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          width: 125,
                          height: 125,
                          child: ((item['image'] != null &&
                                      item['image'].toString().isNotEmpty) ||
                                  (item['images'] != null &&
                                      item['images'].toString().isNotEmpty))
                              ? Image.network(
                                  item['image'] ?? item['images'],
                                  width: 125,
                                  height: 125,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image),
                                )
                              : const Center(child: Icon(Icons.image)),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 5, 0, 5),
                          child: Text(
                            (item['name'] ?? 'No name').toString(),
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                                fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  "Rp.${item['price'] ?? '0'}",
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                "Rp.${item['promo'] ?? ''}",
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class DetilBajuPria extends StatefulWidget {
  final dynamic item;
  const DetilBajuPria({super.key, required this.item});

  @override
  State<DetilBajuPria> createState() => _DetilBajuPriaState();
}

class _DetilBajuPriaState extends State<DetilBajuPria> {
  bool _isAddingToCart = false;

  Future<void> _addToCart() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isLoggedIn) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      if (result != true) return;
    }

    setState(() => _isAddingToCart = true);

    final productId = widget.item['id'];
    final result = await CartService.addToCart(productId);

    setState(() => _isAddingToCart = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success ? Colors.green : Colors.red,
        ),
      );

      if (result.success) {
        Provider.of<AuthProvider>(context, listen: false).refreshCartCount();
      }
    }
  }

  void _navigateToCart() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isLoggedIn) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      if (result != true) return;
    }

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(
                Icons.arrow_back_ios,
                size: 25,
                color: Colors.white,
              ),
            ),
            title: Text(
              (widget.item["name"] ?? 'Unknown').toString(),
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            centerTitle: true,
            backgroundColor: Colors.green,
            actions: [
              Stack(
                children: [
                  IconButton(
                    onPressed: _navigateToCart,
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  if (authProvider.cartCount > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '${authProvider.cartCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: double.infinity,
                  height: 300,
                  child: ((widget.item['image'] != null &&
                              widget.item['image'].toString().isNotEmpty) ||
                          (widget.item['images'] != null &&
                              widget.item['images'].toString().isNotEmpty))
                      ? Image.network(
                          widget.item['image'] ?? widget.item['images'],
                          width: double.infinity,
                          height: 300,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image, size: 100),
                        )
                      : const Center(child: Icon(Icons.image, size: 100)),
                ),
                const Padding(
                    padding: EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Text(
                      "Product Description",
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                    )),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Text(
                    (widget.item['description'] ?? '').toString(),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Rp.${widget.item['price']}",
                            style: const TextStyle(
                                fontSize: 18,
                                color: Colors.green,
                                fontWeight: FontWeight.bold),
                          ),
                          if (widget.item['promo'] != null &&
                              widget.item['promo'] != widget.item['price'])
                            Text(
                              "Promo: Rp.${widget.item['promo']}",
                              style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold),
                            ),
                        ],
                      ),
                      Text(
                        "Stock: ${widget.item['stock'] ?? 0}",
                        style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isAddingToCart ? null : _addToCart,
                      icon: _isAddingToCart
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.shopping_cart),
                      label: Text(
                        _isAddingToCart ? "Adding..." : "Add to Cart",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
