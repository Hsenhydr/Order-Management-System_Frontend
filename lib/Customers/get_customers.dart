import 'package:crudtest/Customers/add_customers.dart';
import 'package:crudtest/Customers/edit_customers.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GetCustomers extends StatefulWidget {
  const GetCustomers({super.key});

  // final void Function() switchscreen;

  @override
  State<GetCustomers> createState() {
    return _GetCustomersState();
  }
}

class _GetCustomersState extends State<GetCustomers> {
  List<dynamic> customers = [];
  int currentPage = 0;
  int totalPages = 1;

  Future<void> fetchCustomers({int page = 0, int size = 4}) async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/customers?page=$page&size=$size'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      setState(
        () {
          customers = data['content'];
          totalPages = data['totalPages'];
          currentPage = page;
        },
      );
    }
  }

  Future<void> deleteCustomers(int id) async {
    final response = await http.delete(
      Uri.parse('http://10.0.2.2:8080/customers/$id'),
    );

    if (response.statusCode == 200) {
      setState(() {
        customers.removeWhere((customer) => customer['id'] == id);
      });
    }
  }

  void addCustomerOverLay() async {
    final r = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: ((ctx) => const AddCustomers()),
    );
    if (r == true) {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );
      fetchCustomers();
    }
  }

  void editCustomerOverLay(int id) async {
    final r = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: ((ctx) => EditCustomers(id)),
    );
    if (r == true) {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );
      fetchCustomers();
    }
  }

  void search(String query) async {
    if (query.isEmpty) {
      fetchCustomers();
      return;
    }
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/customers/search?fname=$query'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      setState(
        () {
          customers = data;
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCustomers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text(
          'Customers',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 49, 47, 195),
        actions: [
          IconButton(
            onPressed: addCustomerOverLay,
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
              hintText: "Search for Name",
              border: InputBorder.none,
              icon: Icon(Icons.search, color: Colors.grey),
            ),
          ),
          Expanded(
            child: customers.isEmpty
                ? const Center(
                    child: Text(
                      "Not Found",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  )
                : ListView.builder(
                    itemCount: customers.length,
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        child: ListTile(
                          leading: Text(customer['id'].toString()),
                          title:
                              Text("${customer['fname']} ${customer['lname']}"),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Email: ${customer['email']}'),
                              Text('Address: ${customer['address']}'),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    editCustomerOverLay(customer['id']),
                                icon: const Icon(Icons.edit),
                              ),
                              IconButton(
                                onPressed: () =>
                                    deleteCustomers(customer['id']),
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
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
                        fetchCustomers(page: currentPage - 1);
                      }
                    : null,
                icon: const Icon(Icons.arrow_back),
              ),
              Text('Page ${currentPage + 1} of $totalPages'),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () {
                        fetchCustomers(page: currentPage + 1);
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
}
