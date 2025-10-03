import 'package:flutter/material.dart';

void main() {
  runApp(ShopApp());
}

class ShopApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TechShop',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
        visualDensity: VisualDensity.adaptivePlatformDensity,
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: ShopHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Modèle de données pour les produits
class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  final String description;
  final double rating;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.description,
    required this.rating,
    required this.category,
  });
}

// Gestion du panier (State Management basique)
class CartManager extends ChangeNotifier {
  Map<String, int> _items = {};

  Map<String, int> get items => {..._items};

  int get itemCount => _items.values.fold(0, (sum, qty) => sum + qty);

  void addItem(String productId) {
    _items.update(productId, (qty) => qty + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

class ShopHomePage extends StatefulWidget {
  @override
  _ShopHomePageState createState() => _ShopHomePageState();
}

class _ShopHomePageState extends State<ShopHomePage>
    with SingleTickerProviderStateMixin {

  final CartManager _cartManager = CartManager();
  late TabController _tabController;
  int _currentIndex = 0;

  // Données simulées des produits
  final List<Product> _products = [
    Product(
      id: '1',
      name: 'iPhone 15 Pro',
      price: 1199.99,
      image: '📱',
      description: 'Le dernier iPhone avec puce A17 Pro',
      rating: 4.8,
      category: 'Smartphones',
    ),
    Product(
      id: '2',
      name: 'MacBook Air M2',
      price: 1499.99,
      image: '💻',
      description: 'Ultra-portable avec puce M2',
      rating: 4.9,
      category: 'Ordinateurs',
    ),
    Product(
      id: '3',
      name: 'AirPods Pro',
      price: 279.99,
      image: '🎧',
      description: 'Écouteurs avec réduction de bruit',
      rating: 4.7,
      category: 'Audio',
    ),
    Product(
      id: '4',
      name: 'iPad Air',
      price: 699.99,
      image: '📋',
      description: 'Tablette polyvalente et puissante',
      rating: 4.6,
      category: 'Tablettes',
    ),
    Product(
      id: '5',
      name: 'Apple Watch',
      price: 449.99,
      image: '⌚',
      description: 'Montre connectée avec GPS',
      rating: 4.5,
      category: 'Montres',
    ),
    Product(
      id: '6',
      name: 'iMac 24"',
      price: 1699.99,
      image: '🖥️',
      description: 'Ordinateur tout-en-un coloré',
      rating: 4.8,
      category: 'Ordinateurs',
    ),
  ];

  final List<String> _categories = ['Tous', 'Smartphones', 'Ordinateurs', 'Audio', 'Tablettes', 'Montres'];
  String _selectedCategory = 'Tous';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Product> get _filteredProducts {
    if (_selectedCategory == 'Tous') return _products;
    return _products.where((product) => product.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // AppBar avec effet de scroll
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            backgroundColor: Colors.deepPurple,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'TechShop',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.deepPurple[300]!,
                      Colors.deepPurple[600]!,
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              // Icône panier avec badge
              AnimatedBuilder(
                animation: _cartManager,
                builder: (context, child) {
                  return Stack(
                    children: [
                      IconButton(
                        icon: Icon(Icons.shopping_cart),
                        onPressed: () => _showCartDialog(context),
                      ),
                      if (_cartManager.itemCount > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '${_cartManager.itemCount}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),

          // Barre de recherche
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 1,
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher des produits...',
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  ),
                ),
              ),
            ),
          ),

          // Onglets de catégories
          SliverToBoxAdapter(
            child: Container(
              height: 50,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: Colors.deepPurple,
                labelColor: Colors.deepPurple,
                unselectedLabelColor: Colors.grey,
                onTap: (index) {
                  setState(() {
                    _selectedCategory = _categories[index];
                  });
                },
                tabs: _categories.map((category) => Tab(text: category)).toList(),
              ),
            ),
          ),

          // Grille de produits
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final product = _filteredProducts[index];
                  return _buildProductCard(product);
                },
                childCount: _filteredProducts.length,
              ),
            ),
          ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recherche'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favoris'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showProductDialog(product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du produit avec badge prix
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.grey[100]!, Colors.grey[200]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        product.image,
                        style: TextStyle(fontSize: 60),
                      ),
                    ),
                    // Badge de réduction (simulé)
                    if (product.id == '1' || product.id == '3')
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '-10%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Informations du produit
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            SizedBox(width: 4),
                            Text(
                              '${product.rating}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Prix et bouton d'ajout
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${product.price.toStringAsFixed(0)}€',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            _cartManager.addItem(product.id);
                            _showSnackBar('${product.name} ajouté au panier!');
                          },
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.add_shopping_cart,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDialog(Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            height: 500,
            child: Column(
              children: [
                // Header avec image
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple[100]!, Colors.deepPurple[200]!],
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Text(product.image, style: TextStyle(fontSize: 80)),
                      ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ),

                // Contenu
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber),
                            Text(' ${product.rating} (127 avis)'),
                          ],
                        ),
                        SizedBox(height: 16),
                        Text(
                          product.description,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${product.price.toStringAsFixed(0)}€',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                _cartManager.addItem(product.id);
                                Navigator.pop(context);
                                _showSnackBar('${product.name} ajouté au panier!');
                              },
                              icon: Icon(Icons.add_shopping_cart),
                              label: Text('Ajouter'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  void _showCartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AnimatedBuilder(
          animation: _cartManager,
          builder: (context, child) {
            final cartItems = _cartManager.items;
            final cartProducts = _products.where((p) => cartItems.containsKey(p.id)).toList();

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                height: 400,
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mon Panier',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    Divider(),

                    if (cartProducts.isEmpty)
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('Votre panier est vide', style: TextStyle(fontSize: 18, color: Colors.grey)),
                            ],
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: cartProducts.length,
                          itemBuilder: (context, index) {
                            final product = cartProducts[index];
                            final quantity = cartItems[product.id]!;

                            return Card(
                              child: ListTile(
                                leading: Text(product.image, style: TextStyle(fontSize: 24)),
                                title: Text(product.name),
                                subtitle: Text('${product.price.toStringAsFixed(0)}€ x $quantity'),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _cartManager.removeItem(product.id),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                    if (cartProducts.isNotEmpty) ...[
                      Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            '${cartProducts.fold<double>(0, (sum, product) => sum + (product.price * cartItems[product.id]!)).toStringAsFixed(0)}€',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _showSnackBar('Commande passée! Merci pour votre achat 🎉');
                            _cartManager.clear();
                          },
                          child: Text('Commander', style: TextStyle(fontSize: 16)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.deepPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

/*
🎯 CONCEPTS AVANCÉS UTILISÉS DANS CE PROJET :

✅ CustomScrollView + SliverAppBar : Interface qui se transforme au scroll
✅ State Management : Gestion du panier avec ChangeNotifier
✅ AnimatedBuilder : Mise à jour automatique du badge panier
✅ Dialog personnalisés : Popups pour produits et panier
✅ TabBar + TabController : Navigation par onglets
✅ SliverGrid : Grille performante pour de nombreux produits
✅ InkWell : Effects de tap Material Design
✅ SnackBar : Notifications utilisateur
✅ Stack + Positioned : Superposition d'éléments (badges)
✅ Gradient backgrounds : Arrière-plans dégradés
✅ Card + elevation : Cartes avec ombres
✅ TextField : Barre de recherche stylisée

🚀 NOUVELLES NOTIONS PAR RAPPORT AU PROJET PRÉCÉDENT :
- Gestion d'état avec notifications
- Navigation complexe avec onglets
- Interfaces qui se transforment (SliverAppBar)
- Dialogs interactifs avec données dynamiques
- Grilles de produits professionnelles
- Système de panier fonctionnel
*/