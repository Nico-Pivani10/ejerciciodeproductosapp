import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductosPage(),
    );
  }
}

class Producto {
  final int? id;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;

  Producto({
    this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      nombre: json['nombre'],
      categoria: json['categoria'],
      precio: (json['precio'] as num).toDouble(),
      stock: json['stock'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "nombre": nombre,
      "categoria": categoria,
      "precio": precio,
      "stock": stock,
    };
  }
}

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final String baseUrl = "http://localhost:8080/productos";

  List<Producto> productos = [];

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController categoriaController = TextEditingController();
  final TextEditingController precioController = TextEditingController();
  final TextEditingController stockController = TextEditingController();

  int? productoEditandoId;

  @override
  void initState() {
    super.initState();
    obtenerProductos();
  }

  Future<void> obtenerProductos() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      print("GET status: ${response.statusCode}");
      print("GET body: ${response.body}");

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          productos = data.map((e) => Producto.fromJson(e)).toList();
        });
      }
    } catch (e) {
      print("ERROR GET: $e");
    }
  }

  Future<void> agregarProducto() async {
    try {
      final producto = Producto(
        nombre: nombreController.text.trim(),
        categoria: categoriaController.text.trim(),
        precio: double.tryParse(precioController.text.trim()) ?? 0,
        stock: int.tryParse(stockController.text.trim()) ?? 0,
      );

      print("Enviando: ${json.encode(producto.toJson())}");

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(producto.toJson()),
      );

      print("POST status: ${response.statusCode}");
      print("POST body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        limpiarCampos();
        await obtenerProductos();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Producto guardado correctamente")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error al guardar: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      print("ERROR POST: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Excepción: $e")),
        );
      }
    }
  }

  Future<void> editarProducto() async {
    try {
      if (productoEditandoId == null) return;

      final producto = Producto(
        id: productoEditandoId,
        nombre: nombreController.text.trim(),
        categoria: categoriaController.text.trim(),
        precio: double.tryParse(precioController.text.trim()) ?? 0,
        stock: int.tryParse(stockController.text.trim()) ?? 0,
      );

      final response = await http.put(
        Uri.parse("$baseUrl/$productoEditandoId"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(producto.toJson()),
      );

      print("PUT status: ${response.statusCode}");
      print("PUT body: ${response.body}");

      if (response.statusCode == 200) {
        limpiarCampos();
        await obtenerProductos();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Producto actualizado correctamente")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error al actualizar: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      print("ERROR PUT: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Excepción: $e")),
        );
      }
    }
  }

  Future<void> eliminarProducto(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl/$id"));

      print("DELETE status: ${response.statusCode}");

      if (response.statusCode == 200 ||
          response.statusCode == 204 ||
          response.statusCode == 202) {
        await obtenerProductos();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Producto eliminado correctamente")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error al eliminar: ${response.statusCode}")),
          );
        }
      }
    } catch (e) {
      print("ERROR DELETE: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Excepción: $e")),
        );
      }
    }
  }

  void limpiarCampos() {
    nombreController.clear();
    categoriaController.clear();
    precioController.clear();
    stockController.clear();
    productoEditandoId = null;
  }

  bool validarCampos() {
    if (nombreController.text.trim().isEmpty ||
        categoriaController.text.trim().isEmpty ||
        precioController.text.trim().isEmpty ||
        stockController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completá todos los campos")),
      );
      return false;
    }
    return true;
  }

  void mostrarFormulario({Producto? producto}) {
    if (producto != null) {
      productoEditandoId = producto.id;
      nombreController.text = producto.nombre;
      categoriaController.text = producto.categoria;
      precioController.text = producto.precio.toString();
      stockController.text = producto.stock.toString();
    } else {
      limpiarCampos();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(producto == null ? "Nuevo Producto" : "Editar Producto"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: "Nombre"),
              ),
              TextField(
                controller: categoriaController,
                decoration: const InputDecoration(labelText: "Categoría"),
              ),
              TextField(
                controller: precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Precio"),
              ),
              TextField(
                controller: stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Stock"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              limpiarCampos();
              Navigator.pop(context);
            },
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () async {
              if (!validarCampos()) return;

              if (producto == null) {
                await agregarProducto();
              } else {
                await editarProducto();
              }

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Text(producto == null ? "Guardar" : "Actualizar"),
          ),
        ],
      ),
    );
  }

  Future<void> confirmarEliminacion(int id) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar producto"),
        content: const Text("¿Seguro que querés eliminar este producto?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await eliminarProducto(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Productos"),
        centerTitle: true,
      ),
      body: productos.isEmpty
          ? const Center(child: Text("No hay productos cargados"))
          : ListView.builder(
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final p = productos[index];

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(p.nombre),
                    subtitle: Text(
                      "Categoría: ${p.categoria}\nPrecio: \$${p.precio} - Stock: ${p.stock}",
                    ),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => mostrarFormulario(producto: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => confirmarEliminacion(p.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}