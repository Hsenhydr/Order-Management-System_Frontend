// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddProduct extends StatefulWidget {
  const AddProduct({super.key});
  @override
  State<AddProduct> createState() {
    return _AddProductState();
  }
}

class _AddProductState extends State<AddProduct> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();

  bool isLoading = false;

  Future<void> addProduct() async {
    final Map<String, String> productData = {
      "title": _titleController.text,
      "author": _authorController.text,
      "description": _descController.text,
      "price": _priceController.text,
    };

    setState(() {
      isLoading = true;
    });

    var close = Navigator.pop(context, true);

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8080/products'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(productData),
      );
      print("Response Code hwe: ${response.statusCode}");
      print("Response Body hwe: ${response.body}");
      if (response.statusCode == 201) {
        close;
      }
    } catch (error) {
      print("Error: $error");
    } finally {
      setState(
        () {
          isLoading = false;
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              label: Text("Title"),
            ),
          ),
          TextField(
            controller: _authorController,
            decoration: const InputDecoration(
              label: Text("Author"),
            ),
          ),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(
              label: Text("Description"),
            ),
          ),
          TextField(
            controller: _priceController,
            decoration: const InputDecoration(
              label: Text("Price"),
            ),
          ),
          const SizedBox(height: 20),
          isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: addProduct,
                  child: const Text("Save Product"),
                ),
        ],
      ),
    );
  }
}
