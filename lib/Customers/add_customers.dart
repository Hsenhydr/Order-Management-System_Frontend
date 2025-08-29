import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddCustomers extends StatefulWidget {
  const AddCustomers({super.key});
  @override
  State<AddCustomers> createState() {
    return _AddCustomersState();
  }
}

class _AddCustomersState extends State<AddCustomers> {
  final _fnameController = TextEditingController();
  final _lnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  bool isLoading = false;

  Future<void> addCustomer() async {
    final Map<String, String> customerData = {
      "fname": _fnameController.text,
      "lname": _lnameController.text,
      "email": _emailController.text,
      "address": _addressController.text,
    };

    setState(() {
      isLoading = true;
    });

    var close = Navigator.pop(context, true);

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8080/customers'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(customerData),
      );

      if (response.statusCode == 201) {
        close;
      }
    } catch (error) {
      // print("Error: $error");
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
            controller: _fnameController,
            decoration: const InputDecoration(
              label: Text("First Name"),
            ),
          ),
          TextField(
            controller: _lnameController,
            decoration: const InputDecoration(
              label: Text("Last Name"),
            ),
          ),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              label: Text("Email"),
            ),
          ),
          TextField(
            controller: _addressController,
            decoration: const InputDecoration(
              label: Text("Address"),
            ),
          ),
          const SizedBox(height: 20),
          isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: addCustomer,
                  child: const Text("Save Customer"),
                ),
        ],
      ),
    );
  }
}
