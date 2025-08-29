import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class EditCustomers extends StatefulWidget {
  const EditCustomers(this.id, {super.key});

  final int id;

  @override
  State<EditCustomers> createState() {
    return _EditCustomersState();
  }
}

class _EditCustomersState extends State<EditCustomers> {
  bool isLoading = false;
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  Future<void> editCustomer(int id) async {
    final email = _emailController.text;
    final address = _addressController.text;

    final Map<String, String> customerData = {
      "address": _addressController.text,
      "email": _emailController.text
    };
    setState(
      () {
        isLoading = true;
      },
    );
    var close = Navigator.pop(context, true);
    final response = await http.put(
      Uri.parse(
          'http://10.0.2.2:8080/customers/$id?email=$email&address=$address'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(customerData),
    );
    print("Response status: ${response.statusCode}");
    print("Response body: ${response.body}");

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
            controller: _addressController,
            decoration: const InputDecoration(
              label: Text("Address"),
            ),
          ),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              label: Text("Email"),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => editCustomer(widget.id),
            child: isLoading
                ? const CircularProgressIndicator()
                : const Text("Update"),
          ),
        ],
      ),
    );
  }
}
