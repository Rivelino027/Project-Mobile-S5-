import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shoplino/gridbajupria.dart';
import 'package:shoplino/gridbajuwanita.dart';
import 'package:shoplino/gridelectronic.dart';
import 'package:shoplino/gridsepatupria.dart';
import 'package:shoplino/gridsepatuwanita.dart';
import 'dart:convert';

import 'package:shoplino/onboarding.dart';
import 'providers/auth_provider.dart';
import 'pages/login_page.dart';
import 'pages/cart_page.dart';
import 'pages/orders_page.dart';
import 'pages/product_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> allProductList = [];
  TextEditingController searchProduct = TextEditingController();
  PageController bannerController = PageController();
  Timer? bannerTime;
  int indexBanner = 0;

  Future<void> getAllProductItem() async {
    String urlProductItem =
        "http://10.20.31.85/shoplino/allproduct.php"; //"https://127.0.0.1:8000/allproduct.php";
    try {
      var response = await http.get(Uri.parse(urlProductItem));
      setState(() {
        allProductList = jsonDecode(response.body);
      });
    } catch (exc) {
      print('Network error: $exc');
    }
  }

  @override
  void dispose() {
    bannerController.dispose();
    bannerTime?.cancel();
    super.dispose();
  }

  void bannerOnBoarding() {
    bannerTime = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (indexBanner < 2) {
        indexBanner++;
      } else {
        indexBanner = 0;
      }

      bannerController.animateToPage(indexBanner,
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    });
  }

  @override
  void initState() {
    super.initState();
    bannerController.addListener(() {
      setState(() {
        indexBanner = bannerController.page?.round() ?? 0;
      });
    });

    bannerOnBoarding();
    getAllProductItem();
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

  void _navigateToOrders() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isLoggedIn) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      if (result != true) return;
    }

    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OrdersPage()),
      );
    }
  }

  void _navigateToProductDetail(Map<String, dynamic> product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailPage(product: product),
      ),
    );
  }

  void _showAccountMenu() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (authProvider.isLoggedIn) ...[
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Text(
                    (authProvider.user?['username'] ?? 'U')[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(authProvider.user?['username'] ?? 'User'),
                subtitle: Text(authProvider.user?['email'] ?? ''),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text('Riwayat Pesanan'),
                onTap: () {
                  Navigator.pop(context);
                  _navigateToOrders();
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context);
                  await authProvider.logout();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Berhasil logout')),
                    );
                  }
                },
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Login'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> bannerImage = [
      "lib/image/banner1.jpeg",
      "lib/image/banner2.jpeg",
      "lib/image/banner3.jpeg",
    ];

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (context) => const OnBoardingPage()));
              },
              icon: const Icon(
                Icons.arrow_back_ios,
                size: 25,
                color: Colors.white,
              ),
            ),
            title: const Text(
              "Lino Online Shop",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            centerTitle: true,
            backgroundColor: Colors.green,
            actions: [
              IconButton(
                onPressed: _showAccountMenu,
                icon: Icon(
                  authProvider.isLoggedIn ? Icons.person : Icons.person_outline,
                  color: Colors.white,
                  size: 22,
                ),
              ),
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
              children: <Widget>[
                const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search Product',
                    hintStyle: TextStyle(
                        fontSize: 17,
                        color: Colors.black,
                        fontWeight: FontWeight.bold),
                    suffixIcon: Align(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: Icon(
                        Icons.filter_2_outlined,
                        color: Colors.green,
                      ),
                    ),
                    prefixIcon: Align(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: Icon(
                        Icons.search,
                        color: Colors.green,
                      ),
                    ),
                    filled: true,
                    fillColor: Color.fromARGB(255, 224, 253, 227),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                          width: 3,
                          color: Colors.red,
                          style: BorderStyle.solid),
                      borderRadius: BorderRadius.all(
                        Radius.circular(25),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  height: 150,
                  child: PageView.builder(
                    controller: bannerController,
                    itemCount: bannerImage.length,
                    itemBuilder: (context, index) {
                      return Image.asset(bannerImage[index], fit: BoxFit.cover);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Card(
                          elevation: 5,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      const GridElectronics()));
                            },
                            child: SizedBox(
                              height: 80,
                              width: 60,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Image.asset(
                                    'lib/image/electronicsIcon.png',
                                    width: 45,
                                    height: 45,
                                  ),
                                  const Text(
                                    "Electronic",
                                    style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        Card(
                          elevation: 5,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      const GridSepatuPria()));
                            },
                            child: SizedBox(
                              height: 80,
                              width: 60,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Image.asset(
                                    'lib/image/shoesIcon.png',
                                    width: 45,
                                    height: 45,
                                  ),
                                  const Text(
                                    "Sepatu Pria",
                                    style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        Card(
                          elevation: 5,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) => const GridBajuPria()));
                            },
                            child: SizedBox(
                              height: 80,
                              width: 60,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Image.asset(
                                    'lib/image/shirtIcon.png',
                                    width: 45,
                                    height: 45,
                                  ),
                                  const Text(
                                    "Baju Pria",
                                    style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        Card(
                          elevation: 5,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      const GridSepatuWanita()));
                            },
                            child: SizedBox(
                              height: 80,
                              width: 60,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Image.asset(
                                    'lib/image/heelsIcon.png',
                                    width: 45,
                                    height: 45,
                                  ),
                                  const Text(
                                    "Sepatu Wanita",
                                    style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        Card(
                          elevation: 5,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      const GridBajuWanita()));
                            },
                            child: SizedBox(
                              height: 80,
                              width: 60,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Image.asset(
                                    'lib/image/dressIcon.png',
                                    width: 45,
                                    height: 45,
                                  ),
                                  const Text(
                                    "Baju Wanita",
                                    style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      const Text(
                        "Our Product List",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black),
                      ),
                      const SizedBox(height: 5),
                      if (allProductList.isEmpty) ...[
                        const Center(
                          child: Text(
                            "Product Not Found",
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.black),
                          ),
                        )
                      ] else ...[
                        GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisExtent: 220,
                              crossAxisSpacing: 5,
                            ),
                            itemCount: allProductList.length,
                            itemBuilder: (BuildContext context, int index) {
                              final itemProduct = allProductList[index];
                              return GestureDetector(
                                onTap: () =>
                                    _navigateToProductDetail(itemProduct),
                                child: Card(
                                  elevation: 5,
                                  child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: <Widget>[
                                        SizedBox(
                                          height: 125,
                                          width: 125,
                                          child: ((itemProduct['image'] !=
                                                          null &&
                                                      itemProduct['image']
                                                          .toString()
                                                          .isNotEmpty) ||
                                                  (itemProduct['images'] !=
                                                          null &&
                                                      itemProduct['images']
                                                          .toString()
                                                          .isNotEmpty))
                                              ? Image.network(
                                                  itemProduct['image'] ??
                                                      itemProduct['images'],
                                                  height: 125,
                                                  width: 125,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      const Icon(
                                                          Icons.broken_image),
                                                )
                                              : const Center(
                                                  child: Icon(Icons.image)),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(5),
                                          child: Text(
                                            (itemProduct['name'] ?? 'No name')
                                                .toString(),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                                color: Colors.black),
                                            maxLines: 1,
                                          ),
                                        ),
                                      ]),
                                ),
                              );
                            }),
                      ],
                    ],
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
