import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class EditProducts extends StatefulWidget {
  const EditProducts(this.id, {super.key});

  final int id;

  @override
  State<EditProducts> createState() {
    return _EditProductState();
  }
}

class _EditProductState extends State<EditProducts> {
  final _priceController = TextEditingController();
  bool isLoading = false;

  Future<void> editProduct(int id) async {
    final price = _priceController.text;
    final Map<String, String> productData = {"Price": _priceController.text};
    setState(
      () {
        isLoading = true;
      },
    );
    var close = Navigator.pop(context, true);
    final response = await http.put(
      Uri.parse('http://10.0.2.2:8080/products/$id?price=$price'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(productData),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      close;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          TextField(
            controller: _priceController,
            decoration: const InputDecoration(
              label: Text("new Price"),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          ElevatedButton(
            onPressed: () => editProduct(widget.id),
            child: isLoading
                ? const CircularProgressIndicator()
                : const Text("Update"),
          ),
        ],
      ),
    );
  }
}
