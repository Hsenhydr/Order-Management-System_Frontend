import 'package:crudtest/Products/add_products.dart';
import 'package:crudtest/Products/edit_products.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GetProducts extends StatefulWidget {
  const GetProducts({super.key});

  @override
  State<GetProducts> createState() {
    return _GetProductsState();
  }
}

class _GetProductsState extends State<GetProducts> {
  List<dynamic> products = [];

  int currentPage = 0;
  int totalPages = 1;

  Future<void> fetchProducts({int page = 0, int size = 2}) async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/products?page=$page&size=$size'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      setState(
        () {
          products = data['content'];
          totalPages = data['totalPages'];
          currentPage = page;
        },
      );
    }
  }

  Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('http://10.0.2.2:8080/products/$id'),
    );

    if (response.statusCode == 200) {
      setState(() {
        products.removeWhere((product) => product['id'] == id);
      });
    }
  }

  void addProductOverLay() async {
    final r = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: ((ctx) => const AddProduct()),
    );
    if (r == true) {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );
      fetchProducts();
    }
  }

  void editProductOverLay(int id) async {
    final r = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: ((ctx) => EditProducts(id)),
    );
    if (r == true) {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );
      fetchProducts();
    }
  }

  void search(String query) async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/products/search?title=$query'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      setState(
        () {
          products = data;
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text(
          'Products',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 49, 47, 195),
        actions: [
          IconButton(
            onPressed: addProductOverLay,
            icon: const Icon(Icons.add),
            style: const ButtonStyle(
              iconColor: MaterialStatePropertyAll(Colors.white),
              iconSize: MaterialStatePropertyAll(30),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          TextField(
            onChanged: (value) => search(value),
            decoration: const InputDecoration(
              hintText: "Search for Book",
              border: InputBorder.none,
              icon: Icon(Icons.search, color: Colors.grey),
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(
                    child: Text(
                      "Not Found",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  )
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                      childAspectRatio: 4 / 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ID: ${product['id']}",
                                style: const TextStyle(fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "${product['title']}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Author: ${product['author']}',
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Description: ${product['description']}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 3,
                                softWrap: true,
                              ),
                              Text(
                                'Price: ${product['price']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        editProductOverLay(product['id']),
                                    icon: const Icon(Icons.edit),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        deleteProduct(product['id']),
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: currentPage > 0
                    ? () {
                        fetchProducts(page: currentPage - 1);
                      }
                    : null,
                icon: const Icon(Icons.arrow_back),
              ),
              Text('Page ${currentPage + 1} of $totalPages'),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () {
                        fetchProducts(page: currentPage + 1);
                      }
                    : null,
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget productReturn(List<dynamic> productList) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 4 / 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: productList.length,
      itemBuilder: (context, index) {
        final product = productList[index];
        return Card(
          elevation: 4,
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ID: ${product['id']}",
                  style: const TextStyle(fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "${product['title']}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 5),
                Text(
                  'Author: ${product['author']}',
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Description: ${product['description']}',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 3,
                  softWrap: true,
                ),
                Text(
                  'Price: ${product['price']}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: () => editProductOverLay(product['id']),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => deleteProduct(product['id']),
                      icon: const Icon(Icons.delete, color: Colors.red),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
