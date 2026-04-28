import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import 'chat_screen.dart';
import 'login_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List products = [];
  bool loading = true;
  String usernameLabel = '';
  String error = '';

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> clearSessionAndLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> handleUnauthorized() async {
    await clearSessionAndLogout();
  }

  Future<void> refreshData() async {
    setState(() {
      loading = true;
      error = '';
    });
    await Future.wait([loadProducts(), loadStats()]);
    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> loadProducts() async {
    final token = await getToken();
    if (token == null) {
      await handleUnauthorized();
      return;
    }

    final res = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      setState(() {
        products = jsonDecode(res.body);
      });
    } else if (res.statusCode == 401) {
      await handleUnauthorized();
    } else {
      setState(() {
        error = 'No se pudo cargar productos';
      });
    }
  }

  Future<void> loadStats() async {
    final token = await getToken();
    if (token == null) {
      await handleUnauthorized();
      return;
    }

    final res = await http.get(
      Uri.parse('$baseUrl/users/me/stats'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      setState(() {
        usernameLabel = '${data['username']} (${data['productsCount']})';
      });
    } else if (res.statusCode == 401) {
      await handleUnauthorized();
    }
  }

  Future<void> createProduct() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final nameCtrl = TextEditingController();
        final priceCtrl = TextEditingController();

        return AlertDialog(
          title: const Text('Nuevo producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text.trim());
                if (name.isEmpty || price == null) return;
                Navigator.pop(context, {'name': name, 'price': price});
              },
              child: const Text('Crear'),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    final token = await getToken();
    if (token == null) {
      await handleUnauthorized();
      return;
    }

    final res = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': result['name'], 'price': result['price']}),
    );

    if (res.statusCode == 201) {
      await refreshData();
    } else if (res.statusCode == 401) {
      await handleUnauthorized();
    } else {
      setState(() {
        error = 'Error al crear producto';
      });
    }
  }

  Future<void> updateProduct(
    int productId,
    Map<String, dynamic> existingProduct,
  ) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        final nameCtrl = TextEditingController(text: existingProduct['name']);
        final priceCtrl = TextEditingController(
          text: existingProduct['price'].toString(),
        );

        return AlertDialog(
          title: const Text('Editar producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text.trim());
                if (name.isEmpty || price == null) return;
                Navigator.pop(context, {'name': name, 'price': price});
              },
              child: const Text('Actualizar'),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    final token = await getToken();
    if (token == null) {
      await handleUnauthorized();
      return;
    }

    final res = await http.put(
      Uri.parse('$baseUrl/products/$productId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': result['name'], 'price': result['price']}),
    );

    if (res.statusCode == 200) {
      await refreshData();
    } else if (res.statusCode == 401) {
      await handleUnauthorized();
    } else {
      setState(() {
        error = 'Error al actualizar producto';
      });
    }
  }

  Future<void> deleteProduct(int productId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar este producto?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final token = await getToken();
    if (token == null) {
      await handleUnauthorized();
      return;
    }

    final res = await http.delete(
      Uri.parse('$baseUrl/products/$productId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      await refreshData();
    } else if (res.statusCode == 401) {
      await handleUnauthorized();
    } else {
      setState(() {
        error = 'Error al eliminar producto';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(usernameLabel.isEmpty ? 'Catálogo EcoHome' : usernameLabel),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: refreshData,
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatScreen()),
              );
            },
            tooltip: 'Chat',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: clearSessionAndLogout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: createProduct,
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (error.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        error,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  Expanded(
                    child: products.isEmpty
                        ? const Center(child: Text('No hay productos aún'))
                        : ListView.separated(
                            itemCount: products.length,
                            separatorBuilder: (context, index) =>
                                const Divider(),
                            itemBuilder: (_, i) {
                              final p = products[i] as Map<String, dynamic>;
                              final creator =
                                  p['creator_username'] ??
                                  p['creator']?['username'] ??
                                  'N/D';
                              final rawPrice = p['price'];
                              final priceValue = rawPrice == null
                                  ? null
                                  : double.tryParse(rawPrice.toString());
                              final priceText = priceValue != null
                                  ? '\$${priceValue.toStringAsFixed(2)}'
                                  : 'Sin precio';
                              return ListTile(
                                title: Text(p['name'] ?? 'Producto'),
                                subtitle: Text('Creado por: $creator'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(priceText),
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          updateProduct(p['id'], p),
                                      tooltip: 'Editar',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => deleteProduct(p['id']),
                                      tooltip: 'Eliminar',
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
