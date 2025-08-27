import 'package:flutter/material.dart';

class ManageClientsScreen extends StatelessWidget {
  const ManageClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestionar Clientes')),
      body: const Center(child: Text('Aquí se gestionarán los clientes.')),
    );
  }
}
