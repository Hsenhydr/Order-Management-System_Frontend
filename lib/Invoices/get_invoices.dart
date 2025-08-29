import 'package:crudtest/Invoices/add_invoice.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GetInvoices extends StatefulWidget {
  const GetInvoices({super.key});

  @override
  State<GetInvoices> createState() {
    return _GetInvoicesState();
  }
}

class _GetInvoicesState extends State<GetInvoices> {
  List<dynamic> invoices = [];
  int currentPage = 0;
  int totalPages = 1;

  Future<void> fetchInvoices({int page = 0, int size = 2}) async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/invoices?page=$page&size=$size'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      setState(
        () {
          invoices = data['content'];
          totalPages = data['totalPages'];
          currentPage = page;
        },
      );
    }
  }

  Future<void> deleteInvoices(int id) async {
    final response = await http.delete(
      Uri.parse('http://10.0.2.2:8080/invoices/$id'),
    );

    if (response.statusCode == 200) {
      setState(() {
        invoices.removeWhere((invoice) => invoice['id'] == id);
      });
    }
  }

  void addInvoiceOverLay() async {
    final r = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: ((ctx) => const AddInvoice()),
    );
    if (r == true) {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );
      fetchInvoices();
    }
  }

  void search(String query) async {
    if (query.isEmpty) {
      fetchInvoices();
      return;
    }
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8080/invoices/search?fname=$query'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      setState(
        () {
          invoices = data;
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchInvoices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text(
          'Invoices',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 49, 47, 195),
        actions: [
          IconButton(
            onPressed: addInvoiceOverLay,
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
            child: invoices.isEmpty
                ? const Center(
                    child: Text(
                      "Not Found",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  )
                : ListView.builder(
                    itemCount: invoices.length,
                    itemBuilder: (context, index) {
                      final invoice = invoices[index];
                      final customer = invoice['customers'];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        child: ListTile(
                          leading: Text(invoice['id'].toString()),
                          // title: Text("Customer ID: ${customer['id']}"),
                          title: Text(
                              "Customer: ${customer['fname']} ${customer['lname']}"),
                          subtitle: Text('Total: \$${invoice['total']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => deleteInvoices(invoice['id']),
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
                        fetchInvoices(page: currentPage - 1);
                      }
                    : null,
                icon: const Icon(Icons.arrow_back),
              ),
              Text('Page ${currentPage + 1} of $totalPages'),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () {
                        fetchInvoices(page: currentPage + 1);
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
