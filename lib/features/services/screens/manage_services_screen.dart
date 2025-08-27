// lib/features/services/screens/manage_services_screen.dart

import 'package:flutter/material.dart';
import 'package:app_vet/core/services/firestore_service.dart';
import 'package:app_vet/core/models/servicio.dart';

class ManageServicesScreen extends StatefulWidget {
  final String clinicId; // <--- Parámetro definido aquí
  const ManageServicesScreen({super.key, required this.clinicId});

  @override
  State<ManageServicesScreen> createState() => _ManageServicesScreenState();
}

class _ManageServicesScreenState extends State<ManageServicesScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  void _showAddServiceDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final TextEditingController priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar Nuevo Servicio'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Precio'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty &&
                    priceController.text.isNotEmpty) {
                  try {
                    // Llama al método para agregar un servicio
                    await _firestoreService.addServicio(
                      clinicId:
                          widget.clinicId, // <--- Se usa el ID que se pasó
                      nombre: nameController.text,
                      descripcion: descController.text,
                      precio: double.tryParse(priceController.text) ?? 0.0,
                    );
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al crear el servicio: $e')),
                    );
                  }
                }
              },
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestionar Servicios')),
      body: StreamBuilder<List<Servicio>>(
        stream: _firestoreService.getServicios(
          widget.clinicId,
        ), // <--- Se usa el ID
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Algo salió mal: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay servicios registrados.'));
          }

          final servicios = snapshot.data!;
          return ListView.builder(
            itemCount: servicios.length,
            itemBuilder: (context, index) {
              final servicio = servicios[index];
              return ListTile(
                title: Text(servicio.nombre),
                subtitle: Text(servicio.descripcion),
                trailing: Text('\$${servicio.precio.toStringAsFixed(2)}'),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddServiceDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
