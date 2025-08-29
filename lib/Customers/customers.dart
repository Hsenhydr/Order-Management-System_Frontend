import 'package:crudtest/Customers/get_customers.dart';
import 'package:flutter/material.dart';

class Customers extends StatefulWidget {
  const Customers({super.key});

  @override
  State<Customers> createState() {
    return _CustomersState();
  }
}

class _CustomersState extends State<Customers> {
  @override
  Widget build(BuildContext context) {
    return const GetCustomers();
  }
}
